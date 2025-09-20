import SwiftUI
import Core

@MainActor
final class FriendsViewModel: ObservableObject {
    @Published var friends: [Friend] = []
    @Published var newName: String = ""
    private let store: FriendStore
    init(store: FriendStore) { self.store = store }
    func load() async { friends = await store.list() }
    func add() async {
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        await store.add(Friend(displayName: name))
        newName = ""
        friends = await store.list()
    }
    func remove(at offsets: IndexSet) async {
        for idx in offsets { let id = friends[idx].id; await store.remove(id: id) }
        friends = await store.list()
    }
}

public struct FriendsView: View {
    @StateObject private var viewModel: FriendsViewModel
    public init(store: FriendStore) { _viewModel = StateObject(wrappedValue: FriendsViewModel(store: store)) }
    public var body: some View {
        List {
            Section(header: Text("Add Friend")) {
                HStack {
                    TextField("Display name", text: $viewModel.newName)
                    Button("Add") { Task { await viewModel.add() } }
                        .disabled(viewModel.newName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            Section(header: Text("Friends")) {
                if viewModel.friends.isEmpty { Text("No friends yet") }
                ForEach(viewModel.friends) { friend in
                    HStack { Text(friend.displayName).font(.body) }
                }
                .onDelete { offsets in Task { await viewModel.remove(at: offsets) } }
            }
        }
        .task { await viewModel.load() }
        .navigationTitle("Friends")
    }
}

#Preview { FriendsView(store: FriendStore()) }