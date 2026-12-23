import SwiftUI

/// The five button variants defined in the design system's button hierarchy.
/// A screen is never allowed to define its own button appearance — every
/// button in the app is one of these five, which is what actually keeps the
/// "one primary action per screen" rule enforceable in review.
public enum PFButtonVariant {
    case primary
    case secondary
    case tertiary
    case destructive
    case icon
}

/// A single button component covering all five variants via one parameter,
/// rather than five separate view types that could drift from each other
/// over time.
public struct PFButton: View {
    private let title: String?
    private let systemIcon: String?
    private let variant: PFButtonVariant
    private let isEnabled: Bool
    private let action: () -> Void

    /// Text button (primary / secondary / tertiary / destructive).
    public init(
        _ title: String,
        variant: PFButtonVariant,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.systemIcon = nil
        self.variant = variant
        self.isEnabled = isEnabled
        self.action = action
    }

    /// Icon-only button. Always resolves to a 44x44pt tap target regardless
    /// of the glyph's visual size, per the system-wide icon-button rule.
    public init(
        systemIcon: String,
        isEnabled: Bool = true,
        action: @escaping () -> Void
    ) {
        self.title = nil
        self.systemIcon = systemIcon
        self.variant = .icon
        self.isEnabled = isEnabled
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            content
        }
        .buttonStyle(PFButtonPressStyle())
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1.0 : 0.4) // disabled = 40% opacity, never color-shift alone
    }

    @ViewBuilder
    private var content: some View {
        switch variant {
        case .primary:
            label(title ?? "")
                .pfSubhead()
                .foregroundStyle(PFColor.canvas)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(PFColor.ember500)
                .pfCornerRadius(PFRadius.sm)

        case .secondary:
            label(title ?? "")
                .pfSubhead()
                .foregroundStyle(PFColor.ember500)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(PFColor.ember500.opacity(0.12))
                .pfCornerRadius(PFRadius.sm)

        case .tertiary:
            label(title ?? "")
                .pfSubhead()
                .foregroundStyle(PFColor.textPrimary)
                .padding(.vertical, PFSpacing.xs)
                .padding(.horizontal, PFSpacing.xxs)

        case .destructive:
            label(title ?? "")
                .pfSubhead()
                .foregroundStyle(PFColor.destructive)
                .padding(.vertical, PFSpacing.xs)
                .padding(.horizontal, PFSpacing.xxs)

        case .icon:
            Image(systemName: systemIcon ?? "questionmark")
                .font(.system(size: 20))
                .foregroundStyle(PFColor.textPrimary)
                .frame(width: 44, height: 44) // fixed tap target, independent of glyph size
        }
    }

    private func label(_ text: String) -> some View {
        Text(text)
    }
}

/// Press feedback shared by every button variant: scale to 0.96 with an 8%
/// opacity dip, 100ms — never a bare color change. This is the one place
/// that behavior is implemented, so it can never drift between variants.
private struct PFButtonPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}
