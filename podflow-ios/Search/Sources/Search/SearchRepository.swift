import Foundation
import CoreModels

public struct SearchResults: Equatable {
    public var shows: [Show] = []
    public var hosts: [Creator] = []
    public var episodes: [Episode] = []

    public var isEmpty: Bool { shows.isEmpty && hosts.isEmpty && episodes.isEmpty }

    public init(shows: [Show] = [], hosts: [Creator] = [], episodes: [Episode] = []) {
        self.shows = shows
        self.hosts = hosts
        self.episodes = episodes
    }
}

public protocol SearchRepository {
    func search(query: String) async throws -> SearchResults
    func recentSearches() -> [String]
    func trendingSearches() -> [String]
    func saveRecentSearch(_ query: String)
    func removeRecentSearch(_ query: String)
}

/// Recent searches persist only in memory here — a real implementation
/// backs this with the same on-device persistence layer `KeychainService`
/// demonstrates the pattern for for auth, just with UserDefaults instead of
/// Keychain, since a search history isn't sensitive the way a session token
/// is.
public final class MockSearchRepository: SearchRepository {
    private var recents: [String] = ["Deep Signal", "Mara Okoye"]

    public init() {}

    public func search(query: String) async throws -> SearchResults {
        try await Task.sleep(nanoseconds: 150_000_000)
        let needle = query.lowercased()

        let mara = Creator(id: "creator_1", name: "Mara Okoye", bio: "Ten years covering the economics of everyday decisions.")
        let deepSignal = Show(id: "show_1", name: "Deep Signal", host: mara)
        let episode = Episode(id: "ep_1", title: "The Cost of Certainty", show: deepSignal, runtime: 2538)

        var results = SearchResults()
        if deepSignal.name.lowercased().contains(needle) { results.shows.append(deepSignal) }
        if mara.name.lowercased().contains(needle) { results.hosts.append(mara) }
        if episode.title.lowercased().contains(needle) { results.episodes.append(episode) }
        return results
    }

    public func recentSearches() -> [String] { recents }

    public func trendingSearches() -> [String] { ["long-form interviews", "startup stories", "Deep Signal"] }

    public func saveRecentSearch(_ query: String) {
        recents.removeAll { $0.caseInsensitiveCompare(query) == .orderedSame }
        recents.insert(query, at: 0)
        recents = Array(recents.prefix(8))
    }

    public func removeRecentSearch(_ query: String) {
        recents.removeAll { $0 == query }
    }
}
