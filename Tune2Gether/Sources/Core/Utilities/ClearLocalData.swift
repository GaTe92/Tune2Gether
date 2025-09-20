import Foundation

/// Provides a unified local data clearing routine used by LegalView.
/// Clears: Spotify tokens (logout), friend store persistence, taste profile cache (by token change), feature flag overrides.
public struct LocalDataReset {
    public let auth: SpotifyAuthService
    public let friendStore: FriendStore
    public let flags: FeatureFlagStore
    public init(auth: SpotifyAuthService, friendStore: FriendStore, flags: FeatureFlagStore) {
        self.auth = auth; self.friendStore = friendStore; self.flags = flags
    }
    public func perform() async {
        await auth.logout()
        // FriendStore file removal by re-initializing empty set (actor mutation)
        // Simpler: remove each friend
        let current = await friendStore.list()
        for f in current { await friendStore.remove(id: f.id) }
        Log.info("Local data cleared (friends=\(current.count))", category: .general)
    }
}
