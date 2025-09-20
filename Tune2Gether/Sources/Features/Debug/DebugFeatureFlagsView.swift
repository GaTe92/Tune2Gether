import SwiftUI
import Core

#if DEBUG
public struct DebugFeatureFlagsView: View {
    @StateObject private var store = FeatureFlagStore.shared
    public init() {}
    public var body: some View {
        Form {
            ForEach(FeatureFlag.allCases, id: \.self) { flag in
                Toggle(label(for: flag), isOn: binding(for: flag))
            }
            Section(footer: Text("Changes persist across launches.")) { EmptyView() }
            Section("Legal") {
                NavigationLink("Legal & Policies") {
                    // Load bundled markdown drafts (simple approach for now)
                    let privacy = (try? String(contentsOf: Bundle.main.url(forResource: "PrivacyPolicy", withExtension: "md")!)) ?? "Privacy policy not found"
                    let terms = (try? String(contentsOf: Bundle.main.url(forResource: "TermsOfUse", withExtension: "md")!)) ?? "Terms not found"
                    LegalView(privacyText: privacy, termsText: terms) {
                        // Clear data action stub – wiring through DI from parent would be ideal.
                        // Intentionally left empty here; parent should supply in integrated app flow.
                    }
                }
            }
        }
        .navigationTitle("Feature Flags")
    }
    private func label(for flag: FeatureFlag) -> String {
        switch flag {
        case .proximity: return "Proximity"
        case .instagramMedia: return "Instagram Media"
        case .groupMatching: return "Group Matching"
        case .proximityDirection: return "Proximity Direction"
        case .advancedHeading: return "Advanced Heading (CoreMotion)"
        }
    }
    private func binding(for flag: FeatureFlag) -> Binding<Bool> {
        Binding(
            get: { store.isEnabled(flag) },
            set: { store.set(flag, enabled: $0) }
        )
    }
}
#endif