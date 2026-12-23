import SwiftUI
import DesignSystem
import Authentication

/// The persistence-framed sign-in prompt from the UX flows — never a
/// blocking gate, always contextual (presented as a sheet from wherever it's
/// triggered: post-first-watch, Profile, or tapping Save while a guest).
/// This view is the one place across the whole app that copy appears, so
/// it's written once here rather than re-typed at every call site.
public struct SignInPromptView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isSigningIn = false
    @State private var errorMessage: String?

    private let repository: AuthRepository
    private let session: AuthSession

    public init(repository: AuthRepository = AuthRepositoryLive(), session: AuthSession) {
        self.repository = repository
        self.session = session
    }

    public var body: some View {
        VStack(spacing: PFSpacing.xl) {
            Capsule()
                .fill(PFColor.hairline)
                .frame(width: 36, height: 4)
                .padding(.top, PFSpacing.sm)

            VStack(spacing: PFSpacing.xs) {
                Text("Save your taste so it's here next time")
                    .pfTitle2()
                    .multilineTextAlignment(.center)
                Text("Without an account, your picks reset each session.")
                    .pfCallout()
                    .foregroundStyle(PFColor.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(PFColor.textPrimary)
            .padding(.horizontal, PFSpacing.xl)

            if let errorMessage {
                Text(errorMessage)
                    .pfFootnote()
                    .foregroundStyle(PFColor.destructive)
            }

            VStack(spacing: PFSpacing.sm) {
                PFButton(isSigningIn ? "Signing in…" : "Continue with Apple", variant: .primary, isEnabled: !isSigningIn) {
                    signIn()
                }
                PFButton("Not now", variant: .tertiary) {
                    dismiss()
                }
            }
            .padding(.horizontal, PFSpacing.lg)
            .padding(.bottom, PFSpacing.xl)
        }
        .frame(maxWidth: .infinity)
        .background(PFColor.surfaceElevated)
        .pfCornerRadius(PFRadius.xl)
    }

    private func signIn() {
        isSigningIn = true
        errorMessage = nil

        Task {
            do {
                let result = try await repository.signInWithApple()
                session.handle(.signInWithApple(
                    userID: result.userID,
                    displayName: result.displayName ?? "there"
                ))
                isSigningIn = false
                dismiss()
            } catch AppleSignInError.cancelled {
                // A cancelled sign-in isn't an error worth surfacing —
                // the person just changed their mind, which is a fully
                // valid outcome for a deferred, non-blocking flow.
                isSigningIn = false
            } catch {
                isSigningIn = false
                errorMessage = "Couldn't sign in right now. Try again in a moment."
            }
        }
    }
}
