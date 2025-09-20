import Foundation

// Error mapping utilities live in Errors module
// (AppError + ErrorMapper) already imported indirectly if needed by higher layers

public protocol SpotifyAPIProtocol: Sendable {
    func fetchTopArtists(limit: Int) async throws -> [Artist]
    func fetchTopTracks(limit: Int) async throws -> [Track]
}

public actor SpotifyAPI: SpotifyAPIProtocol {
    public enum Error: Swift.Error { case missingToken; case decoding; case requestFailed(Int) }
    private let authService: SpotifyAuthService
    private let session: URLSession
    private let base = URL(string: "https://api.spotify.com/v1")!
    private var lastRequest: Date = .distantPast
    private let minInterval: TimeInterval = 0.25 // 4 req/sec max
    public init(authService: SpotifyAuthService, session: URLSession = .shared) { self.authService = authService; self.session = session }

    struct ArtistDTO: Decodable { let id: String; let name: String; let genres: [String] }
    struct TrackDTO: Decodable { let id: String; let name: String; let artists: [ArtistDTO]; let preview_url: String? }
    struct Paging<T: Decodable>: Decodable { let items: [T] }

    public func fetchTopArtists(limit: Int) async throws -> [Artist] {
        do {
            return try await request(path: "/me/top/artists", limit: limit) { (dto: Paging<ArtistDTO>) in
                dto.items.map { Artist(id: $0.id, name: $0.name, genres: $0.genres) }
            }
        } catch {
            throw mapToAppError(error)
        }
    }
    public func fetchTopTracks(limit: Int) async throws -> [Track] {
        do {
            return try await request(path: "/me/top/tracks", limit: limit) { (dto: Paging<TrackDTO>) in
                dto.items.map { Track(id: $0.id, name: $0.name, artistNames: $0.artists.map { $0.name }, previewURL: $0.preview_url.flatMap(URL.init)) }
            }
        } catch {
            throw mapToAppError(error)
        }
    }

    private func request<T, R: Decodable>(path: String, limit: Int, map: (R) -> T) async throws -> T {
    let token: String
    do { token = try await authService.ensureValidAccessToken() } catch { throw Error.missingToken }
        var comps = URLComponents(url: base.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
        comps.queryItems = [URLQueryItem(name: "limit", value: String(limit))]
        var req = URLRequest(url: comps.url!)
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    let now = Date()
    let delta = now.timeIntervalSince(lastRequest)
    if delta < minInterval { try? await Task.sleep(nanoseconds: UInt64((minInterval - delta) * 1_000_000_000)) }
    lastRequest = Date()
    Log.debug("SpotifyAPI request path=\(path) limit=\(limit)", category: .spotifyAPI)
        var attempt = 0
        let maxAttempts = 3
        var lastError: Swift.Error?
        while attempt < maxAttempts {
            do {
                let (data, response) = try await session.data(for: req)
                guard let http = response as? HTTPURLResponse else { throw Error.requestFailed(-1) }
                if (200..<300).contains(http.statusCode) {
                    do { let decoded = try JSONDecoder().decode(R.self, from: data); return map(decoded) } catch { throw Error.decoding }
                }
                if (500..<600).contains(http.statusCode) || http.statusCode == 429 {
                    throw Error.requestFailed(http.statusCode)
                } else {
                    throw Error.requestFailed(http.statusCode)
                }
            } catch {
                lastError = error
                attempt += 1
                let shouldRetry: Bool
                if let e = error as? Error {
                    switch e {
                    case .requestFailed(let code): shouldRetry = (code == -1) || code == 429 || (500..<600).contains(code)
                    case .decoding, .missingToken: shouldRetry = false
                    }
                } else {
                    let ns = error as NSError
                    shouldRetry = ns.domain == NSURLErrorDomain
                }
                if !shouldRetry || attempt >= maxAttempts { break }
                let baseDelay: Double = 0.4 * pow(2, Double(attempt - 1))
                let jitter = Double.random(in: 0...(baseDelay * 0.25))
                let delay = baseDelay + jitter
                Log.debug("Retry attempt=\(attempt) path=\(path) delay=\(String(format: "%.2f", delay))", category: .spotifyAPI)
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            }
        }
        throw lastError ?? Error.requestFailed(-1)
    }

    private func mapToAppError(_ error: Swift.Error) -> AppError {
        if let e = error as? Error {
            switch e {
            case .missingToken: return .unauthorized
            case .decoding: return .decoding
            case .requestFailed(let code):
                if code == 401 { return .unauthorized }
                if code == 429 { return .rateLimited(retryAfter: nil) }
                return .service("spotify_\(code)")
            }
        }
        return ErrorMapper.map(error)
    }
}

public actor TasteProfileService {
    public enum Error: Swift.Error { case insufficientData }
    private let api: SpotifyAPIProtocol
    private var cached: (data: ([Artist],[Track],TasteVector), expiry: Date)?
    /// Cache Time-To-Live for taste profile (seconds).
    /// Rationale: 5 minutes balances freshness (user top lists rarely shift minute-to-minute)
    /// with reduced API calls (privacy + rate limits) and faster perceived load.
    /// Adjust if UI requires more real-time reflection of changes.
    public static let cacheTTL: TimeInterval = 300
    private let ttl: TimeInterval
    public init(api: SpotifyAPIProtocol, ttl: TimeInterval = TasteProfileService.cacheTTL) { self.api = api; self.ttl = ttl }
    nonisolated public func startObservingTokenChanges() {
        NotificationCenter.default.addObserver(forName: SpotifyAuthService.tokensDidChangeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { await self?.invalidateCache() }
        }
    }
    private func invalidateCache() { cached = nil }

    public func buildTasteProfile() async throws -> (artists: [Artist], tracks: [Track], vector: TasteVector) {
    //if !AppState.shared.isOnline { throw AppError.networkUnavailable }
        if let c = cached, c.expiry > Date() { return c.data }
        async let artists = api.fetchTopArtists(limit: 25)
        async let tracks = api.fetchTopTracks(limit: 25)
        let (a, t): ([Artist],[Track])
        do { (a, t) = try await (artists, tracks) } catch {
            throw ErrorMapper.map(error)
        }
        guard !a.isEmpty || !t.isEmpty else { throw Error.insufficientData }
        var genreScores: [String: Double] = [:]
        for artist in a { for g in artist.genres { genreScores[g, default: 0] += 1 } }
        let maxVal = genreScores.values.max() ?? 1
        let normalized = genreScores.mapValues { $0 / max(Double(maxVal), 1) }
        let vector = TasteVector(dimensions: normalized)
        let pkg = (a, t, vector)
        cached = (pkg, Date().addingTimeInterval(ttl))
        return pkg
    }
}

// MARK: - Instagram Media Provider (Stub)
public protocol InstagramMediaProvider: Sendable {
    func fetchRecentMediaURLs(for handle: String, limit: Int) async throws -> [URL]
}

public struct StubInstagramMediaProvider: InstagramMediaProvider {
    public init() {}
    public func fetchRecentMediaURLs(for handle: String, limit: Int) async throws -> [URL] {
        // Placeholder: In real implementation, call backend proxying Instagram Basic Display API / scraping-free source.
        // Return generic placeholder image URLs (could be local asset names resolved later).
        return (0..<min(limit,3)).compactMap { URL(string: "https://example.com/placeholder/event_\($0).jpg") }
    }
}
