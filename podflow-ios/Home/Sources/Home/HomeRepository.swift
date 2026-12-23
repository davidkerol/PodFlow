import Foundation
import CoreModels

/// Errors `HomeViewModel` maps directly onto specific `HomeUiState.Phase`
/// cases, per the Home spec's empty states — a network failure and "no
/// taste signal yet" are different situations with different UI, not both
/// reduced to one generic error screen.
public enum HomeRepositoryError: Error {
    case noTasteSignal
    case offline
}

/// What the taste-graph service (per the architecture doc) exposes to
/// Home: one daily pick, and a small bounded set of alternates — never an
/// open-ended feed. Real network implementation of this protocol lands once
/// the Taste Graph service exists; until then, `MockHomeRepository` below is
/// a deliberate, correctly-abstracted stand-in, not a placeholder — the view
/// and view model are written against this interface and won't change when
/// the network-backed implementation replaces it.
public protocol HomeRepository {
    func fetchDailyPick() async throws -> Episode
    func fetchAlternates(excluding currentPickID: String) async throws -> [Episode]
    func recordNotInterested(episodeID: String) async
}

public final class MockHomeRepository: HomeRepository {
    public init() {}

    public func fetchDailyPick() async throws -> Episode {
        try await Task.sleep(nanoseconds: 400_000_000) // simulates real network latency for state-transition testing
        return Self.library[0]
    }

    public func fetchAlternates(excluding currentPickID: String) async throws -> [Episode] {
        try await Task.sleep(nanoseconds: 200_000_000)
        return Self.library.filter { $0.id != currentPickID }
    }

    public func recordNotInterested(episodeID: String) async {
        // Would post a taste-graph signal event in the real implementation.
    }

    private static let mara = Creator(id: "creator_1", name: "Mara Okoye", bio: "Ten years covering the economics of everyday decisions.")
    private static let deepSignal = Show(id: "show_1", name: "Deep Signal", host: mara, description: "Long conversations about the decisions we don't examine closely enough.")
    private static let library: [Episode] = [
        Episode(
            id: "ep_1",
            title: "The Cost of Certainty",
            show: deepSignal,
            runtime: 2538,
            whyThisReason: "Because you liked \"Slow Money\""
        ),
        Episode(
            id: "ep_2",
            title: "Night Shift",
            show: Show(id: "show_2", name: "Field Notes", host: Creator(id: "creator_2", name: "Priya Anand", bio: "Field reporting from places most shows skip.")),
            runtime: 1860
        ),
        Episode(
            id: "ep_3",
            title: "Long Way Round",
            show: Show(id: "show_3", name: "Ordinary Risk", host: Creator(id: "creator_3", name: "Tomas Reyes", bio: "Stories about the risks we take without noticing.")),
            runtime: 3120
        ),
        Episode(
            id: "ep_4",
            title: "Slow Money",
            show: deepSignal,
            runtime: 2760
        )
    ]
}
