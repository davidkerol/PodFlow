import XCTest
@testable import Search
@testable import CoreModels

final class FakeSearchRepository: SearchRepository {
    var resultsToReturn = SearchResults()
    private var recents: [String]
    let trending = ["long-form interviews"]

    init(recents: [String] = []) {
        self.recents = recents
    }

    func search(query: String) async throws -> SearchResults { resultsToReturn }
    func recentSearches() -> [String] { recents }
    func trendingSearches() -> [String] { trending }
    func saveRecentSearch(_ query: String) { recents.insert(query, at: 0) }
    func removeRecentSearch(_ query: String) { recents.removeAll { $0 == query } }
}

@MainActor
final class SearchViewModelTests: XCTestCase {

    func test_singleCharacterQuery_staysIdle_showsNoResults() async {
        let viewModel = SearchViewModel(repository: FakeSearchRepository())
        viewModel.handle(.queryChanged("d"))

        try? await Task.sleep(nanoseconds: 300_000_000)

        XCTAssertEqual(viewModel.state.phase, .idle)
    }

    func test_twoOrMoreCharacters_afterDebounce_returnsResults() async {
        let repo = FakeSearchRepository()
        repo.resultsToReturn = SearchResults(shows: [makeShow()])
        let viewModel = SearchViewModel(repository: repo)

        viewModel.handle(.queryChanged("deep"))
        await waitForSettled(viewModel)

        XCTAssertEqual(viewModel.state.phase, .results)
        XCTAssertEqual(viewModel.state.results.shows.count, 1)
    }

    func test_emptyResults_setsNoResultsPhase_notResults() async {
        let repo = FakeSearchRepository()
        repo.resultsToReturn = SearchResults() // empty
        let viewModel = SearchViewModel(repository: repo)

        viewModel.handle(.queryChanged("zzz"))
        await waitForSettled(viewModel)

        XCTAssertEqual(viewModel.state.phase, .noResults)
    }

    func test_trendingRow_hiddenWhenThreeOrMoreRecentSearchesExist() {
        let repo = FakeSearchRepository(recents: ["a", "b", "c"])
        let viewModel = SearchViewModel(repository: repo)
        viewModel.handle(.onAppear)

        XCTAssertFalse(viewModel.state.shouldShowTrending)
    }

    func test_trendingRow_shownWhenFewerThanThreeRecentSearches() {
        let repo = FakeSearchRepository(recents: ["a"])
        let viewModel = SearchViewModel(repository: repo)
        viewModel.handle(.onAppear)

        XCTAssertTrue(viewModel.state.shouldShowTrending)
    }

    func test_removeRecent_updatesStateImmediately() {
        let repo = FakeSearchRepository(recents: ["Deep Signal"])
        let viewModel = SearchViewModel(repository: repo)
        viewModel.handle(.onAppear)

        viewModel.handle(.removeRecent("Deep Signal"))

        XCTAssertTrue(viewModel.state.recentSearches.isEmpty)
    }

    private func makeShow() -> Show {
        Show(id: "s1", name: "Deep Signal", host: Creator(id: "c1", name: "Mara Okoye", bio: ""))
    }

    /// Waits until the view model reaches a terminal phase (`.results` or
    /// `.noResults`), rather than just "not idle" — `.searching` is also
    /// "not idle" and polling could otherwise catch that transient state
    /// and assert against it, which is exactly the kind of async test
    /// flakiness worth writing the helper to avoid.
    private func waitForSettled(_ viewModel: SearchViewModel, timeout: TimeInterval = 2) async {
        let deadline = Date().addingTimeInterval(timeout)
        while viewModel.state.phase != .results, viewModel.state.phase != .noResults, Date() < deadline {
            try? await Task.sleep(nanoseconds: 20_000_000)
        }
    }
}
