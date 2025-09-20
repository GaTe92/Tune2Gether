#if os(macOS)
import Foundation

/// macOS no‑op stub so the package can build for tests / previews.
/// The real implementation lives in ProximityManager.swift under #if os(iOS).
public actor ProximityManager {
    public struct Config: Sendable {
        public let pruneAfter: TimeInterval
        public init(pruneAfter: TimeInterval = 60) {self.pruneAfter = pruneAfter}
    }

    public init(config: Config = .init()) {}

    public func start() async {}
    public func stop() async {}
    public func currentPeers() -> [ProximityPeer] { [] }
}
#endif
