import SwiftUI

// Lightweight protocol + environment key to decouple from AppSupport module.
public protocol ToastState: ObservableObject {
    associatedtype Toast: Identifiable
    var toasts: [Toast] { get }
}

private final class AnyToastState: ToastState {
    struct AnyToast: Identifiable { let id: AnyHashable; let text: String; let style: Int}
    @Published var toasts: [AnyToast] = []
}

public struct ToastOverlay<State: ToastState>: ViewModifier {
    @ObservedObject private var state: State
    public init(state: State) { self.state = state }
    public func body(content: Content) -> some View {
        // ...existing content logic removed until real toast state is injected...
        content
    }
}

public extension View { func withToasts() -> some View { self } }
