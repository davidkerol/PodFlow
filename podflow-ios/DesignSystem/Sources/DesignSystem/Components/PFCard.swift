import SwiftUI

/// The two card sizes from the design system's component recap: a standard
/// card for alternate picks and search results, and a hero card for the one
/// primary surface per screen (Home's daily pick, Upload's active file).
/// Both are the same underlying view with different tokens, not two
/// unrelated implementations — so a future change to "what a card is"
/// only has to happen once.
public enum PFCardStyle {
    case standard  // 16pt radius, 16pt padding, level 1 elevation
    case hero      // 24pt radius, 20pt padding, level 2 elevation
}

public struct PFCard<Content: View>: View {
    private let style: PFCardStyle
    private let content: Content

    public init(style: PFCardStyle = .standard, @ViewBuilder content: () -> Content) {
        self.style = style
        self.content = content()
    }

    public var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(PFColor.surface)
            .pfCornerRadius(radius)
            .pfElevation(elevation, cornerRadius: radius)
    }

    private var radius: CGFloat {
        switch style {
        case .standard: return PFRadius.md
        case .hero: return PFRadius.lg
        }
    }

    private var padding: CGFloat {
        switch style {
        case .standard: return PFSpacing.md
        case .hero: return PFSpacing.xl
        }
    }

    private var elevation: PFElevation {
        switch style {
        case .standard: return .level1
        case .hero: return .level2
        }
    }
}
