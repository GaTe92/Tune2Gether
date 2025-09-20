import Foundation

public enum FeatureFlag: String, CaseIterable, Sendable {
    case proximity
    case instagramMedia
    case groupMatching
    case proximityDirection
    case advancedHeading
}

public protocol FeatureFlagEvaluating: Sendable { func isEnabled(_ flag: FeatureFlag) -> Bool }

public struct StaticFeatureFlags: FeatureFlagEvaluating {
    private let enabled: Set<FeatureFlag>
    public init(enabled: Set<FeatureFlag> = [.groupMatching, .instagramMedia, .proximity]) { self.enabled = enabled }
    public func isEnabled(_ flag: FeatureFlag) -> Bool { enabled.contains(flag) }
}

public final class FeatureFlagStore: ObservableObject, FeatureFlagEvaluating {
    public static let shared = FeatureFlagStore()
    @Published private var flags: Set<FeatureFlag>
    private let storageKey = "feature_flags_v1"
    private init() {
        if let raw = UserDefaults.standard.array(forKey: storageKey) as? [String] {
            flags = Set(raw.compactMap(FeatureFlag.init(rawValue:)))
        } else {
            flags = [.groupMatching, .instagramMedia, .proximity]
        }
    }
    public func isEnabled(_ flag: FeatureFlag) -> Bool { flags.contains(flag) }
    public func toggle(_ flag: FeatureFlag) {
        if flags.contains(flag) { flags.remove(flag) } else { flags.insert(flag) }
        persist()
    }
    public func set(_ flag: FeatureFlag, enabled: Bool) {
        if enabled { flags.insert(flag) } else { flags.remove(flag) }
        persist()
    }
    private func persist() {
        UserDefaults.standard.set(Array(flags.map { $0.rawValue }), forKey: storageKey)
    }
    public func all() -> [FeatureFlag] { Array(flags) }
}
