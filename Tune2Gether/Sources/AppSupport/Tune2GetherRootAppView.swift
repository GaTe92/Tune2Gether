#if os(iOS)
import SwiftUI
import Core
import Features

/// Root view that wires shared application state and renders the primary navigation UI.
/// Hosted by the external iOS App target's @main App.
public struct Tune2GetherRootAppView: View {
    @StateObject private var appState = AppState.shared
    public init() {}
    public var body: some View {
        AppFlowView(
            hasConfiguredClient: EnvironmentConfig.spotifyClientID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false,
            startAuth: {
                //Delegate to App's start flow is not available here; provide a no-op that returns false.
                // The real app wires a working startAuth from the @main entry.
                return false;
            }
        )
        .environmentObject(appState)
    }
}
#endif
