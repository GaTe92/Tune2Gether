import Foundation
import Combine

public struct ToastMessage: Identifiable, Equatable, Sendable {
    public enum Style { case info, success, error }
    public let id = UUID()
    public let text: String
    public let style: Style
    public let createdAt = Date()
}

@MainActor
public final class AppState: ObservableObject {
    public static let shared = AppState()
    @Published public private(set) var toasts: [ToastMessage] = []
    @Published public var isOnline: Bool = true
    private init() {}
    public func pushToast(_ text: String, style: ToastMessage.Style = .info) {
        let msg = ToastMessage(text: text, style: style)
        toasts.append(msg)
        trim()
        Task { try? await Task.sleep(nanoseconds: 4_000_000_000); await removeToast(id: msg.id) }
    }
    private func trim() { if toasts.count > 3 { toasts.removeFirst(toasts.count - 3) } }
    private func removeToast(id: UUID) { toasts.removeAll { $0.id == id } }
}