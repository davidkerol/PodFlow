import CoreModels

/// User actions Home responds to. `selectHero` deliberately doesn't carry a
/// navigation destination — Preview/Detail doesn't exist as a screen yet.
/// It updates `HomeUiState` and stops there; wiring it to real navigation is
/// a one-line addition once that screen exists, not a redesign of this
/// intent.
public enum HomeIntent {
    case onAppear
    case selectHero
    case notThisOne
    case selectAlternate(Episode)
    case retry
}
