import Observation
import CoreModels

public struct ShowPageUiState: Equatable {
    public enum Phase: Equatable { case loading, ready, error }

    public var phase: Phase = .loading
    public var episodes: [Episode] = []
    public var clips: [Clip] = []
    public var isFollowing = false
}

public enum ShowPageIntent {
    case onAppear
    case toggleFollow
    case selectEpisode(Episode)
    case selectHost
    case retry
}

public enum ShowPageEffect: Equatable {
    case episodeSelected(Episode)
    case creatorSelected(Creator)
}

@Observable
public final class ShowPageViewModel {
    public let show: Show
    public private(set) var state = ShowPageUiState()
    public private(set) var pendingEffect: ShowPageEffect?

    private let repository: ContentRepository

    public init(show: Show, repository: ContentRepository = MockContentRepository()) {
        self.show = show
        self.repository = repository
        self.state.isFollowing = repository.isFollowing(showID: show.id)
    }

    public func handle(_ intent: ShowPageIntent) {
        switch intent {
        case .onAppear, .retry:
            load()

        case .toggleFollow:
            state.isFollowing = repository.toggleFollow(showID: show.id)

        case .selectEpisode(let episode):
            pendingEffect = .episodeSelected(episode)

        case .selectHost:
            pendingEffect = .creatorSelected(show.host)
        }
    }

    private func load() {
        state.phase = .loading
        Task {
            do {
                async let episodes = repository.fetchEpisodes(for: show)
                async let clips = repository.fetchClips(for: show)
                state.episodes = try await episodes
                state.clips = try await clips
                state.phase = .ready
            } catch {
                state.phase = .error
            }
        }
    }
}
