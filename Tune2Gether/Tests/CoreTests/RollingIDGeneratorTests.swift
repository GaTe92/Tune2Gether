import XCTest
@testable import Core

final class RollingIDGeneratorTests: XCTestCase {
    func testStableIDWithinSameSlot() async throws {
        let seed = Data(repeating: 0xAA, count: 32)
        let gen = RollingIDGenerator(seed: seed, interval: 10) // 10s test slot
        let t1 = Date(timeIntervalSince1970: 1000)
        let t2 = Date(timeIntervalSince1970: 1005) // same slot
        let id1 = await gen.currentID(at: t1)
        let id2 = await gen.currentID(at: t2)
        XCTAssertEqual(id1, id2, "ID should remain stable within interval")
    }

    func testDifferentSlotsProduceDifferentIDs() async throws {
        let seed = Data(repeating: 0xBB, count: 32)
        let gen = RollingIDGenerator(seed: seed, interval: 10)
        let t1 = Date(timeIntervalSince1970: 2000)
        let t2 = Date(timeIntervalSince1970: 2011) // next slot (>10s)
        let id1 = await gen.currentID(at: t1)
        let id2 = await gen.currentID(at: t2)
        XCTAssertNotEqual(id1, id2, "IDs should rotate across slots")
    }
}
