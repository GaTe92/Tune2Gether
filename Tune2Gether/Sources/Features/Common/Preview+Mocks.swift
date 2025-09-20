#if DEBUG
import SwiftUI
import Core

struct PreviewMocks {
    static func tasteProfileService() -> TasteProfileService {
        let artists = (1...5).map { Artist(id: "a\($0)", name: "Artist \($0)", genres: ["genre\($0)"]) }
        let tracks = (1...5).map { Track(id: "t\($0)", name: "Track \($0)", artistNames: ["Artist \($0)"]) }
        let api = MockSpotifyAPI(artists: artists, tracks: tracks)
        let taste = TasteProfileService(api: api)
        return taste
    }
}

struct ProfilePreviewWrapper: View {
    let vm: ProfileViewModel
    init() {
        let service = PreviewMocks.tasteProfileService()
        self.vm = ProfileViewModel {
            let result = try await service.buildTasteProfile()
            let sortedGenres = result.vector.dimensions.sorted{ $0.value > $1.value}.map {$0.key}
            let topGenres = Array(sortedGenres.prefix(8))
            return UserProfile(
                id: "preview",
                displayName: "Preview User",
                genres: topGenres,
                topArtists: result.artists,
                topTracks: result.tracks,
                tasteVector: result.vector
            )
        }
    }
    var body: some View { ProfileView(viewModel: vm) }
}

#Preview("Profile with Mock Data") {
    ProfilePreviewWrapper()
}
#endif
