import XCTest
@testable import CoreModels

final class EpisodeTests: XCTestCase {
    private func episode(runtime: TimeInterval) -> Episode {
        let host = Creator(id: "c1", name: "Mara Okoye", bio: "")
        let show = Show(id: "s1", name: "Deep Signal", host: host)
        return Episode(id: "e1", title: "Test", show: show, runtime: runtime)
    }

    func test_commitmentLabel_bucketsRuntimeCorrectly() {
        XCTAssertEqual(episode(runtime: 300).commitmentLabel, "a coffee")
        XCTAssertEqual(episode(runtime: 1800).commitmentLabel, "a commute")
        XCTAssertEqual(episode(runtime: 4000).commitmentLabel, "an evening")
        XCTAssertEqual(episode(runtime: 9000).commitmentLabel, "a Sunday")
    }

    func test_preciseDuration_formatsAsHoursColonMinutes() {
        XCTAssertEqual(episode(runtime: 2538).preciseDuration, "0:42")
        XCTAssertEqual(episode(runtime: 3720).preciseDuration, "1:02")
    }
}
