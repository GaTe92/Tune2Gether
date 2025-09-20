import Foundation
import AuthenticationServices

public protocol AuthSessionProviding: AnyObject {
    func startAuthSession(url: URL, callbackScheme: String) async throws -> URL
}

#if canImport(UIKit)
import UIKit
final class ASWebAuthSessionProvider: NSObject, AuthSessionProviding {
    func startAuthSession(url: URL, callbackScheme: String) async throws -> URL {
        return try await withCheckedThrowingContinuation { cont in
            let session = ASWebAuthenticationSession(url: url, callbackURLScheme: callbackScheme) { callbackURL, error in
                if let error = error { cont.resume(throwing: error); return }
                guard let callbackURL else { cont.resume(throwing: URLError(.badServerResponse)); return }
                cont.resume(returning: callbackURL)
            }
            session.presentationContextProvider = self
            session.prefersEphemeralWebBrowserSession = true
            session.start()
        }
    }
}
extension ASWebAuthSessionProvider: ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor { UIApplication.shared.windows.first { $0.isKeyWindow } ?? ASPresentationAnchor() }
}
#endif

public struct SpotifyTokens: Codable, Sendable { public let accessToken: String; public let refreshToken: String; public let expiresAt: Date }

public actor SpotifyAuthService {
    public enum Error: Swift.Error { case missingClientInfo; case invalidRedirect; case tokenExchangeFailed }
    private let clientID: String
    private let redirectURI: URL
    private let scopes: [String]
    private var tokens: SpotifyTokens?
    private let secureStore: SecureStore?
    private let tokenKey = "spotify_tokens_v1"
    private let authSessionProvider: AuthSessionProviding
    private let urlSession: URLSession
    private let tokenURL = URL(string: "https://accounts.spotify.com/api/token")!
    public init(clientID: String, redirectURI: URL, scopes: [String], authSessionProvider: AuthSessionProviding, urlSession: URLSession = .shared, secureStore: SecureStore? = nil) {
        self.clientID = clientID
        self.redirectURI = redirectURI
        self.scopes = scopes
        self.authSessionProvider = authSessionProvider
        self.urlSession = urlSession
        self.secureStore = secureStore
        if let secureStore, let data = try? secureStore.get(tokenKey), let decoded = try? JSONDecoder().decode(SpotifyTokens.self, from: data) { self.tokens = decoded }
    Log.debug("AuthService initialized (cachedTokens=\(tokens != nil))", category: .auth)
    }

    public static let tokensDidChangeNotification = Notification.Name("SpotifyTokensDidChange")
    public func currentTokens() -> SpotifyTokens? { tokens }

    public func ensureValidAccessToken() async throws -> String {
        if let t = tokens, t.expiresAt.timeIntervalSinceNow > 60 { return t.accessToken }
        try await refreshIfNeeded()
        guard let t2 = tokens else { throw Error.tokenExchangeFailed }
        return t2.accessToken
    }

    public func ensureValidAccessTokenApp() async throws -> String {
        do { return try await ensureValidAccessToken() } catch {
            throw mapToAppError(error)
        }
    }

    public func logout() async {
    Log.info("Logout invoked", category: .auth)
        tokens = nil
        if let secureStore { try? secureStore.remove(tokenKey) }
    NotificationCenter.default.post(name: Self.tokensDidChangeNotification, object: nil)
    }

    public func startAuthorization(codeChallenge: String, verifier: String) async throws {
        var comps = URLComponents(string: "https://accounts.spotify.com/authorize")!
        comps.queryItems = [
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "redirect_uri", value: redirectURI.absoluteString),
            URLQueryItem(name: "scope", value: scopes.joined(separator: " ")),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "code_challenge", value: codeChallenge)
        ]
        let callbackURL = try await authSessionProvider.startAuthSession(url: comps.url!, callbackScheme: redirectURI.scheme ?? "")
        guard let code = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false)?.queryItems?.first(where: { $0.name == "code" })?.value else { throw Error.invalidRedirect }
        try await exchangeCodeForToken(code: code, verifier: verifier)
    }

    private func exchangeCodeForToken(code: String, verifier: String) async throws {
        var request = URLRequest(url: tokenURL)
        request.httpMethod = "POST"
        let bodyItems: [URLQueryItem] = [
            .init(name: "client_id", value: clientID),
            .init(name: "grant_type", value: "authorization_code"),
            .init(name: "code", value: code),
            .init(name: "redirect_uri", value: redirectURI.absoluteString),
            .init(name: "code_verifier", value: verifier)
        ]
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = bodyItems.map { "\($0.name)=\($0.value ?? "")" }.joined(separator: "&").data(using: .utf8)
        let (data, response) = try await urlSession.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { throw Error.tokenExchangeFailed }
        struct TokenDTO: Decodable { let access_token: String; let refresh_token: String?; let expires_in: Int }
        let dto = try JSONDecoder().decode(TokenDTO.self, from: data)
        let expiry = Date().addingTimeInterval(TimeInterval(dto.expires_in - 30))
    let new = SpotifyTokens(accessToken: dto.access_token, refreshToken: dto.refresh_token ?? "", expiresAt: expiry)
    self.tokens = new
    if let secureStore, let data = try? JSONEncoder().encode(new) { try? secureStore.set(data, for: tokenKey) }
    Log.info("Token exchange success; expires in ~\(Int(dto.expires_in))s", category: .auth)
    NotificationCenter.default.post(name: Self.tokensDidChangeNotification, object: nil)
    }

    private func refreshIfNeeded() async throws {
        guard let existing = tokens, existing.expiresAt.timeIntervalSinceNow <= 60, !existing.refreshToken.isEmpty else { return }
        var request = URLRequest(url: tokenURL)
        request.httpMethod = "POST"
        let bodyItems: [URLQueryItem] = [
            .init(name: "client_id", value: clientID),
            .init(name: "grant_type", value: "refresh_token"),
            .init(name: "refresh_token", value: existing.refreshToken)
        ]
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = bodyItems.map { "\($0.name)=\($0.value ?? "")" }.joined(separator: "&").data(using: .utf8)
        let (data, response) = try await urlSession.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { throw Error.tokenExchangeFailed }
        struct RefreshDTO: Decodable { let access_token: String; let expires_in: Int }
        let dto = try JSONDecoder().decode(RefreshDTO.self, from: data)
        let expiry = Date().addingTimeInterval(TimeInterval(dto.expires_in - 30))
        let updated = SpotifyTokens(accessToken: dto.access_token, refreshToken: existing.refreshToken, expiresAt: expiry)
        tokens = updated
        if let secureStore, let data = try? JSONEncoder().encode(updated) { try? secureStore.set(data, for: tokenKey) }
    Log.debug("Token refreshed; new expiry in ~\(dto.expires_in)s", category: .auth)
    NotificationCenter.default.post(name: Self.tokensDidChangeNotification, object: nil)
    }

    private func mapToAppError(_ error: Swift.Error) -> AppError {
        if let e = error as? Error {
            switch e {
            case .invalidRedirect: return .service("auth_redirect")
            case .missingClientInfo: return .service("auth_config")
            case .tokenExchangeFailed: return .unauthorized
            }
        }
        return ErrorMapper.map(error)
    }
}
