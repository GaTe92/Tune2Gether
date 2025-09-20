import XCTest
@testable import Features
@testable import Core

final class ProfileViewModelTests: XCTestCase {
    func testLoadSetsUser() async {
        let vm = ProfileViewModel { UserProfile(id: "1", displayName: "Tester") }
        await vm.load()
        XCTAssertEqual(vm.user?.displayName, "Tester")
    }
}
