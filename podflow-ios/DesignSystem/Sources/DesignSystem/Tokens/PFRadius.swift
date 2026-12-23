import SwiftUI

/// The radius scale from the design system. Every radius of 16pt or larger
/// uses continuous (superellipse / "squircle") corner curvature rather than
/// a simple circular corner — the same curvature iOS uses for app icons.
/// SwiftUI exposes this natively via `RoundedRectangle(style: .continuous)`,
/// so getting this right costs nothing extra; the `pfCornerRadius` modifier
/// below just makes sure nobody accidentally reaches for `.circular` on a
/// large surface and quietly loses the detail.
public enum PFRadius {
    public static let xs: CGFloat = 8     // chips, tags, small inline controls
    public static let sm: CGFloat = 12    // buttons, inputs, standard controls
    public static let md: CGFloat = 16    // standard cards — continuous
    public static let lg: CGFloat = 24    // hero cards, large media surfaces — continuous
    public static let xl: CGFloat = 28    // sheet / modal top corners — continuous
    public static let full: CGFloat = 999 // avatars, play button, pill controls

    /// Corner style is derived from the radius itself, per the design
    /// system rule ("16pt and above uses continuous curvature"), so callers
    /// never have to remember which style goes with which size.
    static func style(for radius: CGFloat) -> RoundedCornerStyle {
        radius >= md ? .continuous : .circular
    }
}

public extension View {
    /// Clips (and strokes-safely shapes) this view to a PodFlow radius token,
    /// automatically choosing continuous vs. circular curvature.
    func pfCornerRadius(_ radius: CGFloat) -> some View {
        clipShape(RoundedRectangle(cornerRadius: radius, style: PFRadius.style(for: radius)))
    }
}
