import SwiftUI

/// Elevation, per the design system's explicit split: soft warm-tinted
/// shadows in light mode, a 1px hairline border in dark mode instead —
/// because a shadow barely reads on a dark background, and faking one
/// there would just look muddy. This modifier picks the correct treatment
/// per color scheme automatically, so a screen never has to remember which
/// mode it's supposed to be honoring.
public enum PFElevation {
    case level1  // resting cards
    case level2  // raised controls
    case level3  // modals / sheets
}

private struct PFElevationModifier: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme
    let level: PFElevation
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        switch colorScheme {
        case .dark:
            content.overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: PFRadius.style(for: cornerRadius))
                    .strokeBorder(PFColor.hairline, lineWidth: 1)
            )
        default:
            content.shadow(
                color: shadowColor.opacity(shadowOpacity),
                radius: shadowRadius,
                x: 0,
                y: shadowYOffset
            )
        }
    }

    private var shadowColor: Color { PFColor.textPrimary } // warm ink tint, not pure black

    private var shadowOpacity: Double {
        switch level {
        case .level1: return 0.06
        case .level2: return 0.10
        case .level3: return 0.16
        }
    }

    private var shadowRadius: CGFloat {
        switch level {
        case .level1: return 2
        case .level2: return 12
        case .level3: return 32
        }
    }

    private var shadowYOffset: CGFloat {
        switch level {
        case .level1: return 1
        case .level2: return 4
        case .level3: return 12
        }
    }
}

public extension View {
    /// Applies elevation appropriate to the current color scheme. `cornerRadius`
    /// must match the surface's own radius so the dark-mode hairline traces
    /// the same shape the surface is actually clipped to.
    func pfElevation(_ level: PFElevation, cornerRadius: CGFloat) -> some View {
        modifier(PFElevationModifier(level: level, cornerRadius: cornerRadius))
    }
}
