import XCTest
import SwiftUI
@testable import Core
@testable import Features
@testable import AppSupport

final class AccessibilityInstantiationTests: XCTestCase {
    func testAppFlowViewInstantiation() {
        let exp = expectation(description: "Instantiate AppFlowView")
        // Provide a minimal closure that returns false (not yet authenticated)
        let view = AppFlowView(hasConfiguredClient: false, startAuth: { return false })
        // Render using UIHostingController to ensure no dynamic crashes
        let hosting = UIHostingController(rootView: view)
        XCTAssertNotNil(hosting.view)
        exp.fulfill()
        wait(for: [exp], timeout: 1)
    }
}
