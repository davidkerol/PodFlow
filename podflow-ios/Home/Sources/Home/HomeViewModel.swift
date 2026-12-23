import Foundation
import Observation
import CoreModels

/// One-off effects the view reacts to once and doesn't replay on state
/// rebuild — currently just the hook for navigating to Preview/Detail once
/// that screen exists. Kept separate from `HomeUiState` per the
/// architecture's UDF pattern: state is what's rendered, effects are what
/// happen once.
public enum HomeEffect: Equatable {
    case episodeSelected(Episode)
}

@Observable
public final class HomeViewModel {
    public private(set) var state = HomeUiState()

    /// Exposed for the view to consume one-off effects (e.g. via `.task` or
    /// an `AsyncStream` iteration) once a navigation destination exists to
    /// send them to. Not consumed by anything yet in this milestone — see
    /// `HomeIntent.selectHero`'s doc comment.
    public private(set) var pendingEffect: HomeEffect?

    private let repository: HomeRepository

    public init(repository: HomeRepository = MockHomeRepository()) {
        self.repository = repository
    }

    public func handle(_ intent: HomeIntent) {
        switch intent {
        case .onAppear, .retry:
            loadDailyPick()

        case .selectHero:
            guard let pick = state.currentPick else { return }
            pendingEffect = .episodeSelected(pick)

        case .notThisOne:
            advanceToNextAlternate()

        case .selectAlternate(let episode):
            promote(episode)
        }
    }

    // MARK: - Loading

    private func loadDailyPick() {
        state.phase = .loading

        Task {
            do {
                let pick = try await repository.fetchDailyPick()
                let alternates = try await repository.fetchAlternates(excluding: pick.id)

                state.currentPick = pick
                // Bounded at 3, per the Home spec — never more, regardless
                // of what the repository returns.
                state.alternates = Array(alternates.prefix(3))
                state.phase = .ready
            } catch HomeRepositoryError.noTasteSignal {
                state.phase = .noTasteSignal
            } catch {
                state.phase = .offline
            }
        }
    }

    // MARK: - Interactions

    /// "Not this one": consumes the next alternate from the bounded queue
    /// and promotes it to the hero position. The dismissed pick is not
    /// returned to the row — saying "not this one" is a dismissal, not a
    /// swap. Once the queue is empty, the row settles into its closing
    /// state rather than looping back to the start.
    private func advanceToNextAlternate() {
        guard !state.alternates.isEmpty else {
            state.phase = .alternatesExhausted
            return
        }

        let next = state.alternates.removeFirst()
        state.currentPick = next

        if state.alternates.isEmpty {
            state.phase = .alternatesExhausted
        }

        Task { [repository] in
            await repository.recordNotInterested(episodeID: next.id)
        }
    }

    /// Tapping an alternate directly promotes it: it becomes the hero, and
    /// the previous hero takes its place in the row — a swap, not a
    /// dismissal, matching the "promote" animation the Home spec describes
    /// as simultaneous rather than sequential.
    private func promote(_ episode: Episode) {
        guard let previousHero = state.currentPick,
              let index = state.alternates.firstIndex(of: episode) else { return }

        state.alternates[index] = previousHero
        state.currentPick = episode
    }
}
