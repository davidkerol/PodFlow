import XCTest
@testable import Content
@testable import CoreModels

final class EpisodeDetailViewModelTests: XCTestCase {
    private func makeEpisode() -> Episode {
        let host = Creator(id: "c1", name: "Mara Okoye", bio: "")
        let show = Show(id: "s1", name: "Deep Signal", host: host)
        return Episode(id: "e1", title: "The Cost of Certainty", show: show, runtime: 2538)
    }

    func test_watch_producesWatchRequestedEffect_notFromBeginning() {
        let viewModel = EpisodeDetailViewModel(episode: makeEpisode())
        viewModel.handle(.watch)

        XCTAssertEqual(viewModel.pendingEffect, .watchRequested(makeEpisode(), fromBeginning: false))
    }

    func test_startFromBeginning_setsFromBeginningTrue() {
        let viewModel = EpisodeDetailViewModel(episode: makeEpisode())
        viewModel.handle(.startFromBeginning)

        XCTAssertEqual(viewModel.pendingEffect, .watchRequested(makeEpisode(), fromBeginning: true))
    }

    func test_thumbsUp_isToggle_notStickySelection() {
        let viewModel = EpisodeDetailViewModel(episode: makeEpisode())

        viewModel.handle(.thumbsUp)
        XCTAssertEqual(viewModel.state.thumbsState, .up)

        viewModel.handle(.thumbsUp) // tapping again clears it
        XCTAssertEqual(viewModel.state.thumbsState, .none)
    }

    func test_thumbsUpThenThumbsDown_areMutuallyExclusive() {
        let viewModel = EpisodeDetailViewModel(episode: makeEpisode())

        viewModel.handle(.thumbsUp)
        viewModel.handle(.thumbsDown)

        XCTAssertEqual(viewModel.state.thumbsState, .down)
    }

    func test_selectCreator_effectCarriesEpisodesHost() {
        let episode = makeEpisode()
        let viewModel = EpisodeDetailViewModel(episode: episode)

        viewModel.handle(.selectCreator)

        XCTAssertEqual(viewModel.pendingEffect, .creatorSelected(episode.show.host))
    }
}
