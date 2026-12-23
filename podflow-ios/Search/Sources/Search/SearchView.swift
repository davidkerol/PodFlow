import SwiftUI
import DesignSystem
import CoreModels

public struct SearchView: View {
    @State private var viewModel: SearchViewModel
    @FocusState private var fieldFocused: Bool
    @Environment(\.dismiss) private var dismiss

    private let onShowSelected: (Show) -> Void
    private let onCreatorSelected: (Creator) -> Void
    private let onEpisodeSelected: (Episode) -> Void

    public init(
        viewModel: SearchViewModel = SearchViewModel(),
        onShowSelected: @escaping (Show) -> Void = { _ in },
        onCreatorSelected: @escaping (Creator) -> Void = { _ in },
        onEpisodeSelected: @escaping (Episode) -> Void = { _ in }
    ) {
        self._viewModel = State(initialValue: viewModel)
        self.onShowSelected = onShowSelected
        self.onCreatorSelected = onCreatorSelected
        self.onEpisodeSelected = onEpisodeSelected
    }

    public var body: some View {
        VStack(spacing: 0) {
            searchBar

            ScrollView {
                VStack(alignment: .leading, spacing: PFSpacing.lg) {
                    content
                }
                .padding(PFSpacing.screenMargin)
            }
        }
        .background(PFColor.canvas)
        .task {
            viewModel.handle(.onAppear)
            fieldFocused = true
        }
        .onChange(of: viewModel.pendingEffect) { _, effect in
            switch effect {
            case .showSelected(let show): onShowSelected(show)
            case .creatorSelected(let creator): onCreatorSelected(creator)
            case .episodeSelected(let episode): onEpisodeSelected(episode)
            case nil: break
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: PFSpacing.sm) {
            HStack(spacing: PFSpacing.xs) {
                Image(systemName: "magnifyingglass").foregroundStyle(PFColor.textTertiary)
                TextField(
                    "Search shows, hosts, episodes",
                    text: Binding(
                        get: { viewModel.state.query },
                        set: { viewModel.handle(.queryChanged($0)) }
                    )
                )
                .pfBody()
                .focused($fieldFocused)
            }
            .padding(PFSpacing.sm)
            .background(PFColor.surfaceElevated)
            .pfCornerRadius(PFRadius.sm)

            PFButton("Cancel", variant: .tertiary) {
                viewModel.handle(.clear)
                dismiss()
            }
        }
        .padding(PFSpacing.screenMargin)
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state.phase {
        case .idle:
            if !viewModel.state.recentSearches.isEmpty {
                recentSection
            }
            if viewModel.state.shouldShowTrending {
                trendingSection
            }

        case .searching:
            ProgressView().tint(PFColor.ember500).frame(maxWidth: .infinity).padding(.vertical, PFSpacing.xl)

        case .results:
            resultsSection

        case .noResults:
            noResultsSection
        }
    }

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: PFSpacing.sm) {
            Text("Recent").pfCaption().foregroundStyle(PFColor.textTertiary)
            ForEach(viewModel.state.recentSearches, id: \.self) { query in
                HStack {
                    Button { viewModel.handle(.selectRecent(query)) } label: {
                        Text(query).pfBody().foregroundStyle(PFColor.textPrimary)
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    PFButton(systemIcon: "xmark") { viewModel.handle(.removeRecent(query)) }
                }
            }
        }
    }

    private var trendingSection: some View {
        VStack(alignment: .leading, spacing: PFSpacing.sm) {
            Text("Try searching for").pfCaption().foregroundStyle(PFColor.textTertiary)
            ForEach(viewModel.state.trendingSearches, id: \.self) { query in
                Button { viewModel.handle(.selectRecent(query)) } label: {
                    Text(query).pfBody().foregroundStyle(PFColor.textPrimary)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var resultsSection: some View {
        VStack(alignment: .leading, spacing: PFSpacing.xl) {
            if !viewModel.state.results.shows.isEmpty {
                resultGroup("Shows") {
                    ForEach(viewModel.state.results.shows) { show in
                        Button { viewModel.handle(.selectShow(show)) } label: {
                            HStack(spacing: PFSpacing.sm) {
                                PFAvatar(name: show.name, size: 36)
                                VStack(alignment: .leading) {
                                    Text(show.name).pfSubhead().foregroundStyle(PFColor.textPrimary)
                                    Text(show.host.name).pfFootnote().foregroundStyle(PFColor.textTertiary)
                                }
                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if !viewModel.state.results.hosts.isEmpty {
                resultGroup("Hosts") {
                    ForEach(viewModel.state.results.hosts) { host in
                        Button { viewModel.handle(.selectHost(host)) } label: {
                            HStack(spacing: PFSpacing.sm) {
                                PFAvatar(name: host.name, size: 36)
                                Text(host.name).pfSubhead().foregroundStyle(PFColor.textPrimary)
                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            if !viewModel.state.results.episodes.isEmpty {
                resultGroup("Episodes") {
                    ForEach(viewModel.state.results.episodes) { episode in
                        Button { viewModel.handle(.selectEpisode(episode)) } label: {
                            VStack(alignment: .leading) {
                                Text(episode.title).pfSubhead().foregroundStyle(PFColor.textPrimary)
                                Text("\(episode.show.name) · \(episode.commitmentLabel)").pfFootnote().foregroundStyle(PFColor.textTertiary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func resultGroup<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: PFSpacing.sm) {
            Text(title).pfCaption().foregroundStyle(PFColor.textTertiary)
            content()
        }
    }

    private var noResultsSection: some View {
        VStack(alignment: .leading, spacing: PFSpacing.md) {
            Text("No matches for \"\(viewModel.state.query)\"")
                .pfCallout()
                .foregroundStyle(PFColor.textSecondary)
            Text("Here's what we're loving this week")
                .pfFootnote()
                .foregroundStyle(PFColor.textTertiary)
        }
    }
}
