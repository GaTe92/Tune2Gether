import SwiftUI
import Core

@MainActor
public struct SettingsView: View {
    @State private var showPrivacy = false
    @State private var showLogoutConfirm = false
    // Dependency injection removed to avoid importing AppSupport from Features
    public init() {}
    public var body: some View {
        Form {
            Section("Account") {
                Button("Logout") { showLogoutConfirm = true }
                    .foregroundColor(.red)
            }
            Section("Privacy & Data") {
                Button("Data & Privacy Details") { showPrivacy = true }
            }
            #if DEBUG
            Section("Debug") {
                NavigationLink("Feature Flags") { DebugFeatureFlagsView() }
            }
            #endif
            Section("About") {
                Text("Version 0.1.0 (Test Build)").font(.caption)
            }
        }
        .navigationTitle("Settings")
        .sheet(isPresented: $showPrivacy) { PrivacyInfoView() }
        .alert("Logout?", isPresented: $showLogoutConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Logout", role: .destructive) { Task { await performLogout() } }
        } message: { Text("You will need to sign in with Spotify again.") }
    }
    private func performLogout() async {
        //logout action now delegated via notification to keep features decoupled,
        NotificationCenter.default.post(name: .init("UserRequestedLogout"), object: nil)
    }
}

struct PrivacyInfoView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Data & Privacy").font(.title2).bold()
                    Text("We store only: tokens (secure keychain), local friend list, cached taste summary, rolling proximity IDs (ephemeral, not stored). No analytics or tracking.")
                    Text("You can revoke Spotify permissions at any time from your Spotify account security page.")
                    Text("Proximity uses anonymous Bluetooth IDs — no GPS.")
                }.padding()
            }
            .navigationTitle("Privacy")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
        }
    }
    @Environment(\.dismiss) private var dismiss
}

#Preview { SettingsView() }
