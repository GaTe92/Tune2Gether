import Foundation
import CryptoKit

public actor RollingIDGenerator: RollingIDGenerating {
    private let seed: Data
    private let interval: TimeInterval
    public init(seed: Data = RollingIDGenerator.randomSeed(), interval: TimeInterval = 15 * 60) { // 15 min default
        self.seed = seed
        self.interval = interval
    }
    public static func randomSeed() -> Data { Data((0..<32).map { _ in UInt8.random(in: 0...255) }) }
    nonisolated public func currentID(at date: Date = Date()) -> String {
        let slot = UInt64(date.timeIntervalSince1970 / interval)
        var slotData = withUnsafeBytes(of: slot.bigEndian, Array.init)
        slotData.append(contentsOf: seed)
        let digest = SHA256.hash(data: Data(slotData))
        // Take first 12 bytes for compactness
        return digest.prefix(12).map { String(format: "%02x", $0) }.joined()
    }
}
