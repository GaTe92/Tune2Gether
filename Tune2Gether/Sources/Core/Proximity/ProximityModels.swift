import Foundation

public enum DistanceBucket: String, Codable, Sendable { case immediate, near, far, unknown }

public struct ProximityPeer: Identifiable, Codable, Hashable, Sendable {
    public let id: String              // Rolling ID string (hex)
    public var friendID: String?       // Known mapping after handshake
    public var lastRSSI: Int
    public var updatedAt: Date
    public var bucket: DistanceBucket
    public var confidence: Double
    public var bearingDegrees: Double? // Optional direction (0-360, 0 = North) if available
    public init(id: String, friendID: String? = nil, lastRSSI: Int, updatedAt: Date, bucket: DistanceBucket, confidence: Double, bearingDegrees: Double? = nil) {
        self.id = id; self.friendID = friendID; self.lastRSSI = lastRSSI; self.updatedAt = updatedAt; self.bucket = bucket; self.confidence = confidence; self.bearingDegrees = bearingDegrees
    }
}

public protocol RollingIDGenerating: Sendable {
    func currentID(at date: Date) -> String
}

public protocol DistanceEstimating: Sendable {
    func addSample(rssi: Int) -> (DistanceBucket, Double)
}

public protocol BLEAdvertising: AnyObject {
    func startAdvertising(id: String) async
    func stopAdvertising() async
}

public protocol BLEScanning: AnyObject {
    var onPeerDiscovered: ((String, Int) -> Void)? { get set } // (rollingID, RSSI)
    func startScanning() async
    func stopScanning() async
}

// MARK: - Heading Provider
public protocol HeadingProviding: Sendable {
    func currentHeadingDegrees() -> Double?
}

public struct StaticHeadingProvider: HeadingProviding { private let value: Double?; public init(_ value: Double?) { self.value = value } ; public func currentHeadingDegrees() -> Double? { value } }

// MARK: - Direction Estimation
public protocol DirectionEstimating: Sendable {
    mutating func addSample(rssi: Int, headingDegrees: Double, timestamp: Date) -> (bearing: Double?, confidence: Double)
}

public struct StubDirectionEstimator: DirectionEstimating {
    public init() {}
    public mutating func addSample(rssi: Int, headingDegrees: Double, timestamp: Date) -> (bearing: Double?, confidence: Double) { (nil, 0) }
}
