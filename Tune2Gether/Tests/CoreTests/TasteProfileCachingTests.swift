import XCTest
@testable import Core

final class TasteProfileCachingTests: XCTestCase {
    actor FakeAPI: SpotifyAPIProtocol {
        var artistCalls = 0
        var trackCalls = 0
        func fetchTopArtists(limit: Int) async throws -> [Artist] { artistCalls += 1; return [Artist(id: "a", name: "A", genres: ["rock"]) ] }
        func fetchTopTracks(limit: Int) async throws -> [Track] { trackCalls += 1; return [Track(id: "t", name: "T", artistNames: ["A"], previewURL: nil)] }
    }

    func testCachingUsesCachedValues() async throws {
        let api = FakeAPI()
        let svc = TasteProfileService(api: api)
        let first = try await svc.buildTasteProfile()
        let second = try await svc.buildTasteProfile()
        XCTAssertEqual(first.vector.dimensions, second.vector.dimensions)
        let counts = await (api.artistCalls, api.trackCalls)
        XCTAssertEqual(counts.0, 1)
        XCTAssertEqual(counts.1, 1)
    }
}