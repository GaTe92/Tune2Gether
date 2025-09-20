import Foundation

#if DEBUG
public struct MockSpotifyAPI: SpotifyAPIProtocol {
    public var topArtists: [Artist]
    public var topTracks: [Track]
    public init(artists: [Artist] = [], tracks: [Track] = []) {
        self.topArtists = artists
        self.topTracks = tracks
    }
    public func fetchTopArtists(limit: Int) async throws -> [Artist] { Array(topArtists.prefix(limit)) }
    public func fetchTopTracks(limit: Int) async throws -> [Track] { Array(topTracks.prefix(limit)) }
}
#endif
