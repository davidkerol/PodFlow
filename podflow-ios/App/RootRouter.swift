import Foundation
import Observation

/// The app's three primary destinations, per the navigation model: Home,
/// Discover, and Library, reachable via the tab bar. Profile and Settings
/// are deliberately absent from this enum — per the architecture, they're
/// reached via a sheet/push from within these tabs, never tab destinations
/// themselves.
public enum PFTab: Int, CaseIterable {
    case home = 0
    case discover = 1
    case library = 2
}

/// User actions the root of the app can respond to. This is a small, real
/// first application of the UDF pattern from the architecture doc — Intent
/// in, new state out — even though there's only one intent worth naming
/// yet. Every future feature ViewModel follows this exact same shape.
public enum PFRootIntent {
    case selectTab(PFTab)
}

/// Owns top-level navigation state. `@Observable` (not `ObservableObject`)
/// per the architecture's stated iOS 17+ target — it's the modern
/// replacement and avoids the `@Published` boilerplate on every property.
///
/// This milestone wires no real destinations behind these tabs yet — Home,
/// Discover, and Library don't exist as screens until their own milestones.
/// `PodFlowApp` currently points directly at the Design System Gallery
/// instead of through this router, specifically so that wiring three tabs to
/// screens that don't exist yet doesn't become placeholder UI by another
/// name. This file exists now, fully working and tested, so Milestone 2 only
/// has to add real destination views — not redesign navigation state.
@Observable
public final class RootRouter {
    public private(set) var selectedTab: PFTab = .home

    public init() {}

    public func handle(_ intent: PFRootIntent) {
        switch intent {
        case .selectTab(let tab):
            selectedTab = tab
        }
    }
}
