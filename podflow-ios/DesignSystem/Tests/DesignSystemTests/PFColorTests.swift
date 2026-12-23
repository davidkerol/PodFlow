import XCTest
@testable import DesignSystem

/// Covers the one piece of real logic in the tokens layer: hex-to-UIColor
/// parsing. The token *values* (Ember 500 is #D9662E) aren't worth unit
/// testing — they're a transcription, not logic, and a test that just
/// repeats the same literal back at itself catches nothing. What's actually
/// worth verifying is that the parser itself is correct, since a subtle bit-
/// shift bug there would quietly mis-render every color in the app.
final class PFColorTests: XCTestCase {

    func test_hexInit_parsesPureRed() {
        let color = UIColor(hex: "#FF0000")
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)

        XCTAssertEqual(r, 1.0, accuracy: 0.001)
        XCTAssertEqual(g, 0.0, accuracy: 0.001)
        XCTAssertEqual(b, 0.0, accuracy: 0.001)
    }

    func test_hexInit_parsesEmber500Correctly() {
        // #D9662E -> (217, 102, 46)
        let color = UIColor(hex: "#D9662E")
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)

        XCTAssertEqual(r, 217.0 / 255.0, accuracy: 0.001)
        XCTAssertEqual(g, 102.0 / 255.0, accuracy: 0.001)
        XCTAssertEqual(b, 46.0 / 255.0, accuracy: 0.001)
    }

    func test_hexInit_toleratesMissingHashPrefix() {
        let withHash = UIColor(hex: "#B84F20")
        let withoutHash = UIColor(hex: "B84F20")

        var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
        var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
        withHash.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
        withoutHash.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)

        XCTAssertEqual(r1, r2, accuracy: 0.001)
        XCTAssertEqual(g1, g2, accuracy: 0.001)
        XCTAssertEqual(b1, b2, accuracy: 0.001)
    }

    func test_radiusStyle_usesContinuousCurvatureAtAndAbove16pt() {
        XCTAssertEqual(PFRadius.style(for: PFRadius.md), .continuous)   // 16pt
        XCTAssertEqual(PFRadius.style(for: PFRadius.lg), .continuous)   // 24pt
        XCTAssertEqual(PFRadius.style(for: PFRadius.xs), .circular)     // 8pt
        XCTAssertEqual(PFRadius.style(for: PFRadius.sm), .circular)     // 12pt
    }
}
