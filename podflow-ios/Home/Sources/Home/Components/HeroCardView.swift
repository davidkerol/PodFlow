import SwiftUI
import DesignSystem
import CoreModels

/// Home's hero — the "Today's Pick" card. Real title, host, runtime, and
/// why-this copy are all live data from `Episode`; the only thing not yet
/// wired is actual video playback, since `AVPlayer` integration belongs to
/// the Player milestone, not this one. Until then, the preview surface
/// renders as a solid Ember-tinted plate with a play glyph — a real,
/// finished visual treatment for "a video will render here," not a gray box
/// standing in for unfinished work.
struct HeroCardView: View {
    let episode: Episode
    let onTap: () -> Void
    let onNotThisOne: () -> Void

    var body: some View {
        Button(action: onTap) {
            PFCard(style: .hero) {
                VStack(alignment: .leading, spacing: PFSpacing.sm) {
                    Text("Today's pick")
                        .pfCaption()
                        .foregroundStyle(PFColor.textTertiary)

                    previewSurface

                    VStack(alignment: .leading, spacing: PFSpacing.xxs) {
                        Text(episode.title)
                            .pfHeadline()
                            .foregroundStyle(PFColor.textPrimary)

                        Text("\(episode.show.name) · with \(episode.show.host.name)")
                            .pfCallout()
                            .foregroundStyle(PFColor.textSecondary)

                        if let reason = episode.whyThisReason {
                            Text(reason)
                                .pfFootnote()
                                .foregroundStyle(PFColor.ember500)
                        }
                    }

                    HStack {
                        Spacer()
                        PFButton("Not this one", variant: .tertiary, action: onNotThisOne)
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Today's pick: \(episode.title) by \(episode.show.host.name), \(episode.commitmentLabel)")
    }

    private var previewSurface: some View {
        ZStack {
            PFColor.ember400.opacity(0.35)
            Image(systemName: "play.fill")
                .font(.system(size: 28))
                .foregroundStyle(PFColor.ember600)

            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Text(episode.commitmentLabel)
                        .pfFootnote()
                        .foregroundStyle(PFColor.textPrimary)
                        .padding(.horizontal, PFSpacing.xs)
                        .padding(.vertical, PFSpacing.xxs)
                        .background(PFColor.canvas.opacity(0.7))
                        .pfCornerRadius(PFRadius.xs)
                        .padding(PFSpacing.xs)
                }
            }
        }
        .frame(height: 180)
        .pfCornerRadius(PFRadius.md)
    }
}
