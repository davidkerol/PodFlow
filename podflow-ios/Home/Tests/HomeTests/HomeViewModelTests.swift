import XCTest
@testable import Home
@testable import CoreModels

private let show = Show(id: "s1", name: "Deep Signal", host: Creator(id: "c1", name: "Mara Okoye", bio: ""))

private func episode(_ id: String) -> Episode {
    Episode(id: id, title: "Episode \(id)", show: show, runtime: 1800)
}

/// A scriptable fake so tests control exactly what the "network" returns,
/// including the two error paths the real service can produce.
final class FakeHomeRepository: HomeRepository {
    var pick: Episode = episode("pick")
    var alternates: [Episode] = [episode("alt1"), episode("alt2"), episode("alt3")]
    var errorToThrow: Error?
    private(set) var recordedNotInterestedIDs: [String] = []

    func fetchDailyPick() async throws -> Episode {
        if let errorToThrow { throw errorToThrow }
        return pick
    }

    func fetchAlternates(excluding currentPickID: String) async throws -> [Episode] {
        alternates
    }

    func recordNotInterested(episodeID: String) async {
        recordedNotInterestedIDs.append(episodeID)
    }
}

@MainActor
final class HomeViewModelTests: XCTestCase {

    func test_onAppear_loadsPickAndBoundsAlternatesToThree() async {
        let repo = FakeHomeRepository()
        repo.alternates = [episode("a"), episode("b"), episode("c"), episode("d"), episode("e")]
        let viewModel = HomeViewModel(repository: repo)

        viewModel.handle(.onAppear)
        await waitForPhase(viewModel, not: .loading)

        XCTAssertEqual(viewModel.state.phase, .ready)
        XCTAssertEqual(viewModel.state.currentPick?.id, "pick")
        // Never more than 3, even though the fake returned 5.
        XCTAssertEqual(viewModel.state.alternates.count, 3)
    }

    func test_noTasteSignalError_setsCorrectPhase_notGenericOffline() async {
        let repo = FakeHomeRepository()
        repo.errorToThrow = HomeRepositoryError.noTasteSignal
        let viewModel = HomeViewModel(repository: repo)

        viewModel.handle(.onAppear)
        await waitForPhase(viewModel, not: .loading)

        XCTAssertEqual(viewModel.state.phase, .noTasteSignal)
    }

    func test_networkFailure_setsOfflinePhase() async {
        let repo = FakeHomeRepository()
        repo.errorToThrow = URLError(.notConnectedToInternet)
        let viewModel = HomeViewModel(repository: repo)

        viewModel.handle(.onAppear)
        await waitForPhase(viewModel, not: .loading)

        XCTAssertEqual(viewModel.state.phase, .offline)
    }

    func test_notThisOne_dismissesCurrentPick_promotesNextAlternate() async {
        let repo = FakeHomeRepository()
        let viewModel = HomeViewModel(repository: repo)
        viewModel.handle(.onAppear)
        await waitForPhase(viewModel, not: .loading)

        viewModel.handle(.notThisOne)

        XCTAssertEqual(viewModel.state.currentPick?.id, "alt1")
        XCTAssertEqual(viewModel.state.alternates.map(\.id), ["alt2", "alt3"])
        XCTAssertEqual(viewModel.state.phase, .ready)
    }

    func test_notThisOne_exhaustingAllAlternates_setsClosingPhase() async {
        let repo = FakeHomeRepository()
        repo.alternates = [episode("only")]
        let viewModel = HomeViewModel(repository: repo)
        viewModel.handle(.onAppear)
        await waitForPhase(viewModel, not: .loading)

        viewModel.handle(.notThisOne)

        XCTAssertTrue(viewModel.state.alternates.isEmpty)
        XCTAssertEqual(viewModel.state.phase, .alternatesExhausted)
    }

    func test_selectAlternate_swapsHeroAndDemotesOldHeroIntoRow() async {
        let repo = FakeHomeRepository()
        let viewModel = HomeViewModel(repository: repo)
        viewModel.handle(.onAppear)
        await waitForPhase(viewModel, not: .loading)

        let target = viewModel.state.alternates[1] // "alt2"
        viewModel.handle(.selectAlternate(target))

        XCTAssertEqual(viewModel.state.currentPick?.id, "alt2")
        // The old hero ("pick") now sits in alt2's old slot, not appended
        // or dropped — a swap, not a dismissal.
        XCTAssertEqual(viewModel.state.alternates.map(\.id), ["alt1", "pick", "alt3"])
    }

    func test_selectHero_setsPendingEffectWithoutCrashing_noNavigationDestinationYet() async {
        let repo = FakeHomeRepository()
        let viewModel = HomeViewModel(repository: repo)
        viewModel.handle(.onAppear)
        await waitForPhase(viewModel, not: .loading)

        viewModel.handle(.selectHero)

        if case .episodeSelected(let episode) = viewModel.pendingEffect {
            XCTAssertEqual(episode.id, "pick")
        } else {
            XCTFail("Expected .episodeSelected effect")
        }
    }

    // MARK: - Helper

    /// `HomeViewModel` loads asynchronously; this polls briefly rather than
    /// hardcoding a sleep, since the mock's artificial latency shouldn't
    /// make this test suite slow or flaky.
    private func waitForPhase(_ viewModel: HomeViewModel, not phase: HomeUiState.Phase, timeout: TimeInterval = 2) async {
        let deadline = Date().addingTimeInterval(timeout)
        while viewModel.state.phase == phase, Date() < deadline {
            try? await Task.sleep(nanoseconds: 20_000_000)
        }
    }
}
