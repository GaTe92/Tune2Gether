import SwiftUI
import Core

public final class ProfileViewModel: ObservableObject {
    @Published public private(set) var user: UserProfile?
    @Published public private(set) var isLoading = false
    @Published public private(set) var error: String?
    public typealias Loader = () async throws -> UserProfile
    private let loader: Loader
    private var loadTask: Task<Void, Never>? = nil
    public init(loader: @escaping Loader) { self.loader = loader }
    @MainActor public func load() async {
        if isLoading { return }
        loadTask?.cancel()
        isLoading = true
        let task = Task { [loader] in
            defer { Task { @MainActor in self.isLoading = false } }
            do {
                let u = try await loader()
                await MainActor.run { self.user = u; self.error = nil }
            } catch {
                let mapped = ErrorMapper.map(error)
                let msg = ErrorMapper.userMessage(for: mapped)
                await MainActor.run { self.error = msg }
            }
        }
        loadTask = task
        await task.value
    }
    deinit { loadTask?.cancel() }
}

public struct ProfileView: View {
    @StateObject var viewModel: ProfileViewModel
    public init(viewModel: @autoclosure @escaping () -> ProfileViewModel) { _viewModel = StateObject(wrappedValue: viewModel()) }
    public var body: some View {
        Group {
            if let user = viewModel.user {
                ScrollView { VStack(alignment: .leading, spacing: 16) {
                    Text(user.displayName).font(.title2).bold()
                    if !user.genres.isEmpty { Text("Top Genres: " + user.genres.prefix(8).joined(separator: ", ")) }
                    if !user.topArtists.isEmpty { Text("Top Artists: " + user.topArtists.prefix(5).map { $0.name }.joined(separator: ", ")) }
                }.padding() }
            } else if viewModel.isLoading { ProfileSkeleton().task { await viewModel.load() } }
            else if let err = viewModel.error { VStack(spacing: 12) {
                Text(err).foregroundColor(.red).multilineTextAlignment(.center)
                Button("Retry") { Task { await viewModel.load() } }
            } }
            else { Text("No profile loaded").task { await viewModel.load() } }
        }
        .navigationTitle("Profile")
        .overlay(alignment: .top) {
            if let err = viewModel.error {
                Text(err)
                    .padding(8)
                    .background(Color.red.opacity(0.85))
                    .foregroundColor(.white)
                    .cornerRadius(8)
                    .padding()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
}

#Preview { ProfileView(viewModel: ProfileViewModel { UserProfile(id: "123", displayName: "Demo User") }) }
