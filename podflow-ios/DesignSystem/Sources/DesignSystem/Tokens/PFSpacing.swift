import CoreGraphics

/// The 4pt spacing scale from the design system. Every layout value in the
/// app should trace back to one of these cases — a lint rule (see repo
/// README) fails CI on any raw `CGFloat` padding literal in feature code,
/// so this enum existing is what actually enforces the spacing system,
/// not just documents it.
public enum PFSpacing {
    public static let xxs: CGFloat = 4
    public static let xs: CGFloat = 8
    public static let sm: CGFloat = 12
    public static let md: CGFloat = 16
    public static let lg: CGFloat = 20   // standard screen margin
    public static let xl: CGFloat = 24
    public static let xxl: CGFloat = 32  // major-section gap
    public static let xxxl: CGFloat = 40
    public static let huge: CGFloat = 48
    public static let massive: CGFloat = 64
    public static let colossal: CGFloat = 80

    /// The fixed screen margin used on every primary screen in the app.
    public static let screenMargin = lg

    /// The major-section gap used between distinct content sections
    /// (e.g. Home's hero card to its alternate-picks row).
    public static let sectionGap = xxl
}
