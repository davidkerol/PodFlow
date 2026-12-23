import XCTest
@testable import Authentication

/// An in-memory fake, not a mocking-framework mock — the codebase avoids
/// mocking libraries per the architecture's "no unnecessary dependencies"
/// stance; a fake this small doesn't need one.
final class FakeKeychain: KeychainServing {
    private var stored: StoredSession?

    func readSession() -> StoredSession? { stored }
    func writeSession(_ session: StoredSession) { stored = session }
    func clearSession() { stored = nil }
}

final class AuthSessionTests: XCTestCase {

    func test_defaultsToGuest_whenNoStoredSession() {
        let session = AuthSession(keychain: FakeKeychain())
        XCTAssertEqual(session.state, .guest)
        XCTAssertFalse(session.state.isAuthenticated)
    }

    func test_restoresAuthenticatedState_fromKeychainOnInit() {
        let keychain = FakeKeychain()
        keychain.writeSession(StoredSession(userID: "u_1", displayName: "David"))

        let session = AuthSession(keychain: keychain)

        XCTAssertEqual(session.state, .authenticated(userID: "u_1", displayName: "David"))
    }

    func test_signIn_updatesStateAndPersists() {
        let keychain = FakeKeychain()
        let session = AuthSession(keychain: keychain)

        session.handle(.signInWithApple(userID: "u_2", displayName: "Mara"))

        XCTAssertEqual(session.state, .authenticated(userID: "u_2", displayName: "Mara"))
        XCTAssertEqual(keychain.readSession(), StoredSession(userID: "u_2", displayName: "Mara"))
    }

    func test_signOut_returnsToGuestAndClearsPersistence() {
        let keychain = FakeKeychain()
        keychain.writeSession(StoredSession(userID: "u_3", displayName: "Dev"))
        let session = AuthSession(keychain: keychain)

        session.handle(.signOut)

        XCTAssertEqual(session.state, .guest)
        XCTAssertNil(keychain.readSession())
    }
}
