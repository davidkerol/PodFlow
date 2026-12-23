import SwiftUI

/// Chip style. This encodes a fix from the design review: Ember was being
/// used for both "this is your taste" and "this is a generic selected UI
/// state" (mood filters, etc.), which overloads one color with two meanings.
/// `.taste` is reserved for anything tied to personalization or the
/// recommendation system. `.neutralSelected` / `.neutralUnselected` cover
/// generic selection — a mood chip, a filter — that has nothing to do with
/// what the taste graph knows about you.
public enum PFChipStyle {
    case taste
    case neutralSelected
    case neutralUnselected
}

public struct PFChip: View {
    private let text: String
    private let style: PFChipStyle
    private let onRemove: (() -> Void)?

    public init(_ text: String, style: PFChipStyle = .neutralUnselected, onRemove: (() -> Void)? = nil) {
        self.text = text
        self.style = style
        self.onRemove = onRemove
    }

    public var body: some View {
        HStack(spacing: PFSpacing.xxs) {
            Text(text)
                .pfSubhead()
                .foregroundStyle(foreground)

            if let onRemove {
                Button(action: onRemove) {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(foreground)
                }
                .accessibilityLabel("Remove \(text)")
            }
        }
        .padding(.vertical, PFSpacing.xs)
        .padding(.horizontal, PFSpacing.sm)
        .background(background)
        .pfCornerRadius(PFRadius.xs)
        // Removal transition matches the system-wide "remove an item"
        // treatment used for taste chips, chapter markers, and recent
        // searches alike: shrink + fade, 150ms, never a bare disappearance.
        .transition(.scale(scale: 0.8).combined(with: .opacity))
        .animation(.easeOut(duration: 0.15), value: text)
    }

    private var background: Color {
        switch style {
        case .taste: return PFColor.ember400.opacity(0.3)
        case .neutralSelected: return PFColor.ember500.opacity(0.16)
        case .neutralUnselected: return PFColor.surfaceElevated
        }
    }

    private var foreground: Color {
        switch style {
        case .taste: return PFColor.ember600
        case .neutralSelected: return PFColor.ember500
        case .neutralUnselected: return PFColor.textSecondary
        }
    }
}
