import Foundation
import os.log

public enum LogCategory: String {
    case auth
    case network
    case match
    case matching
    case events
    case spotifyAPI = "spotify_api"
    case proximity
    case general
}

public struct Log {
    private static func logger(_ category: LogCategory) -> os.Logger {
        os.Logger(subsystem: Bundle.main.bundleIdentifier ?? "Tune2Gether", category: category.rawValue)
    }
    public static func info(_ msg: String, category: LogCategory = .general) {
        logger(category).info("\(msg)")
    }
    public static func debug(_ msg: String, category: LogCategory = .general) {
        logger(category).debug("\(msg)")
    }
    public static func error(_ msg: String, category: LogCategory = .general) {
        logger(category).error("\(msg)")
    }
    public static func fault(_ msg: String, category: LogCategory = .general) {
        logger(category).fault("\(msg)")
    }
}

