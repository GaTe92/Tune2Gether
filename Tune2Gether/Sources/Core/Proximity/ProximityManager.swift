#if os(iOS)
import Foundation
import CoreBluetooth
import CoreMotion

public actor ProximityManager {
    public struct Config: Sendable {
        public let pruneAfter: TimeInterval
        public init(pruneAfter: TimeInterval = 60) { self.pruneAfter = pruneAfter }
    }

    private let rolling: RollingIDGenerating
    private let advertiser: BLEAdvertising
    private let scanner: BLEScanning
    private let config: Config
    private let headingProvider: HeadingProviding?

    private struct PeerContext {
        var peer: ProximityPeer
        var distance: DistanceEstimator
        var direction: SimpleDirectionEstimator
    }

    private var peers: [String: PeerContext] = [:]
    private var pruningTask: Task<Void, Never>? = nil

    public init(
        rolling: RollingIDGenerating,
        advertiser: BLEAdvertising,
        scanner: BLEScanning,
        headingProvider: HeadingProviding? = nil,
        config: Config = .init()
    ) {
        self.rolling = rolling
        self.advertiser = advertiser
        self.scanner = scanner
        self.config = config
        self.headingProvider = headingProvider
        Log.debug("ProximityManager init heading=\(headingProvider != nil)", category: .proximity)
    }

    public func start() async {
        Log.info("ProximityManager start", category: .proximity)
        await advertiser.startAdvertising(id: rolling.currentID(at: Date()))
        scanner.onPeerDiscovered = { [weak self] id, rssi in
            Task { await self?.handle(rid: String(id), rssi: rssi) }
        }
        await scanner.startScanning()
        pruningTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 5_000_000_000)
                await self?.prune()
            }
        }
    }

    public func stop() async {
        Log.info("ProximityManager stop", category: .proximity)
        await advertiser.stopAdvertising()
        await scanner.stopScanning()
        pruningTask?.cancel()
        pruningTask = nil
    }

    public func currentPeers() -> [ProximityPeer] {
        peers.values.map { $0.peer }.sorted { $0.updatedAt > $1.updatedAt }
    }

    private func handle(rid: String, rssi: Int) {
        let now = Date()
        if peers[rid] == nil {
            peers[rid] = PeerContext(
                peer: ProximityPeer(id: rid, lastRSSI: rssi, updatedAt: now, bucket: .unknown, confidence: 0),
                distance: DistanceEstimator(),
                direction: SimpleDirectionEstimator()
            )
        }
        guard var ctx = peers[rid] else { return }
        let (bucket, conf) = ctx.distance.addSample(rssi: rssi)
        ctx.peer.lastRSSI = rssi
        ctx.peer.updatedAt = now
        ctx.peer.bucket = bucket
        ctx.peer.confidence = conf
        if let heading = headingProvider?.currentHeadingDegrees() {
            var d = ctx.direction
            let dirResult = d.addSample(rssi: rssi, headingDegrees: heading, timestamp: now)
            ctx.direction = d
            if let bearing = dirResult.bearing {
                ctx.peer.bearingDegrees = bearing
            }
        }
        peers[rid] = ctx
    }

    private func prune() {
        let threshold = Date().addingTimeInterval(-config.pruneAfter)
        peers = peers.filter { $0.value.peer.updatedAt > threshold }
        Log.debug("Prune complete remaining=\(peers.count)", category: .proximity)
    }
}
#endif
