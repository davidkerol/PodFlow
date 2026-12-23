import XCTest
@testable import Content
@testable import CoreModels

final class FakeContentRepository: ContentRepository {
    var episodesToReturn: [Episode] = []
    var clipsToReturn: [Clip] = []
    var showsToReturn: [Show] = []
    private var followed: Set<String> = []

    func fetchEpisodes(for show: Show) async throws -> [Episode] { episodesToReturn }
    func fetchClips(for show: Show) async throws -> [Clip] { clipsToReturn }
    func fetchShows(hostedBy creator: Creator) async throws -> [Show] { showsToReturn }
    func isFollowing(showID: String) -> Bool { followed.contains(showID) }
    func toggleFollow(showID: String) -> Bool {
        if followed.contains(showID) { followed.remove(showID) } else { followed.insert(showID) }
        return followed.contains(showID)
    }
}

@MainActor
final class ShowPageViewModelTests: XCTestCase {
    private var show: Show {
        Show(id: "s1", name: "Deep Signal", host: Creator(id: "c1", name: "Mara Okoye", bio: ""))
    }

    func test_onAppear_loadsEpisodesAndClips() async {
        let repo = FakeContentRepository()
        repo.episodesToReturn = [Episode(id: "e1", title: "Ep", show: show, runtime: 1800)]
        repo.clipsToReturn = [Clip(id: "c1", title: "Clip", sourceEpisode: repo.episodesToReturn[0], startTime: 10, duration: 30)]
        let viewModel = ShowPageViewModel(show: show, repository: repo)

        viewModel.handle(.onAppear)
        await waitUntilReady(viewModel)

        XCTAssertEqual(viewModel.state.episodes.count, 1)
        XCTAssertEqual(viewModel.state.clips.count, 1)
    }

    func test_toggleFollow_flipsStateAndPersiststsThroughRepository() {
        let repo = FakeContentRepository()
        let viewModel = ShowPageViewModel(show: show, repository: repo)

        XCTAssertFalse(viewModel.state.isFollowing)
        viewModel.handle(.toggleFollow)
        XCTAssertTrue(viewModel.state.isFollowing)
        XCTAssertTrue(repo.isFollowing(showID: show.id))
    }

    func test_selectEpisode_producesEpisodeSelectedEffect() {
        let repo = FakeContentRepository()
        let viewModel = ShowPageViewModel(show: show, repository: repo)
        let episode = Episode(id: "e1", title: "Ep", show: show, runtime: 1800)

        viewModel.handle(.selectEpisode(episode))

        XCTAssertEqual(viewModel.pendingEffect, .episodeSelected(episode))
    }

    private func waitUntilReady(_ viewModel: ShowPageViewModel, timeout: TimeInterval = 2) async {
        let deadline = Date().addingTimeInterval(timeout)
        while viewModel.state.phase == .loading, Date() < deadline {
            try? await Task.sleep(nanoseconds: 20_000_000)
        }
    }
}
