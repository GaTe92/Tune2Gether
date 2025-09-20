import XCTest
@testable import Core

final class DirectionEstimatorTests: XCTestCase {
    func testDirectionStabilizesWithConsistentHeading() {
        var est = SimpleDirectionEstimator()
        var bearingValues: [Double] = []
        for i in 0..<10 {
            let result = est.addSample(rssi: -50 + (i % 2), headingDegrees: 30, timestamp: Date().addingTimeInterval(Double(i)))
            if let b = result.bearing { bearingValues.append(b) }
        }
        XCTAssertTrue(bearingValues.allSatisfy { abs($0 - 30) < 25 }, "Bearing deviated unexpectedly: \(bearingValues)")
    }
}