import Foundation

public enum EnvironmentConfig {
    public static var spotifyClientID: String { ProcessInfo.processInfo.environment["SPOTIFY_CLIENT_ID"] ?? "" }
    public static var spotifyRedirectURI: String { ProcessInfo.processInfo.environment["SPOTIFY_REDIRECT_URI"] ?? "tune2gether://callback" }
    public static var isDebug: Bool {
        #if DEBUG
        true
        #else
        false
        #endif
    }
}
