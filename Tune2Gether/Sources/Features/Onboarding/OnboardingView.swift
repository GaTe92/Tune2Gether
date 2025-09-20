import SwiftUI
import Core

public struct OnboardingView: View {
    @State private var isAuthenticating = false
    @State private var errorMessage: String?
    public let startAuth: () async throws -> Bool
    public let hasConfiguredClient: Bool
    public init(hasConfiguredClient: Bool, startAuth: @escaping () async throws -> Bool) {
        self.hasConfiguredClient = hasConfiguredClient
        self.startAuth = startAuth
    }
    public var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 20)
            Text("Tune2Gether").font(.largeTitle).bold()
            Text("Connect your Spotify, discover shared taste, and find the perfect festivals.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            if !hasConfiguredClient {
                VStack(spacing: 8) {
                    Text("Missing Spotify Client ID")
                        .font(.headline)
                    Text("Set SPOTIFY_CLIENT_ID (and optional SPOTIFY_REDIRECT_URI) in your scheme's Environment to enable login.")
                        .font(.footnote)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.orange.opacity(0.15))
                .cornerRadius(12)
            }
            Button {
                guard hasConfiguredClient else { return }
                isAuthenticating = true
                errorMessage = nil
                Task {
                    do {
                        _ = try await startAuth()
                    } catch {
                        errorMessage = (error as? LocalizedError)?.errorDescription ?? String(describing: error)
                    }
                    isAuthenticating = false
                }
            } label: {
                HStack {
                    if isAuthenticating { ProgressView().tint(.white) }
                    Text(isAuthenticating ? "Signing In" : "Continue with Spotify")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(hasConfiguredClient ? Color.accentColor : Color.gray)
                .foregroundColor(.white)
                .cornerRadius(14)
            }
            .disabled(!hasConfiguredClient || isAuthenticating)
            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .transition(.opacity)
            }
            Spacer()
            Text("By continuing you agree to the Privacy Policy.")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}

#Preview {
    OnboardingView(hasConfiguredClient: false, startAuth: { false })
}
