// This legacy file previously contained an @main app entry which conflicts with the root-level Tune2GetherApp.swift.
// We intentionally disable it to avoid duplicate app entry points and naming collisions.
// If you need a separate demo runner in the future, create a distinct tyoe name and target.

#if DEBUG && false
import SwiftUI
import AppSupport
import Core

struct LegacyTune2GetherApp: App {
    var body: some Scene {
        WindowGroup {
            AppFlowView(hasConfiguredClient: false, startAuth: { false })
                .withToasts()
        }
    }
}
#endif
