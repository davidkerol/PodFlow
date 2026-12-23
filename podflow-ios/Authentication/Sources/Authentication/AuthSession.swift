import Foundation
import Observation

/// PodFlow's account state. `.guest` is the default and fully functional
/// state — per the UX flow this is built on, sign-in is deferred and
/// non-blocking. Nothing in the app should ever gate content behind
/// `.authenticated`; this type exists so the *few* things that do need an
/// account (persisting taste across sessions, Settings' account section)
/// have something concrete to check.
public enum AuthState: Equatable {
    case guest
    case authenticated(userID: String, displayName: String)

    public var isAuthenticated: Bool {
        if case .authenticated = self { return true }
        return false
    }
}

/// Actions the auth system responds to — the same Intent-in shape used by
/// every ViewModel in the app, applied here even though this isn't a screen,
/// because session state is exactly the kind of shared, observable state the
/// UDF pattern was chosen for in the first place.
public enum AuthIntent {
    case signInWithApple(userID: String, displayName: String)
    case signOut
}

/// Holds the current session and persists it across launches via Keychain
/// (never UserDefaults — an auth token is not preference data). Injected
/// once at the app root and read by anything that needs to know whether
/// someone's signed in.
@Observable
public final class AuthSession {
    public private(set) var state: AuthState

    private let keychain: KeychainServing

    public init(keychain: KeychainServing = KeychainService()) {
        self.keychain = keychain
        if let stored = keychain.readSession() {
            self.state = .authenticated(userID: stored.userID, displayName: stored.displayName)
        } else {
            self.state = .guest
        }
    }

    public func handle(_ intent: AuthIntent) {
        switch intent {
        case .signInWithApple(let userID, let displayName):
            state = .authenticated(userID: userID, displayName: displayName)
            keychain.writeSession(StoredSession(userID: userID, displayName: displayName))

        case .signOut:
            state = .guest
            keychain.clearSession()
        }
    }
}
