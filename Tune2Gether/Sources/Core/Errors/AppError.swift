import Foundation

public enum AppError: Error, Sendable, Equatable {
    case networkUnavailable
    case unauthorized
    case tokenExpired
    case rateLimited(retryAfter: TimeInterval?)
    case decoding
    case service(String)
    case unknown
}

public struct ErrorMapper {
    public static func map(_ error: Error) -> AppError {
        if let e = error as? AppError { return e }
        let ns = error as NSError
        if ns.domain == NSURLErrorDomain {
            if ns.code == NSURLErrorNotConnectedToInternet { return .networkUnavailable }
            return .service("network")
        }
        return .unknown
    }
    public static func userMessage(for error: AppError) -> String {
        switch error {
        case .networkUnavailable: return "No connection. We'll retry shortly.";
        case .unauthorized: return "Session expired – please sign in again.";
        case .tokenExpired: return "Refreshing your session…";
        case .rateLimited: return "Too many requests – slowing down.";
        case .decoding: return "Data issue – please try again.";
        case .service(let s): return "Service error: \(s)";
        case .unknown: return "Something went wrong.";
        }
    }
}