import Observation
import CoreModels

/// Deliberately no follower counts, no listen totals, no ranking against
/// other creators — the same restraint the Creator Dashboard spec commits
/// to. A viewer-facing profile shows what a creator hosts, not how they
/// compare to anyone.
public struct CreatorProfileUiState: Equatable {
    public enum Phase: Equatable { case loading, ready, error }
    public var phase: Phase = .loading
    public var shows: [Show] = []
}

public enum CreatorProfileIntent {
    case onAppear
    case selectShow(Show)
    case retry
}

public enum CreatorProfileEffect: Equatable {
    case showSelected(Show)
}

@Observable
public final class CreatorProfileViewModel {
    public let creator: Creator
    public private(set) var state = CreatorProfileUiState()
    public private(set) var pendingEffect: CreatorProfileEffect?

    private let repository: ContentRepository

    public init(creator: Creator, repository: ContentRepository = MockContentRepository()) {
        self.creator = creator
        self.repository = repository
    }

    public func handle(_ intent: CreatorProfileIntent) {
        switch intent {
        case .onAppear, .retry:
            state.phase = .loading
            Task {
                do {
                    state.shows = try await repository.fetchShows(hostedBy: creator)
                    state.phase = .ready
                } catch {
                    state.phase = .error
                }
            }

        case .selectShow(let show):
            pendingEffect = .showSelected(show)
        }
    }
}
