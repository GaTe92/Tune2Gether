import SwiftUI
import Core

@MainActor
final class GroupEventsViewModel: ObservableObject {
    @Published var friends: [Friend] = []
    @Published var selected: Set<String> = []
    @Published var recommended: [Event] = []
    @Published var summary: GroupMatchSummary?
    private let friendStore: FriendStore
    private let groupMatching: GroupMatchingService
    private let eventService: GroupEventRecommendationService
    private let eventsProvider: () async throws -> [Event]
    private let currentUserProvider: () async throws -> UserProfile
    init(friendStore: FriendStore, matching: MatchingService, eventsProvider: @escaping () async throws -> [Event], currentUserProvider: @escaping () async throws -> UserProfile) {
        self.friendStore = friendStore
        self.groupMatching = GroupMatchingService(matchingService: matching)
        self.eventService = GroupEventRecommendationService()
        self.eventsProvider = eventsProvider
        self.currentUserProvider = currentUserProvider
    }
    func loadFriends() async { friends = await friendStore.list() }
    func toggle(id: String) { if selected.contains(id) { selected.remove(id) } else { selected.insert(id) } }
    func compute() async {
        do {
            let me = try await currentUserProvider()
            let chosenProfiles = await friendStore.list().filter { selected.contains($0.id) }.compactMap { $0.profile }
            let groupUsers = [me] + chosenProfiles
            guard groupUsers.count > 1 else { summary = nil; recommended = []; return }
            let summary = await groupMatching.groupSummary(groupUsers)
            let events = try await eventsProvider()
            let recs = await eventService.recommendEvents(for: summary, from: events)
            self.summary = summary
            self.recommended = recs
        } catch { }
    }
}

public struct GroupEventsView: View {
    @StateObject private var vm: GroupEventsViewModel
    public init(friendStore: FriendStore, matching: MatchingService, eventsProvider: @escaping () async throws -> [Event], currentUserProvider: @escaping () async throws -> UserProfile) {
        _vm = StateObject(wrappedValue: GroupEventsViewModel(friendStore: friendStore, matching: matching, eventsProvider: eventsProvider, currentUserProvider: currentUserProvider))
    }
    public var body: some View {
        VStack(spacing: 0) {
            List {
                Section("Select Friends") {
                    ForEach(vm.friends) { friend in
                        Button {
                            vm.toggle(id: friend.id)
                        } label: {
                            HStack {
                                Image(systemName: vm.selected.contains(friend.id) ? "checkmark.circle.fill" : "circle")
                                Text(friend.displayName)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                if let summary = vm.summary {
                    Section("Group Summary") {
                        Text(String(format: "Avg Score %.0f", summary.averagePairwiseScore))
                        if !summary.sharedGenres.isEmpty { Text("Shared: " + summary.sharedGenres.prefix(6).joined(separator: ", ")) }
                        if !summary.dominantGenres.isEmpty { Text("Dominant: " + summary.dominantGenres.prefix(6).joined(separator: ", ")) }
                    }
                }
                if !vm.recommended.isEmpty {
                    Section("Recommended Events") {
                        ForEach(vm.recommended) { ev in
                            VStack(alignment: .leading) {
                                Text(ev.name).font(.headline)
                                Text(ev.city + ", " + ev.country).font(.caption)
                                if !ev.genres.isEmpty { Text(ev.genres.prefix(5).joined(separator: ", ")).font(.caption2) }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
            }
            Button(action: { Task { await vm.compute() } }) {
                Text("Compute Recommendations").frame(maxWidth: .infinity).padding().background(Color.accentColor).foregroundColor(.white).cornerRadius(12)
            }
            .padding()
        }
        .navigationTitle("Group Events")
        .task { await vm.loadFriends() }
    }
}

#Preview { GroupEventsView(friendStore: FriendStore(), matching: MatchingService(), eventsProvider: { [] }, currentUserProvider: { UserProfile(id: "me", displayName: "Me") }) }