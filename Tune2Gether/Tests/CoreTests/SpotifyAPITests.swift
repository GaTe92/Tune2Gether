import XCTest
@testable import Core

final class SpotifyAPITests: XCTestCase {
    actor MockAuth: Sendable { func currentTokens() -> SpotifyTokens? { SpotifyTokens(accessToken: "token", refreshToken: "r", expiresAt: Date().addingTimeInterval(3600)) } }
    func testDecodeTopArtists() async throws {
        let json = """{\n  \"items\": [{ \"id\": \"1\", \"name\": \"Artist\", \"genres\": [\"rock\"] }]\n}""".data(using: .utf8)!
        let session = URLSessionMock(responses: [json])
        let api = SpotifyAPI(authService: unsafeBitCast(MockAuth(), to: SpotifyAuthService.self), session: session)
        do { _ = try await api.fetchTopArtists(limit: 5) } catch { XCTFail("Decoding failed: \(error)") }
    }
}

// Minimal URLSession mock
final class URLSessionMock: URLSession {
    private let responses: [Data]
    init(responses: [Data]) { self.responses = responses }
    override func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        let data = responses.first ?? Data()
        let resp = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
        return (data, resp)
    }
}