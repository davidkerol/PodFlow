import Foundation
import CoreModels

/// Backs Show pages, Episode Detail, and Creator Profile. Same pattern as
/// `HomeRepository`: an interface first, a mock stand-in second, so nothing
/// here changes shape when the Catalog service from the architecture doc
/// exists to back it for real.
public protocol ContentRepository {
    func fetchEpisodes(for show: Show) async throws -> [Episode]
    func fetchClips(for show: Show) async throws -> [Clip]
    func fetchShows(hostedBy creator: Creator) async throws -> [Show]
    func isFollowing(showID: String) -> Bool
    func toggleFollow(showID: String) -> Bool
}

public final class MockContentRepository: ContentRepository {
    public init() {}

    private var followedShowIDs: Set<String> = []

    public func fetchEpisodes(for show: Show) async throws -> [Episode] {
        try await Task.sleep(nanoseconds: 300_000_000)
        return (1...4).map { i in
            Episode(
                id: "\(show.id)_ep_\(i)",
                title: Self.sampleTitles[i % Self.sampleTitles.count],
                show: show,
                runtime: TimeInterval(1500 + i * 300),
                publishedAt: Calendar.current.date(byAdding: .day, value: -i * 7, to: .now) ?? .now
            )
        }
    }

    public func fetchClips(for show: Show) async throws -> [Clip] {
        try await Task.sleep(nanoseconds: 200_000_000)
        let episode = Episode(id: "\(show.id)_ep_1", title: Self.sampleTitles[0], show: show, runtime: 1800)
        return [
            Clip(id: "\(show.id)_clip_1", title: "\"The part everyone shares\"", sourceEpisode: episode, startTime: 842, duration: 96),
            Clip(id: "\(show.id)_clip_2", title: "\"Where it turns\"", sourceEpisode: episode, startTime: 1210, duration: 74)
        ]
    }

    public func fetchShows(hostedBy creator: Creator) async throws -> [Show] {
        try await Task.sleep(nanoseconds: 200_000_000)
        return [Show(id: "show_\(creator.id)", name: "\(creator.name)'s Show", host: creator)]
    }

    public func isFollowing(showID: String) -> Bool {
        followedShowIDs.contains(showID)
    }

    public func toggleFollow(showID: String) -> Bool {
        if followedShowIDs.contains(showID) {
            followedShowIDs.remove(showID)
        } else {
            followedShowIDs.insert(showID)
        }
        return followedShowIDs.contains(showID)
    }

    private static let sampleTitles = [
        "The Cost of Certainty", "Night Shift", "Long Way Round", "Slow Money", "Ordinary Risk"
    ]
}
