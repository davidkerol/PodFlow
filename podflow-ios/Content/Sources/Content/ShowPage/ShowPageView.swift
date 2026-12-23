import SwiftUI
import DesignSystem
import CoreModels

public struct ShowPageView: View {
    @State private var viewModel: ShowPageViewModel
    private let onEpisodeSelected: (Episode) -> Void
    private let onCreatorSelected: (Creator) -> Void

    public init(
        show: Show,
        onEpisodeSelected: @escaping (Episode) -> Void = { _ in },
        onCreatorSelected: @escaping (Creator) -> Void = { _ in }
    ) {
        self._viewModel = State(initialValue: ShowPageViewModel(show: show))
        self.onEpisodeSelected = onEpisodeSelected
        self.onCreatorSelected = onCreatorSelected
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PFSpacing.sectionGap) {
                header

                switch viewModel.state.phase {
                case .loading:
                    ProgressView().tint(PFColor.ember500).frame(maxWidth: .infinity).padding(.vertical, PFSpacing.xxl)

                case .error:
                    errorState

                case .ready:
                    if !viewModel.state.clips.isEmpty {
                        clipsSection
                    }
                    episodesSection
                }
            }
            .padding(PFSpacing.screenMargin)
        }
        .background(PFColor.canvas)
        .task { viewModel.handle(.onAppear) }
        .onChange(of: viewModel.pendingEffect) { _, effect in
            switch effect {
            case .episodeSelected(let episode): onEpisodeSelected(episode)
            case .creatorSelected(let creator): onCreatorSelected(creator)
            case nil: break
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PFSpacing.sm) {
            Text(viewModel.show.name)
                .pfTitle1()
                .foregroundStyle(PFColor.textPrimary)

            Button { viewModel.handle(.selectHost) } label: {
                HStack(spacing: PFSpacing.xs) {
                    PFAvatar(name: viewModel.show.host.name, size: 32)
                    Text(viewModel.show.host.name)
                        .pfCallout()
                        .foregroundStyle(PFColor.textSecondary)
                }
            }
            .buttonStyle(.plain)

            if !viewModel.show.description.isEmpty {
                Text(viewModel.show.description)
                    .pfBody()
                    .foregroundStyle(PFColor.textSecondary)
            }

            PFButton(
                viewModel.state.isFollowing ? "Following" : "Follow",
                variant: viewModel.state.isFollowing ? .secondary : .primary
            ) {
                viewModel.handle(.toggleFollow)
            }
        }
    }

    private var clipsSection: some View {
        VStack(alignment: .leading, spacing: PFSpacing.sm) {
            Text("Clips").pfCaption().foregroundStyle(PFColor.textTertiary)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: PFSpacing.sm) {
                    ForEach(viewModel.state.clips) { clip in
                        clipCard(clip)
                    }
                }
            }
        }
    }

    private func clipCard(_ clip: Clip) -> some View {
        VStack(alignment: .leading, spacing: PFSpacing.xxs) {
            ZStack {
                PFColor.surfaceElevated
                Image(systemName: "play.fill").font(.system(size: 14)).foregroundStyle(PFColor.textTertiary)
            }
            .frame(width: 120, height: 68)
            .pfCornerRadius(PFRadius.md)

            Text(clip.title).pfFootnote().foregroundStyle(PFColor.textPrimary).lineLimit(1)
        }
        .frame(width: 120)
    }

    private var episodesSection: some View {
        VStack(alignment: .leading, spacing: PFSpacing.sm) {
            Text("Episodes").pfCaption().foregroundStyle(PFColor.textTertiary)
            ForEach(viewModel.state.episodes) { episode in
                Button { viewModel.handle(.selectEpisode(episode)) } label: {
                    episodeRow(episode)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func episodeRow(_ episode: Episode) -> some View {
        HStack(spacing: PFSpacing.sm) {
            ZStack {
                PFColor.surfaceElevated
                Image(systemName: "play.fill").font(.system(size: 12)).foregroundStyle(PFColor.textTertiary)
            }
            .frame(width: 56, height: 56)
            .pfCornerRadius(PFRadius.xs)

            VStack(alignment: .leading, spacing: PFSpacing.xxs) {
                Text(episode.title).pfSubhead().foregroundStyle(PFColor.textPrimary)
                Text(episode.commitmentLabel).pfFootnote().foregroundStyle(PFColor.textTertiary)
            }
            Spacer()
        }
        .padding(.vertical, PFSpacing.xs)
    }

    private var errorState: some View {
        VStack(spacing: PFSpacing.sm) {
            Text("Couldn't load this show").pfCallout().foregroundStyle(PFColor.textSecondary)
            PFButton("Try again", variant: .secondary) { viewModel.handle(.retry) }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PFSpacing.xl)
    }
}
