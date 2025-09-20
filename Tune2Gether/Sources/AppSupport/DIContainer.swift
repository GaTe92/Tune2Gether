import Foundation
import Core
import Features

public final class DIContainer: Sendable {
    public static let shared = DIContainer()
    public struct Services {
        public var tasteProfile: TasteProfileService?
        public var matching: MatchingService?
    public var friendStore: FriendStore?
    public var auth: SpotifyAuthService?
    public var networkMonitor: NetworkMonitor?
        public init(
            tasteProfile: TasteProfileService? = nil,
            matching: MatchingService? = nil,
            friendStore: FriendStore? = nil,
            auth: SpotifyAuthService? = nil,
            networkMonitor: NetworkMonitor? = nil
        ) {
            self.tasteProfile = tasteProfile
            self.matching = matching
            self.friendStore = friendStore
            self.auth = auth
            self.networkMonitor = networkMonitor
        }
    }
    public private(set) var services = Services()
    private init() {}
    public func configure(services: Services) { self.services = services }
}
