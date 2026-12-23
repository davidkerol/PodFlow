import Foundation
import Security

/// What gets persisted for a signed-in session. Deliberately minimal — this
/// is identity, not a token cache; the actual OAuth/identity token PodFlow's
/// backend issues would live alongside this in a real implementation, kept
/// out of this milestone since there's no backend yet to issue one against.
public struct StoredSession: Codable, Equatable {
    public let userID: String
    public let displayName: String

    public init(userID: String, displayName: String) {
        self.userID = userID
        self.displayName = displayName
    }
}

/// Abstracted behind a protocol specifically so `AuthSession` is unit
/// testable without touching the real Keychain — matching the architecture
/// doc's rule that repositories are interfaces first, concrete
/// implementations second.
public protocol KeychainServing {
    func readSession() -> StoredSession?
    func writeSession(_ session: StoredSession)
    func clearSession()
}

/// Real Keychain-backed implementation. Auth identity is exactly the kind of
/// data the architecture explicitly calls out as not belonging in
/// UserDefaults — it survives app deletion by default unless the access
/// group is scoped otherwise, which is the correct behavior for "remember
/// who signed in," not an oversight.
public final class KeychainService: KeychainServing {
    private let service = "com.podflow.auth"
    private let account = "currentSession"

    public init() {}

    public func readSession() -> StoredSession? {
        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return try? JSONDecoder().decode(StoredSession.self, from: data)
    }

    public func writeSession(_ session: StoredSession) {
        guard let data = try? JSONEncoder().encode(session) else { return }

        clearSession() // idempotent: avoid a duplicate-item error on re-sign-in

        var query = baseQuery
        query[kSecValueData as String] = data
        query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock

        SecItemAdd(query as CFDictionary, nil)
    }

    public func clearSession() {
        SecItemDelete(baseQuery as CFDictionary)
    }

    private var baseQuery: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }
}
