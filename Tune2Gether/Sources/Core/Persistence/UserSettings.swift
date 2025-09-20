import Foundation
import SwiftUI

public final class UserSettings: ObservableObject, Sendable {
    @AppStorage("proximityEnabled") public var proximityEnabled: Bool = false
    public init() {}
}
