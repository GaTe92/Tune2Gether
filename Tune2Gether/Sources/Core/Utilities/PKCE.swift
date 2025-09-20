import Foundation
import CryptoKit

public enum PKCE {
    public struct Pair { public let verifier: String; public let challenge: String }
    public static func generate() -> Pair {
        let verifier = randomURLSafe(length: 64)
        let challenge = challenge(for: verifier)
        return Pair(verifier: verifier, challenge: challenge)
    }
    static func challenge(for verifier: String) -> String {
        let data = Data(verifier.utf8)
        let hashed = SHA256.hash(data: data)
        return Data(hashed).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
    static func randomURLSafe(length: Int) -> String {
        let chars = Array("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-._~")
        var result = ""; result.reserveCapacity(length)
        for _ in 0..<length { result.append(chars.randomElement()!) }
        return result
    }
}
