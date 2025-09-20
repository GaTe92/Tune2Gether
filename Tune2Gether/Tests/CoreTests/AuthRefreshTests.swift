import XCTest
@testable import Core

final class AuthRefreshTests: XCTestCase {
    func testRefreshSkipsWhenFarFromExpiry() async throws {
        let service = TestAuthService(expiryOffset: 3600)
        let token = try await service.ensureValidAccessToken()
        XCTAssertEqual(token, "initial")
        XCTAssertFalse(service.didRefresh)
    }
    func testRefreshWhenNearExpiry() async throws {
        let service = TestAuthService(expiryOffset: 10)
        _ = try await service.ensureValidAccessToken()
        XCTAssertTrue(service.didRefresh)
    }
}

actor TestAuthService: SpotifyAuthService {
    var didRefresh = false
    init(expiryOffset: TimeInterval) {
        super.init(clientID: "id", redirectURI: URL(string: "tune2gether://callback")!, scopes: [], authSessionProvider: Dummy(), secureStore: InMemorySecureStore())
        let tokens = SpotifyTokens(accessToken: "initial", refreshToken: "refresh", expiresAt: Date().addingTimeInterval(expiryOffset))
        Task { await setTokens(tokens) }
    }
    private func setTokens(_ t: SpotifyTokens) { self.tokens = t }
    override fileprivate func refreshIfNeeded() async throws { didRefresh = true; try await super.refreshIfNeeded() }
}

final class Dummy: AuthSessionProviding { func startAuthSession(url: URL, callbackScheme: String) async throws -> URL { url } }