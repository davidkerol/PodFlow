import Foundation

/// A short highlight clip — the auto-generated moments referenced throughout
/// the product vision. Carries its own `startTime`/`duration` rather than
/// being a full separate media asset, since a clip is a window into its
/// source episode's video, not a distinct upload.
public struct Clip: Identifiable, Hashable {
    public let id: String
    public let title: String
    public let sourceEpisode: Episode
    public let startTime: TimeInterval
    public let duration: TimeInterval

    public init(id: String, title: String, sourceEpisode: Episode, startTime: TimeInterval, duration: TimeInterval) {
        self.id = id
        self.title = title
        self.sourceEpisode = sourceEpisode
        self.startTime = startTime
        self.duration = duration
    }
}
