import SwiftUI

/// PodFlow type scale. Weights are restricted to Regular / Medium / Semibold
/// everywhere in this file, on purpose — no Light or Thin weight exists in
/// this enum at all, so a future screen literally cannot reach for the one
/// thing the design system explicitly banned (ultra-light display type is
/// the single most identifiable "AI-startup" tell it was designed against).
public enum PFTypography {

    /// The brand typeface. Falls back to the system font if "Neue Montreal"
    /// hasn't been licensed and bundled into the app target yet, so this
    /// package never hard-crashes a build that's missing the font files —
    /// it just quietly looks like system type until they're added.
    private static func brandFont(size: CGFloat, weight: Weight) -> Font {
        let postscriptName = "NeueMontreal-\(weight.postscriptSuffix)"
        if UIFont(name: postscriptName, size: size) != nil {
            return .custom(postscriptName, size: size)
        }
        return .system(size: size, weight: weight.systemWeight, design: .default)
    }

    public enum Weight {
        case regular, medium, semibold

        var postscriptSuffix: String {
            switch self {
            case .regular: return "Regular"
            case .medium: return "Medium"
            case .semibold: return "SemiBold"
            }
        }

        var systemWeight: Font.Weight {
            switch self {
            case .regular: return .regular
            case .medium: return .medium
            case .semibold: return .semibold
            }
        }
    }

    // MARK: - Scale
    // Each case matches the spec's name, size/line-height, weight, and tracking.
    // Line height and tracking are applied via the `pfTextStyle` view modifier
    // below, since Font alone can't carry either.

    public static let display = brandFont(size: 34, weight: .semibold)      // 34/41, -0.02em
    public static let title1 = brandFont(size: 28, weight: .semibold)       // 28/34, -0.02em
    public static let title2 = brandFont(size: 22, weight: .semibold)       // 22/28, -0.01em
    public static let headline = brandFont(size: 17, weight: .semibold)     // 17/22
    public static let body = brandFont(size: 17, weight: .regular)          // 17/24
    public static let callout = brandFont(size: 15, weight: .regular)       // 15/20
    public static let subhead = brandFont(size: 15, weight: .medium)        // 15/20
    public static let footnote = brandFont(size: 13, weight: .regular)      // 13/18
    public static let caption = brandFont(size: 11, weight: .medium)        // 11/13, +0.06em, uppercase

    // MARK: - Tracking (letter-spacing), per style, per spec

    public static let displayTracking: CGFloat = -0.02 * 34
    public static let title1Tracking: CGFloat = -0.02 * 28
    public static let title2Tracking: CGFloat = -0.01 * 22
    public static let captionTracking: CGFloat = 0.06 * 11
}

/// Applies a full PodFlow text style — font, tracking, and line spacing — in
/// one modifier, so a view never has to hand-assemble these three separately
/// (and risk using the right font at the wrong tracking).
public struct PFTextStyle: ViewModifier {
    let font: Font
    let tracking: CGFloat
    let lineSpacing: CGFloat
    let uppercase: Bool

    public func body(content: Content) -> some View {
        content
            .font(font)
            .tracking(tracking)
            .lineSpacing(lineSpacing)
    }
}

public extension View {
    func pfDisplay() -> some View {
        modifier(PFTextStyle(font: PFTypography.display, tracking: PFTypography.displayTracking, lineSpacing: 7, uppercase: false))
    }

    func pfTitle1() -> some View {
        modifier(PFTextStyle(font: PFTypography.title1, tracking: PFTypography.title1Tracking, lineSpacing: 6, uppercase: false))
    }

    func pfTitle2() -> some View {
        modifier(PFTextStyle(font: PFTypography.title2, tracking: PFTypography.title2Tracking, lineSpacing: 6, uppercase: false))
    }

    func pfHeadline() -> some View {
        modifier(PFTextStyle(font: PFTypography.headline, tracking: 0, lineSpacing: 5, uppercase: false))
    }

    func pfBody() -> some View {
        modifier(PFTextStyle(font: PFTypography.body, tracking: 0, lineSpacing: 7, uppercase: false))
    }

    func pfCallout() -> some View {
        modifier(PFTextStyle(font: PFTypography.callout, tracking: 0, lineSpacing: 5, uppercase: false))
    }

    func pfSubhead() -> some View {
        modifier(PFTextStyle(font: PFTypography.subhead, tracking: 0, lineSpacing: 5, uppercase: false))
    }

    func pfFootnote() -> some View {
        modifier(PFTextStyle(font: PFTypography.footnote, tracking: 0, lineSpacing: 5, uppercase: false))
    }

    /// Caption is always small-caps-style uppercase per spec, so this
    /// modifier applies `.textCase(.uppercase)` itself rather than relying
    /// on every call site to remember to add it.
    func pfCaption() -> some View {
        modifier(PFTextStyle(font: PFTypography.caption, tracking: PFTypography.captionTracking, lineSpacing: 2, uppercase: true))
            .textCase(.uppercase)
    }
}
