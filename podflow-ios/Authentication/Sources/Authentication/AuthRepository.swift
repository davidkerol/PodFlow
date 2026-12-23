/// The seam between UI and the actual sign-in mechanism, per the naming
/// convention: interface first (`AuthRepository`), live implementation
/// suffixed `Live`. `SignInPromptView` depends only on this protocol, never
/// on `AppleSignInCoordinator` directly — which is what makes it possible to
/// unit test the prompt's logic and, later, add a Google-backed conformance
/// without touching the view at all.
public protocol AuthRepository {
    func signInWithApple() async throws -> AppleSignInResult
}

public final class AuthRepositoryLive: AuthRepository {
    private let coordinator: AppleSignInCoordinator

    public init(coordinator: AppleSignInCoordinator = AppleSignInCoordinator()) {
        self.coordinator = coordinator
    }

    public func signInWithApple() async throws -> AppleSignInResult {
        try await coordinator.signIn()
    }
}
