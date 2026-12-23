import SwiftUI
import DesignSystem
import CoreModels

/// The bounded "Or maybe this" row — capped at 3 by `HomeUiState` itself,
/// not by this view truncating a longer list, so there's no path that
/// accidentally renders a 4th card. Cards here are intentionally static,
/// no preview playback — per the Home spec, only the hero is ever allowed
/// to move or autoplay.
struct AlternatePickRow: View {
    let alternates: [Episode]
    let onSelect: (Episode) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: PFSpacing.sm) {
            Text("Or maybe this")
                .pfCaption()
                .foregroundStyle(PFColor.textTertiary)

            HStack(spacing: PFSpacing.sm) {
                ForEach(alternates) { episode in
                    Button {
                        onSelect(episode)
                    } label: {
                        alternateCard(episode)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.85), value: alternates)
    }

    private func alternateCard(_ episode: Episode) -> some View {
        VStack(alignment: .leading, spacing: PFSpacing.xs) {
            ZStack {
                PFColor.surfaceElevated
                Image(systemName: "play.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(PFColor.textTertiary)
            }
            .frame(height: 64)
            .pfCornerRadius(PFRadius.md)

            Text(episode.title)
                .pfSubhead()
                .foregroundStyle(PFColor.textPrimary)
                .lineLimit(1)
        }
        .padding(PFSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PFColor.surface)
        .pfCornerRadius(PFRadius.md)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(episode.title), \(episode.commitmentLabel)")
    }
}
