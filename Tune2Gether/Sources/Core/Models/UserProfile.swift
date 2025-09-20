import Foundation

public struct UserProfile: Identifiable, Codable, Sendable {
    public let id: String
    public var displayName: String
    public var avatarURL: URL?
    public var country: String?
    public var genres: [String]
    public var topArtists: [Artist]
    public var topTracks: [Track]
    public var tasteVector: TasteVector?
    public init(id: String, displayName: String, avatarURL: URL? = nil, country: String? = nil, genres: [String] = [], topArtists: [Artist] = [], topTracks: [Track] = [], tasteVector: TasteVector? = nil) {
        self.id = id
        self.displayName = displayName
        self.avatarURL = avatarURL
        self.country = country
        self.genres = genres
        self.topArtists = topArtists
        self.topTracks = topTracks
        self.tasteVector = tasteVector
    }
}

public struct Artist: Identifiable, Codable, Hashable, Sendable { public let id: String; public var name: String; public var genres: [String]; public init(id: String, name: String, genres: [String]) { self.id=id; self.name=name; self.genres=genres } }
public struct Track: Identifiable, Codable, Hashable, Sendable { public let id: String; public var name: String; public var artistNames: [String]; public var previewURL: URL?; public init(id: String, name: String, artistNames: [String], previewURL: URL? = nil) { self.id=id; self.name=name; self.artistNames=artistNames; self.previewURL=previewURL } }

public struct TasteVector: Codable, Sendable { public var dimensions: [String: Double]; public init(dimensions: [String: Double]) { self.dimensions = dimensions } }

public struct MatchResult: Codable, Sendable { public var userA: String; public var userB: String; public var score: Double; public var sharedGenres: [String]; public var sharedArtists: [Artist]; public init(userA: String, userB: String, score: Double, sharedGenres: [String], sharedArtists: [Artist]) { self.userA=userA; self.userB=userB; self.score=score; self.sharedGenres=sharedGenres; self.sharedArtists=sharedArtists } }

public struct Event: Identifiable, Codable, Hashable, Sendable { public let id: String; public var name: String; public var city: String; public var country: String; public var startDate: Date; public var endDate: Date; public var genres: [String]; public var website: URL?; public var instagramHandle: String?; public init(id: String, name: String, city: String, country: String, startDate: Date, endDate: Date, genres: [String], website: URL?, instagramHandle: String? = nil) { self.id=id; self.name=name; self.city=city; self.country=country; self.startDate=startDate; self.endDate=endDate; self.genres=genres; self.website=website; self.instagramHandle = instagramHandle } }
