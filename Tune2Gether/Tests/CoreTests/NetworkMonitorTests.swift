import XCTest
@testable import Core

final class NetworkMonitorTests: XCTestCase {
    final class MockPathMonitor: NWPathMonitoring {
        var pathUpdateHandler: ((NWPath) -> Void)?
        private(set) var started = false
        func start(queue: DispatchQueue) { started = true }
        func cancel() {}
        func simulate(status: NWPath.Status) {
            let path = DummyPath(status: status)
            pathUpdateHandler?(path)
        }
        private struct DummyPath: NWPath {
            let status: NWPath.Status
            var isExpensive: Bool { false }
            var isConstrained: Bool { false }
            var unsatisfiedReason: NWPath.UnsatisfiedReason { .notAvailable }
            var supportsDNS: Bool { true }
            var supportsIPv4: Bool { true }
            var supportsIPv6: Bool { true }
            var supportsTLS: Bool { true }
            var supportsQUIC: Bool { false }
            var localEndpoint: NWEndpoint? { nil }
            var remoteEndpoint: NWEndpoint? { nil }
            func usesInterfaceType(_ type: NWInterface.InterfaceType) -> Bool { false }
            var availableInterfaces: [NWInterface] { [] }
        }
    }

    func testStatusUpdates() async {
        let mock = MockPathMonitor()
        let state = AppState.shared
        let monitor = NetworkMonitor(appState: state, monitor: mock, queue: .main)
        monitor.start()
        mock.simulate(status: .unsatisfied)
        XCTAssertEqual(state.isOnline, false)
        mock.simulate(status: .satisfied)
        XCTAssertEqual(state.isOnline, true)
    }
}