import Observation
import CoreModels

public enum EpisodeDetailIntent {
    case toggleSave
    case thumbsUp
    case thumbsDown
    case watch
    case startFromBeginning
    case selectShow
    case selectCreator
}

/// Same cross-feature-decoupling pattern as `HomeEffect`: this screen
/// doesn't know the Player exists yet, so `.watchRequested` is a value the
/// App composition root will act on once Player is built, not a navigation
/// call made from here.
public enum EpisodeDetailEffect: Equatable {
    case watchRequested(Episode, fromBeginning: Bool)
    case showSelected(Show)
    case creatorSelected(Creator)
}

public struct EpisodeDetailUiState: Equatable {
    public var isSaved = false
    public var thumbsState: ThumbsState = .none

    public enum ThumbsState: Equatable { case none, up, down }
}

@Observable
public final class EpisodeDetailViewModel {
    public let episode: Episode
    public private(set) var state = EpisodeDetailUiState()
    public private(set) var pendingEffect: EpisodeDetailEffect?

    public init(episode: Episode) {
        self.episode = episode
    }

    public func handle(_ intent: EpisodeDetailIntent) {
        switch intent {
        case .toggleSave:
            state.isSaved.toggle()

        case .thumbsUp:
            state.thumbsState = state.thumbsState == .up ? .none : .up

        case .thumbsDown:
            state.thumbsState = state.thumbsState == .down ? .none : .down

        case .watch:
            pendingEffect = .watchRequested(episode, fromBeginning: false)

        case .startFromBeginning:
            pendingEffect = .watchRequested(episode, fromBeginning: true)

        case .selectShow:
            pendingEffect = .showSelected(episode.show)

        case .selectCreator:
            pendingEffect = .creatorSelected(episode.show.host)
        }
    }
}
