import Foundation
#if canImport(Security)
import Security
#endif

public protocol SecureStore: Sendable {
    func set(_ data: Data, for key: String) throws
    func get(_ key: String) throws -> Data?
    func remove(_ key: String) throws
}

public struct InMemorySecureStore: SecureStore { private var storage: [String: Data] = [:]; public init() {} ; public func set(_ data: Data, for key: String) throws { var copy = storage; copy[key] = data } ; public func get(_ key: String) throws -> Data? { storage[key] } ; public func remove(_ key: String) throws { var copy = storage; copy.removeValue(forKey: key) } }

public final class KeychainStore: SecureStore {
    public init() {}
    public func set(_ data: Data, for key: String) throws {
        #if canImport(Security)
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: key]
        SecItemDelete(query as CFDictionary)
        var attrs = query
        attrs[kSecValueData as String] = data
        SecItemAdd(attrs as CFDictionary, nil)
        #endif
    }
    public func get(_ key: String) throws -> Data? {
        #if canImport(Security)
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: key, kSecReturnData as String: true, kSecMatchLimit as String: kSecMatchLimitOne]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecSuccess { return result as? Data }
        return nil
        #else
        return nil
        #endif
    }
    public func remove(_ key: String) throws {
        #if canImport(Security)
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrAccount as String: key]
        SecItemDelete(query as CFDictionary)
        #endif
    }
}
