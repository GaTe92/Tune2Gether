import SwiftUI
import Core
import Features
import AppSupport

/// Validates that required environment keys are present early and surfaces developer-facing diagnostics.
enum EnvironmentValidator {
    struct MissingKey: Identifiable { let id = UUID(); let name: String }
    static func missingRequiredKeys() -> [MissingKey] {
        var missing: [MissingKey] = []
        if EnvironmentConfig.spotifyClientID.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { missing.append(.init(name: "SPOTIFY_CLIENT_ID")) }
        return missing
    }
}

@main
struct Tune2GetherApp: App {
    private let authService: SpotifyAuthService?
    @State private var missingKeys: [EnvironmentValidator.MissingKey] = EnvironmentValidator.missingRequiredKeys()
    private var hasConfiguredClient: Bool { missingKeys.isEmpty }

    init() { self.authService = Self.configureDependencies(hasConfiguredClient: missingKeys.isEmpty) }

    private static func configureDependencies(hasConfiguredClient: Bool) -> SpotifyAuthService? {
        let friendStore = FriendStore()
        let di = DIContainer.shared
        let matching = MatchingService()
        let networkMonitor = NetworkMonitor { online in
            let appState = AppState.shared
            appState.isOnline = online
            if !online { appState.pushToast("You're offline", style: .error) }
            else { appState.pushToast("Back online", style: .success) }
        }
        networkMonitor.start()
        guard hasConfiguredClient, let redirect = URL(string: EnvironmentConfig.spotifyRedirectURI) else {
            struct EmptyAPI: SpotifyAPIProtocol { func fetchTopArtists(limit: Int) async throws -> [Artist] { [] }; func fetchTopTracks(limit: Int) async throws -> [Track] { [] } }
            di.configure(services: .init(
                tasteProfile: TasteProfileService(api: EmptyAPI()),
                matching: matching,
                friendStore: friendStore,
                auth: nil,
                networkMonitor: networkMonitor
            ))
            return nil
        }
    #if canImport(UIKit)
    let provider = ASWebAuthSessionProvider()
    #else
    final class DummyProvider: AuthSessionProviding { func startAuthSession(url: URL, callbackScheme: String) async throws -> URL { throw URLError(.unsupportedURL) } }
    let provider = DummyProvider()
    #endif
        let keychain = KeychainStore()
        let service = SpotifyAuthService(
            clientID: EnvironmentConfig.spotifyClientID,
            redirectURI: redirect,
            scopes: ["user-top-read"],
            authSessionProvider: provider,
            secureStore: keychain
        )
        let api = SpotifyAPI(authService: service)
        let tasteService = TasteProfileService(api: api)
        tasteService.startObservingTokenChanges()
        di.configure(services: .init(
            tasteProfile: tasteService,
            matching: matching,
            friendStore: friendStore,
            auth: service,
            networkMonitor: networkMonitor
        ))
        return service
    }

    var body: some Scene {
        WindowGroup {
            AppFlowView(
                hasConfiguredClient: hasConfiguredClient,
                startAuth: { try await startSpotifyAuth() }
            )
            .overlay(alignment: .top) { missingBanner }
            .withToasts()
        }
    }

    @ViewBuilder private var missingBanner: some View {
        if !missingKeys.isEmpty {
            VStack(spacing: 4) {
                Text("Missing required secrets:")
                    .font(.caption).bold()
                ForEach(missingKeys) { m in Text(m.name).font(.caption2).monospaced() }
                Text("Add them via Secrets.xcconfig or Scheme Environment.")
                    .font(.caption2)
            }
            .padding(8)
            .frame(maxWidth: .infinity)
            .background(Color.orange.opacity(0.9))
            .foregroundColor(.white)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Missing required configuration keys")
        }
    }

    private func startSpotifyAuth() async throws -> Bool {
        guard let authService else { return false }
        let pair = PKCE.generate()
        try await authService.startAuthorization(codeChallenge: pair.challenge, verifier: pair.verifier)
        return await authService.currentTokens() != nil
    }
}
