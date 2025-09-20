import Foundation

public extension ProximityManager {
    static func makeDefault(headingProvider: HeadingProviding? = nil) -> ProximityManager {
        #if os(iOS)
        return ProximityManager(rolling: RollingIDGenerator(),
                                advertiser: BLEAdvertiser(),
                                scanner: BLEScanner(),
                                headingProvider: headingProvider
        )
        #else
        return ProximityManager()
        #endif
    }
}
