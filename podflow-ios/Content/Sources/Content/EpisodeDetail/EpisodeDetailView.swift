import SwiftUI
import DesignSystem
import CoreModels

/// The screen `HomeIntent.selectHero`'s effect has been waiting for since
/// Milestone 2 — the Preview/Detail spec, built for real. `onWatch` is still
/// a deferred hook, same reasoning as Home's `onEpisodeSelected`: the Player
/// doesn't exist yet, so this reports the request and stops there.
public struct EpisodeDetailView: View {
    @State private var viewModel: EpisodeDetailViewModel
    @State private var whyThisExpanded = false

    private let onWatch: (Episode, Bool) -> Void
    private let onShowSelected: (Show) -> Void
    private let onCreatorSelected: (Creator) -> Void

    public init(
        episode: Episode,
        onWatch: @escaping (Episode, Bool) -> Void = { _, _ in },
        onShowSelected: @escaping (Show) -> Void = { _ in },
        onCreatorSelected: @escaping (Creator) -> Void = { _ in }
    ) {
        self._viewModel = State(initialValue: EpisodeDetailViewModel(episode: episode))
        self.onWatch = onWatch
        self.onShowSelected = onShowSelected
        self.onCreatorSelected = onCreatorSelected
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PFSpacing.xl) {
                previewSurface

                VStack(alignment: .leading, spacing: PFSpacing.xxs) {
                    Text(viewModel.episode.title)
                        .pfTitle1()
                        .foregroundStyle(PFColor.textPrimary)

                    Button {
                        viewModel.handle(.selectShow)
                    } label: {
                        Text(viewModel.episode.show.name)
                            .pfCallout()
                            .foregroundStyle(PFColor.textSecondary)
                    }
                    .buttonStyle(.plain)

                    Button {
                        viewModel.handle(.selectCreator)
                    } label: {
                        HStack(spacing: PFSpacing.xxs) {
                            PFAvatar(name: viewModel.episode.show.host.name, size: 20)
                            Text(viewModel.episode.show.host.name)
                                .pfCallout()
                                .foregroundStyle(PFColor.textSecondary)
                        }
                    }
                    .buttonStyle(.plain)
                }

                if let reason = viewModel.episode.whyThisReason {
                    whyThisSection(reason)
                }

                VStack(spacing: PFSpacing.sm) {
                    PFButton("Watch", variant: .primary) {
                        viewModel.handle(.watch)
                    }
                    PFButton("Start from beginning", variant: .secondary) {
                        viewModel.handle(.startFromBeginning)
                    }
                }

                feedbackRow
            }
            .padding(PFSpacing.screenMargin)
        }
        .background(PFColor.canvas)
        .onChange(of: viewModel.pendingEffect) { _, effect in
            switch effect {
            case .watchRequested(let episode, let fromBeginning):
                onWatch(episode, fromBeginning)
            case .showSelected(let show):
                onShowSelected(show)
            case .creatorSelected(let creator):
                onCreatorSelected(creator)
            case nil:
                break
            }
        }
    }

    private var previewSurface: some View {
        ZStack {
            PFColor.ember400.opacity(0.35)
            Image(systemName: "play.fill")
                .font(.system(size: 36))
                .foregroundStyle(PFColor.ember600)
        }
        .frame(height: 220)
        .pfCornerRadius(PFRadius.lg)
    }

    private func whyThisSection(_ reason: String) -> some View {
        Button {
            whyThisExpanded.toggle()
        } label: {
            VStack(alignment: .leading, spacing: PFSpacing.xxs) {
                Text(reason)
                    .pfFootnote()
                    .foregroundStyle(PFColor.ember500)
                if whyThisExpanded {
                    Text("Episodes like this tend to run longer and lean into first-person narrative, which your recent watches have consistently favored.")
                        .pfFootnote()
                        .foregroundStyle(PFColor.textSecondary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var feedbackRow: some View {
        HStack(spacing: PFSpacing.md) {
            PFButton(systemIcon: viewModel.state.isSaved ? "bookmark.fill" : "bookmark") {
                viewModel.handle(.toggleSave)
            }
            PFButton(systemIcon: viewModel.state.thumbsState == .up ? "hand.thumbsup.fill" : "hand.thumbsup") {
                viewModel.handle(.thumbsUp)
            }
            PFButton(systemIcon: viewModel.state.thumbsState == .down ? "hand.thumbsdown.fill" : "hand.thumbsdown") {
                viewModel.handle(.thumbsDown)
            }
            Spacer()
        }
    }
}
