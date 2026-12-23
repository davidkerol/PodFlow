import Foundation

/// Moved here from the Home package in Milestone 3: once Show pages,
/// Episode Detail, and Search all needed the same type, it stopped being
/// something one feature module should own.
public struct Episode: Identifiable, Hashable {
    public let id: String
    public let title: String
    public let show: Show
    public let runtime: TimeInterval
    public let publishedAt: Date
    public let whyThisReason: String?

    public init(
        id: String,
        title: String,
        show: Show,
        runtime: TimeInterval,
        publishedAt: Date = .now,
        whyThisReason: String? = nil
    ) {
        self.id = id
        self.title = title
        self.show = show
        self.runtime = runtime
        self.publishedAt = publishedAt
        self.whyThisReason = whyThisReason
    }

    /// "a commute," "a coffee," "a Sunday" — the commitment-framed runtime
    /// language from the Home spec, with exact duration still available via
    /// `preciseDuration`.
    public var commitmentLabel: String {
        switch runtime {
        case ..<900: return "a coffee"
        case ..<2700: return "a commute"
        case ..<5400: return "an evening"
        default: return "a Sunday"
        }
    }

    public var preciseDuration: String {
        let minutes = Int(runtime) / 60
        return "\(minutes / 60):\(String(format: "%02d", minutes % 60))"
    }
}
