import Foundation

public struct Friend: Identifiable, Codable, Hashable, Sendable {

    public let id: String            // Stable UUID or derived from external account
    public var displayName: String
    public var avatarURL: URL?
    public var profile: UserProfile? // Cached snapshot of taste/profile (optional)
    public init(id: String = UUID().uuidString, displayName: String, avatarURL: URL? = nil, profile: UserProfile? = nil) {
        self.id = id; self.displayName = displayName; self.avatarURL = avatarURL; self.profile = profile
    }
    //Hash based solely on stable id. Equality is provided elsewhere / synthesized
    public static func == (lhs: Friend, rhs: Friend) -> Bool { lhs.id == rhs.id}
    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

public actor FriendStore {
    public enum Error: Swift.Error { case friendNotFound }
    private var friends: [Friend] = []
    private let storageURL: URL
    public init(filename: String = "friends.json") {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first ?? URL(fileURLWithPath: NSTemporaryDirectory())
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        self.storageURL = dir.appendingPathComponent(filename)
        loadFromDisk()
    }
    public func list() -> [Friend] { friends }
    public func add(_ friend: Friend) async { friends.append(friend); persist() }
    public func remove(id: String) async { friends.removeAll { $0.id == id }; persist() }
    public func updateProfile(for id: String, profile: UserProfile) async throws {
        guard let idx = friends.firstIndex(where: { $0.id == id }) else { throw Error.friendNotFound }
        friends[idx].profile = profile
        persist()
    }
    private func loadFromDisk() {
        guard let data = try? Data(contentsOf: storageURL) else { return }
        if let decoded = try? JSONDecoder().decode([Friend].self, from: data) { friends = decoded }
    }
    private func persist() {
        if let data = try? JSONEncoder().encode(friends) { try? data.write(to: storageURL) }
    }
}
