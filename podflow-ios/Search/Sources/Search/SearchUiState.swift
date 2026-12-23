import CoreModels

public struct SearchUiState: Equatable {
    /// `.idle` covers both "nothing typed yet" and "fewer than 2 characters
    /// typed" per the Search spec — a single character deliberately shows
    /// no results rather than noisy partial matches.
    public enum Phase: Equatable {
        case idle
        case searching
        case results
        case noResults
    }

    public var query: String = ""
    public var phase: Phase = .idle
    public var recentSearches: [String] = []
    public var trendingSearches: [String] = []
    public var results = SearchResults()

    /// The trending row only shows when there's little personal history —
    /// showing both every time would be two lists doing the same job.
    public var shouldShowTrending: Bool { recentSearches.count < 3 }

    public init() {}
}
