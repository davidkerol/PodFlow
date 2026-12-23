import SwiftUI
import DesignSystem
import CoreModels
import Home
import Content
import Search

/// This is the one file in the codebase allowed to know about every feature
/// package at once — the composition root, per the architecture's rule that
/// feature modules never import each other. Home reports "an episode was
/// picked" without knowing Episode Detail exists; this view is what actually
/// connects that report to a real destination. Same pattern repeats for
/// Show, Creator, and Search.
struct RootContentView: View {
    @State private var path = NavigationPath()
    @State private var isSearchPresented = false

    var body: some View {
        NavigationStack(path: $path) {
            HomeView(onEpisodeSelected: { path.append($0) })
                .toolbar {
                    // Temporary: Search's real entry point is the icon on
                    // Discover per its spec, and Discover doesn't exist yet.
                    // This toolbar button exists so Search is reachable and
                    // testable now rather than orphaned, unreferenced code —
                    // it moves once Discover lands.
                    ToolbarItem(placement: .topBarTrailing) {
                        PFButton(systemIcon: "magnifyingglass") { isSearchPresented = true }
                    }
                }
                .navigationDestination(for: Episode.self) { episode in
                    EpisodeDetailView(
                        episode: episode,
                        onWatch: { _, _ in
                            // Player doesn't exist yet — see EpisodeDetail's
                            // own doc comment. Nothing to route to until
                            // that milestone.
                        },
                        onShowSelected: { path.append($0) },
                        onCreatorSelected: { path.append($0) }
                    )
                }
                .navigationDestination(for: Show.self) { show in
                    ShowPageView(
                        show: show,
                        onEpisodeSelected: { path.append($0) },
                        onCreatorSelected: { path.append($0) }
                    )
                }
                .navigationDestination(for: Creator.self) { creator in
                    CreatorProfileView(creator: creator, onShowSelected: { path.append($0) })
                }
        }
        .fullScreenCover(isPresented: $isSearchPresented) {
            SearchView(
                onShowSelected: { show in
                    isSearchPresented = false
                    path.append(show)
                },
                onCreatorSelected: { creator in
                    isSearchPresented = false
                    path.append(creator)
                },
                onEpisodeSelected: { episode in
                    isSearchPresented = false
                    path.append(episode)
                }
            )
        }
    }
}
