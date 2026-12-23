import SwiftUI

/// A single tab bar item. Lives in DesignSystem (not the App layer) so the
/// component itself has no knowledge of PodFlow's actual three destinations —
/// that mapping belongs to `RootRouter`, keeping this package reusable and
/// keeping navigation concerns out of the design system.
public struct PFTabItem: Identifiable {
    public let id: Int
    public let outlineIcon: String
    public let filledIcon: String
    public let title: String

    public init(id: Int, outlineIcon: String, filledIcon: String, title: String) {
        self.id = id
        self.outlineIcon = outlineIcon
        self.filledIcon = filledIcon
        self.title = title
    }
}

/// The system-wide tab bar: 56pt content height, outline icons with a solid
/// Ember fill only on the active tab — mirroring the SF Symbols outline/fill
/// convention without borrowing SF Symbols' actual glyphs. This is
/// deliberately the lowest-visual-weight component in the app, per every
/// screen spec that references it, so it carries no elevation or shadow of
/// its own beyond the hairline top border.
public struct PFTabBar: View {
    let items: [PFTabItem]
    @Binding var selection: Int

    public init(items: [PFTabItem], selection: Binding<Int>) {
        self.items = items
        self._selection = selection
    }

    public var body: some View {
        HStack {
            ForEach(items) { item in
                Button {
                    selection = item.id
                } label: {
                    VStack(spacing: 2) {
                        Image(systemName: selection == item.id ? item.filledIcon : item.outlineIcon)
                            .font(.system(size: 20))
                        Text(item.title)
                            .pfCaption()
                    }
                    .foregroundStyle(selection == item.id ? PFColor.ember500 : PFColor.textTertiary)
                    // 150ms fill transition on the active icon only — no
                    // bounce, no scale, per the animation spec for this
                    // component.
                    .animation(.easeInOut(duration: 0.15), value: selection)
                }
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(selection == item.id ? [.isSelected] : [])
            }
        }
        .frame(height: 56)
        .padding(.horizontal, PFSpacing.md)
        .background(PFColor.surface)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(PFColor.hairline)
                .frame(height: 0.5)
        }
    }
}
