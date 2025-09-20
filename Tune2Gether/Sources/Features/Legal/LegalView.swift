import SwiftUI
import Core

public struct LegalView: View {
    @State private var showPrivacy = false
    @State private var showTerms = false
    private let privacyText: String
    private let termsText: String
    private let clearDataAction: () -> Void

    public init(privacyText: String, termsText: String, clearDataAction: @escaping () -> Void) {
        self.privacyText = privacyText
        self.termsText = termsText
        self.clearDataAction = clearDataAction
    }

    public var body: some View {
        List {
            Section(header: Text("Documents")) {
                Button("Privacy Policy") { showPrivacy = true }
                Button("Terms of Use") { showTerms = true }
            }
            Section(header: Text("Controls"), footer: Text("Clears locally cached taste data, tokens, friends & feature flag overrides.")) {
                Button(role: .destructive) { clearDataAction() } label: { Text("Clear Local Data") }
            }
            Section(header: Text("Disclaimers")) {
                Text("Proximity & direction are approximate – not for safety-critical or navigation use.")
                    .font(.footnote)
                Text("Event information may change – verify with official sources.")
                    .font(.footnote)
            }
            Section(header: Text("Version")) {
                Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown")
            }
        }
        .navigationTitle("Legal")
        .sheet(isPresented: $showPrivacy) { DocumentSheet(title: "Privacy Policy", text: privacyText) }
        .sheet(isPresented: $showTerms) { DocumentSheet(title: "Terms of Use", text: termsText) }
    }
}

private struct DocumentSheet: View {
    let title: String
    let text: String
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView { Text(text).padding().textSelection(.enabled) }
                .navigationTitle(title)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close", action: { dismiss() }) } }
        }
    }
}

#Preview {
    LegalView(privacyText: "Sample Privacy", termsText: "Sample Terms", clearDataAction: {})
}
