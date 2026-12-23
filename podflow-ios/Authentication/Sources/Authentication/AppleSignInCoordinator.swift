import AuthenticationServices
import UIKit

/// The result of a successful Sign in with Apple flow — just enough to seed
/// `AuthSession`. Apple only returns the display name on the *first*
/// authorization ever granted, so `displayName` is optional and callers
/// should fall back to something reasonable (an initial, "there") on
/// subsequent sign-ins rather than showing "nil."
public struct AppleSignInResult {
    public let userID: String
    public let displayName: String?
}

public enum AppleSignInError: Error {
    case cancelled
    case failed(Error)
}

/// Wraps `ASAuthorizationController`'s delegate-based API in `async/await`.
/// This is the one piece of this milestone doing real platform integration
/// rather than app-level logic, and it's isolated here specifically so
/// `AuthSession` and `AuthRepository` never have to know delegate patterns
/// exist — they just `await` a result.
///
/// Google Sign-In is intentionally not implemented in this milestone: it
/// requires the GoogleSignIn SDK, a third-party dependency the architecture
/// doc's foundation layer explicitly avoids. `AuthRepository` below is
/// written so adding it later means a new conforming type, not a rewrite.
public final class AppleSignInCoordinator: NSObject {
    private var continuation: CheckedContinuation<AppleSignInResult, Error>?

    public override init() {
        super.init()
    }

    @MainActor
    public func signIn() async throws -> AppleSignInResult {
        try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation

            let request = ASAuthorizationAppleIDProvider().createRequest()
            request.requestedScopes = [.fullName]

            let controller = ASAuthorizationController(authorizationRequests: [request])
            controller.delegate = self
            controller.presentationContextProvider = self
            controller.performRequests()
        }
    }
}

extension AppleSignInCoordinator: ASAuthorizationControllerDelegate {
    public func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else {
            continuation?.resume(throwing: AppleSignInError.failed(
                NSError(domain: "PodFlow.Auth", code: -1, userInfo: [NSLocalizedDescriptionKey: "Unexpected credential type"])
            ))
            continuation = nil
            return
        }

        let name = [credential.fullName?.givenName, credential.fullName?.familyName]
            .compactMap { $0 }
            .joined(separator: " ")

        let result = AppleSignInResult(
            userID: credential.user,
            displayName: name.isEmpty ? nil : name
        )
        continuation?.resume(returning: result)
        continuation = nil
    }

    public func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        let nsError = error as NSError
        if nsError.code == ASAuthorizationError.canceled.rawValue {
            continuation?.resume(throwing: AppleSignInError.cancelled)
        } else {
            continuation?.resume(throwing: AppleSignInError.failed(error))
        }
        continuation = nil
    }
}

extension AppleSignInCoordinator: ASAuthorizationControllerPresentationContextProviding {
    public func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        // Resolved to the active window at call time rather than stored,
        // since this coordinator can outlive any one screen.
        UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first ?? ASPresentationAnchor()
    }
}
