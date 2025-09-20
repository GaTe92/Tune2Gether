import SwiftUI
import Core
import Features

public struct AppFlowView: View {
    @State private var isAuthenticated = false
    @ObservedObject private var appState = AppState.shared
    public let startAuth: () async throws -> Bool
    public let hasConfiguredClient: Bool
    public init(hasConfiguredClient: Bool, startAuth: @escaping () async throws -> Bool) {
        self.hasConfiguredClient = hasConfiguredClient
        self.startAuth = startAuth
    }
    public var body: some View {
        ZStack(alignment: .top) {
            if isAuthenticated { MainTabView() }
            else {
                OnboardingView(hasConfiguredClient: hasConfiguredClient) {
                    do { let ok = try await startAuth(); if ok { isAuthenticated = true } ; return ok }
                    catch { throw error }
                }
            }
            if !appState.isOnline { OfflineBanner() }
        }
    }
}

struct OfflineBanner: View {
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "wifi.slash")
            Text("Offline mode – some data may be stale")
                .font(.footnote)
        }
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity)
        .background(Color.red.opacity(0.9))
        .foregroundColor(.white)
        .transition(.move(edge: .top).combined(with: .opacity))
        .animation(.easeInOut(duration: 0.25), value: UUID())
    .accessibilityElement(children: .combine)
    .accessibilityLabel("Offline mode")
    .accessibilityHint("Some data may be outdated until connection returns")
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            NavigationStack { ProfileView(viewModel: ProfileViewModel { UserProfile(id: "me", displayName: "You") }) }
                .tabItem { Label("Profile", systemImage: "person") }
            NavigationStack {
                let di = DIContainer.shared
                MatchesView(viewModel: MatchesViewModel(friendStore: di.services.friendStore ?? FriendStore(), matching: di.services.matching ?? MatchingService(), currentUserProvider: {
                    //Minimal placeholder current user
                    UserProfile(id: "me", displayName: "You")
                }))
            }
                .tabItem { Label("Matches", systemImage: "heart") }
            NavigationStack { EventsView { [] } }
                .tabItem { Label("Events", systemImage: "music.note.list") }
            NavigationStack { RecommendationsView { [] } }
                .tabItem { Label("For You", systemImage: "sparkles") }
            NavigationStack { ProximityTabWrapper() }
                .tabItem { Label("Nearby", systemImage: "antenna.radiowaves.left.and.right") }
        }
    }
}

struct ProximityTabWrapper: View {
    @StateObject private var settings = UserSettings()
    @StateObject private var flagStore = FeatureFlagStore.shared
    @State private var manager: ProximityManager = ProximityManager.makeDefault()
    private func rebuildManager() {
        let headingProvider: HeadingProviding? = flagStore.isEnabled(.advancedHeading) ? CoreMotionHeadingProvider() : nil
        manager = ProximityManager.makeDefault(headingProvider: headingProvider)
        Task { await manager.start() }
    }
    @AppStorage("hasSeenProximityEducation") private var hasSeenProximityEducation = false
    @State private var showEducation = false
    var body: some View {
        if settings.proximityEnabled {
            ProximityView(manager: manager)
                .toolbar { Toggle(isOn: $settings.proximityEnabled) { Image(systemName: settings.proximityEnabled ? "antenna.radiowaves.left.and.right" : "slash.circle") }.toggleStyle(.switch).accessibilityLabel("Proximity Enabled") }
                .onAppear { if !hasSeenProximityEducation { showEducation = true } }
                .onAppear { rebuildManager() }
                .onChange(of: flagStore.all()) { _ in rebuildManager() }
                .sheet(isPresented: $showEducation) {
                    ProximityEducationView(dismiss: {
                        hasSeenProximityEducation = true
                        showEducation = false
                    })
                }
        } else {
            VStack(spacing: 16) {
                Text("Enable Nearby Discovery")
                    .font(.title3).bold()
                Text("Share anonymous Bluetooth signals to see friends close by. This uses no GPS and rotates identifiers for privacy.")
                    .font(.subheadline).multilineTextAlignment(.center)
                Button {
                    settings.proximityEnabled = true
                } label: { Text("Turn On Proximity")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .padding(.top, 8)
                Spacer()
            }
            .padding()
            .navigationTitle("Nearby")
        }
    }
}

struct ProximityEducationView: View {
    let dismiss: () -> Void
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Image(systemName: "antenna.radiowaves.left.and.right")
                        .font(.system(size: 48))
                        .foregroundColor(.accentColor)
                        .frame(maxWidth: .infinity)
                    Text("How Nearby Discovery Works").font(.title2).bold()
                    Group {
                        Text("1. Anonymous IDs") + Text(" – Your device broadcasts a random rotating identifier every few minutes.")
                        Text("2. No Location Tracking") + Text(" – We don't use GPS; only Bluetooth strength & heading estimate on-device.")
                        Text("3. Privacy First") + Text(" – IDs rotate and can't be linked back without your consent.")
                        Text("4. Battery Friendly") + Text(" – Low-power advertising & scanning strategies are used.")
                    }.font(.subheadline)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Data Shared").font(.headline)
                        Text("Ephemeral rolling identifier, signal strength, approximate heading (if enabled).").font(.caption)
                        Text("Not Shared").font(.headline).padding(.top, 4)
                        Text("Your name, playlists, exact location, or Spotify account details.").font(.caption)
                    }
                    Link("Privacy & Data Details", destination: URL(string: "https://example.com/privacy")!)
                        .font(.subheadline)
                        .padding(.top, 8)
                    Button(action: dismiss) {
                        Text("Got it")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.accentColor)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .padding(.top, 12)
                }
                .padding()
            }
            .navigationTitle("Nearby Privacy")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close", action: dismiss) } }
        }
    }
}
