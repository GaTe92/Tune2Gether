import XCTest
@testable import Core

final class ErrorMapperTests: XCTestCase {
    func testDirectAppErrorPassThrough() {
        XCTAssertEqual(ErrorMapper.map(AppError.decoding), .decoding)
    }

    func testURLErrorNotConnectedMapsToNetworkUnavailable() {
        let err = URLError(.notConnectedToInternet)
        XCTAssertEqual(ErrorMapper.map(err), .networkUnavailable)
    }

    func testUserMessages() {
        XCTAssertEqual(ErrorMapper.userMessage(for: .networkUnavailable).contains("No connection"), true)
        XCTAssertEqual(ErrorMapper.userMessage(for: .unauthorized).contains("Session"), true)
    }
}