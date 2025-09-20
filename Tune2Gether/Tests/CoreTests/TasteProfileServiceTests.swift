import XCTest
@testable import Core

final class TasteProfileServiceTests: XCTestCase {
    actor MockAPI: SpotifyAPIProtocol {
        func fetchTopArtists(limit: Int) async throws -> [Artist] { [Artist(id: "a1", name: "Artist", genres: ["rock","alt"]) ] }
        func fetchTopTracks(limit: Int) async throws -> [Track] { [Track(id: "t1", name: "Track", artistNames: ["Artist"])] }
    }
    func testBuildTasteProfile() async throws {
        let service = TasteProfileService(api: MockAPI())
        let result = try await service.buildTasteProfile()
        XCTAssertFalse(result.artists.isEmpty)
        XCTAssertFalse(result.tracks.isEmpty)
        XCTAssertFalse(result.vector.dimensions.isEmpty)
    }
}

final class GroupMatchingServiceTests: XCTestCase {
    func testGroupSummaryAndEventRecommendation() async throws {
        let matching = MatchingService()
        let groupService = GroupMatchingService(matchingService: matching)
        let eventService = GroupEventRecommendationService()
        let u1 = UserProfile(id: "u1", displayName: "A", genres: ["rock","indie"], topArtists: [], topTracks: [], tasteVector: TasteVector(dimensions: ["rock":1]))
        let u2 = UserProfile(id: "u2", displayName: "B", genres: ["rock","metal"], topArtists: [], topTracks: [], tasteVector: TasteVector(dimensions: ["rock":0.8]))
        let summary = groupService.groupSummary([u1,u2])
        XCTAssertTrue(summary.sharedGenres.contains("rock"))
        let events: [Event] = [
            Event(id: "e1", name: "Rock Fest", city: "X", country: "DE", startDate: Date(), endDate: Date(), genres: ["rock"], website: nil, instagramHandle: nil),
            Event(id: "e2", name: "Jazz Fest", city: "Y", country: "DE", startDate: Date(), endDate: Date(), genres: ["jazz"], website: nil, instagramHandle: nil)
        ]
        let recs = eventService.recommendEvents(for: summary, from: events)
        XCTAssertEqual(recs.first?.id, "e1")
    }
}

final class ProximityTests: XCTestCase {
    func testRollingIDChangesAcrossInterval() async throws {
        let gen = RollingIDGenerator(interval: 1) // 1 second slots for test
        let id1 = await gen.currentID(at: Date())
        let id2 = await gen.currentID(at: Date().addingTimeInterval(2))
        XCTAssertNotEqual(id1, id2)
        XCTAssertEqual(id1.count, 24) // 12 bytes hex
    }
    func testDistanceEstimatorBuckets() {
        let est = DistanceEstimator()
        // Strong signal
        for _ in 0..<6 { _ = est.addSample(rssi: -50) }
        let (b1, _) = est.addSample(rssi: -48)
        XCTAssertEqual(b1, .immediate)
        // Medium
        let est2 = DistanceEstimator()
        for _ in 0..<6 { _ = est2.addSample(rssi: -63) }
        let (b2, _) = est2.addSample(rssi: -62)
        XCTAssertEqual(b2, .near)
        // Far
        let est3 = DistanceEstimator()
        for _ in 0..<6 { _ = est3.addSample(rssi: -85) }
        let (b3, _) = est3.addSample(rssi: -82)
        XCTAssertEqual(b3, .far)
    }
}
