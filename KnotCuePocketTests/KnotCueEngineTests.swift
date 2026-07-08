import XCTest
@testable import KnotCuePocket

final class KnotCueEngineTests: XCTestCase {
    func testReviewCueForUnclearPractice() {
        var draft = KnotCueDraft.blank
        draft.title = "Wobbly dragon"
        draft.rescueCueCount = 9
        let result = KnotCueEngine.evaluate(draft, previous: nil)
        XCTAssertEqual(result.cue, .intervene)
        XCTAssertTrue(result.reason.contains("step"))
    }

    func testNotWalkedStaysPracticeAndManual() {
        var draft = KnotCueDraft.blank
        draft.readingMode = .notTested
        let result = KnotCueEngine.evaluate(draft, previous: nil)
        XCTAssertEqual(result.cue, .watch)
        XCTAssertTrue(result.reason.contains("No build test"))
    }

    func testDraftCarriesPMKnotCueFields() throws {
        let draft = KnotCueDraft.blank
        XCTAssertTrue(draft.ropePathCards.contains("green"))
        XCTAssertTrue(draft.checkpointBeads.contains("1x2"))
        XCTAssertTrue(draft.pocketRescueCue.contains("tail"))
        XCTAssertFalse(draft.stepOne.isEmpty)
        XCTAssertFalse(draft.stepTwo.isEmpty)
        XCTAssertFalse(draft.stepThree.isEmpty)
        XCTAssertFalse(draft.confidenceStamp.isEmpty)
        _ = try JSONEncoder.knotCue.encode(draft)
    }
}
