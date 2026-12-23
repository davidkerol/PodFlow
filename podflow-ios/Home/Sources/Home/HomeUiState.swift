import CoreModels

/// Home's state, following the same immutable-struct-owned-by-a-ViewModel
/// shape used everywhere else in the app. `phase` carries every empty/error
/// state the Home spec defines explicitly, rather than the view inferring
/// state from a tangle of optionals and booleans.
public struct HomeUiState: Equatable {
    public enum Phase: Equatable {
        case loading
        case ready
        case noTasteSignal   // onboarding bypassed — single-input fallback, full hero weight
        case offline
        case alternatesExhausted // swiped past all 3 — "That's today's picks"
    }

    public var phase: Phase = .loading
    public var currentPick: Episode?

    /// The bounded alternates row — capped at 3 by construction, never an
    /// open-ended feed. Consumed one at a time via `.notThisOne`.
    public var alternates: [Episode] = []

    public init() {}
}
