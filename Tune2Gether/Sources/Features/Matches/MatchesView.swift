import SwiftUI
import Core

public final class MatchesViewModel: ObservableObject {
    @Published public private(set) var matches: [MatchResult] = []
    @Published public var error: String?
    @Published public private(set) var isLoading = false
    private let friendStore: FriendStore
    private let matching: MatchingService
    private let currentUserProvider: () async throws -> UserProfile
    public init(friendStore: FriendStore, matching: MatchingService, currentUserProvider: @escaping () async throws -> UserProfile) {
        self.friendStore = friendStore; self.matching = matching; self.currentUserProvider = currentUserProvider
    }
    @MainActor public func load() async {
        if isLoading { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let me = try await currentUserProvider()
            let friends = await friendStore.list().compactMap { $0.profile }
            var results: [MatchResult] = []
            try await withThrowingTaskGroup(of: MatchResult.self) { group in
                for f in friends {
                    group.addTask { [matching] in await matching.compatibility(me, f) }
                }
                for try await r in group { results.append(r) }
            }
            matches = results.sorted { $0.score > $1.score }
            self.error = nil
        } catch {
            let mapped = ErrorMapper.map(error)
            self.error = ErrorMapper.userMessage(for: mapped)
        }
    }
}

public struct MatchesView: View {
    @StateObject var viewModel: MatchesViewModel
    public init(viewModel: @autoclosure @escaping () -> MatchesViewModel) { _viewModel = StateObject(wrappedValue: viewModel()) }
    public var body: some View {
        Group {
            if viewModel.isLoading {
                List(0..<6, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.secondary.opacity(0.15))
                        .frame(height: 52)
                        .redacted(reason: .placeholder)
                }
            } else {
                List(viewModel.matches, id: \.userB) { match in
                    VStack(alignment: .leading) {
                        Text("Match with: \(match.userB)").font(.headline)
                        Text(String(format: "Score %.0f", match.score))
                        if !match.sharedGenres.isEmpty { Text("Genres: \(match.sharedGenres.prefix(5).joined(separator: ", "))").font(.caption) }
                    }
                }
            }
        }
        .task { await viewModel.load() }
        .navigationTitle("Matches")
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

#Preview { MatchesView(viewModel: MatchesViewModel(friendStore: FriendStore(), matching: MatchingService(), currentUserProvider: { UserProfile(id: "me", displayName: "Me") })) }
