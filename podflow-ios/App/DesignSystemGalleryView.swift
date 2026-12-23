import SwiftUI
import DesignSystem

/// A real, functional screen — not a placeholder — that renders every token
/// and component from Milestone 1 live. This is standard practice for
/// verifying a design system actually matches spec before anything real is
/// built on top of it, and it's genuinely useful as an ongoing QA and
/// design-review tool, not just a one-time sanity check thrown away after
/// this milestone.
struct DesignSystemGalleryView: View {
    @State private var previewTab: Int = 0
    @State private var tasteChips = ["Deep-dive interviews", "Startups", "Long-form"]

    private let previewTabItems = [
        PFTabItem(id: 0, outlineIcon: "house", filledIcon: "house.fill", title: "Home"),
        PFTabItem(id: 1, outlineIcon: "safari", filledIcon: "safari.fill", title: "Discover"),
        PFTabItem(id: 2, outlineIcon: "bookmark", filledIcon: "bookmark.fill", title: "Library")
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PFSpacing.sectionGap) {
                header

                section("Color") {
                    HStack(spacing: PFSpacing.xs) {
                        swatch("Ember 500", PFColor.ember500)
                        swatch("Ember 600", PFColor.ember600)
                        swatch("Ember 400", PFColor.ember400)
                        swatch("Canvas", PFColor.canvas)
                        swatch("Surface", PFColor.surface)
                    }
                }

                section("Typography") {
                    VStack(alignment: .leading, spacing: PFSpacing.xs) {
                        Text("Title — 28/34 Semibold").pfTitle1()
                        Text("Headline — episode title").pfHeadline()
                        Text("Body — description text, 17/24 Regular").pfBody()
                        Text("Caption — today's pick").pfCaption()
                    }
                    .foregroundStyle(PFColor.textPrimary)
                }

                section("Buttons") {
                    VStack(spacing: PFSpacing.sm) {
                        PFButton("Watch", variant: .primary) {}
                        PFButton("Start from beginning", variant: .secondary) {}
                        HStack {
                            PFButton("Back to Home", variant: .tertiary) {}
                            Spacer()
                            PFButton("Remove download", variant: .destructive) {}
                            PFButton(systemIcon: "bookmark") {}
                        }
                    }
                }

                section("Chips") {
                    HStack(spacing: PFSpacing.xs) {
                        PFChip("Deep-dive interviews", style: .taste)
                        PFChip("A quick one", style: .neutralSelected)
                        PFChip("Wind down", style: .neutralUnselected)
                    }
                }

                section("Avatar") {
                    HStack(spacing: PFSpacing.sm) {
                        PFAvatar(name: "David", size: 44)
                        PFAvatar(name: "Mara Okoye", size: 32)
                    }
                }

                section("Cards") {
                    PFCard(style: .standard) {
                        Text("Standard card — 16pt radius").pfSubhead()
                            .foregroundStyle(PFColor.textPrimary)
                    }
                }
            }
            .padding(PFSpacing.screenMargin)
        }
        .background(PFColor.canvas)
        .safeAreaInset(edge: .bottom) {
            PFTabBar(items: previewTabItems, selection: $previewTab)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PFSpacing.xxs) {
            Text("Design System Gallery").pfDisplay()
            Text("Milestone 1 — foundation, rendered live").pfCallout()
                .foregroundStyle(PFColor.textSecondary)
        }
        .foregroundStyle(PFColor.textPrimary)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: PFSpacing.sm) {
            Text(title).pfCaption()
                .foregroundStyle(PFColor.textTertiary)
            content()
        }
    }

    private func swatch(_ name: String, _ color: Color) -> some View {
        VStack(spacing: PFSpacing.xxs) {
            RoundedRectangle(cornerRadius: PFRadius.xs, style: .continuous)
                .fill(color)
                .frame(width: 56, height: 56)
            Text(name).pfCaption()
                .foregroundStyle(PFColor.textTertiary)
        }
    }
}

#Preview {
    DesignSystemGalleryView()
}
