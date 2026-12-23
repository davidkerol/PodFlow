import Foundation
import Observation
import CoreModels

@Observable
public final class SearchViewModel {
    public private(set) var state = SearchUiState()
    public private(set) var pendingEffect: SearchEffect?

    private let repository: SearchRepository
    private var searchTask: Task<Void, Never>?

    public init(repository: SearchRepository = MockSearchRepository()) {
        self.repository = repository
    }

    public func handle(_ intent: SearchIntent) {
        switch intent {
        case .onAppear:
            state.recentSearches = repository.recentSearches()
            state.trendingSearches = repository.trendingSearches()

        case .queryChanged(let text):
            state.query = text
            debounceSearch(for: text)

        case .selectRecent(let query):
            state.query = query
            runSearch(query)

        case .removeRecent(let query):
            repository.removeRecentSearch(query)
            state.recentSearches = repository.recentSearches()

        case .clear:
            searchTask?.cancel()
            state.query = ""
            state.phase = .idle

        case .selectShow(let show):
            pendingEffect = .showSelected(show)

        case .selectHost(let host):
            pendingEffect = .creatorSelected(host)

        case .selectEpisode(let episode):
            pendingEffect = .episodeSelected(episode)
        }
    }

    /// A single character deliberately shows no results (per spec), and a
    /// short debounce avoids firing a search on every keystroke — this is
    /// the one screen in the app where per-keystroke motion or reload would
    /// actively work against it, so even the loading state stays quiet.
    private func debounceSearch(for text: String) {
        searchTask?.cancel()

        guard text.count >= 2 else {
            state.phase = .idle
            return
        }

        searchTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 200_000_000)
            guard !Task.isCancelled else { return }
            await self?.runSearchAsync(text)
        }
    }

    private func runSearch(_ query: String) {
        searchTask?.cancel()
        searchTask = Task { [weak self] in
            await self?.runSearchAsync(query)
        }
    }

    private func runSearchAsync(_ query: String) async {
        state.phase = .searching
        do {
            let results = try await repository.search(query: query)
            guard !Task.isCancelled else { return }
            state.results = results
            state.phase = results.isEmpty ? .noResults : .results
            if !results.isEmpty {
                repository.saveRecentSearch(query)
                state.recentSearches = repository.recentSearches()
            }
        } catch {
            state.phase = .noResults
        }
    }
}
