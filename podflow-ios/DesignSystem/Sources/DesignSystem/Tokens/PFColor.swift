import SwiftUI

/// PodFlow color tokens, transcribed exactly from the Ember design system spec.
///
/// Colors are defined as dynamic (light/dark aware) rather than via an asset
/// catalog, so this package stays a pure-code SPM module with no bundled
/// resources to wire up. Every hex value here is intentional and matches the
/// design system document one to one — do not "round" a value to something
/// that looks close. A 12pt radius or a slightly-off hex is a broken promise,
/// not a rounding error, per the design review.
public enum PFColor {

    // MARK: - Ember accent

    /// Primary accent: icons, active states, primary buttons, large accent text.
    public static let ember500 = dynamic(light: "#D9662E", dark: "#D9662E")

    /// Pressed/active state of Ember 500 surfaces.
    public static let ember600 = dynamic(light: "#B84F20", dark: "#B84F20")

    /// Light tint: badges, low-emphasis backgrounds, accent text under 17pt
    /// where Ember 500 alone wouldn't hit 4.5:1 contrast on dark backgrounds.
    public static let ember400 = dynamic(light: "#F0A876", dark: "#F0A876")

    // MARK: - Canvas & surfaces

    public static let canvas = dynamic(light: "#FAF7F2", dark: "#121110")
    public static let surface = dynamic(light: "#FFFFFF", dark: "#1C1A18")
    public static let surfaceElevated = dynamic(light: "#FFFFFF", dark: "#242220")
    public static let hairline = dynamic(light: "#E8E3DA", dark: "#33302C")

    // MARK: - Text

    public static let textPrimary = dynamic(light: "#1C1A18", dark: "#F5F1EB")
    public static let textSecondary = dynamic(light: "#6B655C", dark: "#A8A29A")
    public static let textTertiary = dynamic(light: "#A8A29A", dark: "#6B655C")

    // MARK: - Semantic

    public static let success = dynamic(light: "#6B8F71", dark: "#6B8F71")
    public static let destructive = dynamic(light: "#B85450", dark: "#B85450")

    // MARK: - Helpers

    /// Builds a `Color` that resolves differently under light and dark trait
    /// collections, backed by `UIColor`'s dynamic provider rather than an
    /// asset catalog entry.
    private static func dynamic(light lightHex: String, dark darkHex: String) -> Color {
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(hex: darkHex) : UIColor(hex: lightHex)
        })
    }
}

extension UIColor {
    /// Minimal hex initializer scoped to this file's needs (`#RRGGBB` only —
    /// the design system never specifies alpha in its tokens).
    convenience init(hex: String) {
        var sanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        sanitized.removeAll { $0 == "#" }

        var rgb: UInt64 = 0
        Scanner(string: sanitized).scanHexInt64(&rgb)

        let r = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let g = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let b = CGFloat(rgb & 0x0000FF) / 255.0

        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}
