import XCTest
@testable import KnotCuePocket

final class KnotCueEngineTests: XCTestCase {
    func testReviewCueForUnclearPractice() {
        var draft = KnotCueDraft.blank
        draft.title = "Dock line bowline"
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
        XCTAssertTrue(result.reason.contains("No practice run"))
    }

    func testDraftCarriesPMKnotCueFields() throws {
        let draft = KnotCueDraft.blank
        XCTAssertTrue(draft.ropePathCards.contains("turn"))
        XCTAssertTrue(draft.checkpointBeads.contains("checked"))
        XCTAssertTrue(draft.pocketRescueCue.contains("bowline"))
        XCTAssertFalse(draft.stepOne.isEmpty)
        XCTAssertFalse(draft.stepTwo.isEmpty)
        XCTAssertFalse(draft.stepThree.isEmpty)
        XCTAssertFalse(draft.confidenceStamp.isEmpty)
        XCTAssertFalse(draft.checkpointBeads.contains("1x2"))
        XCTAssertFalse(draft.pocketRescueCue.contains("clip tail"))
        _ = try JSONEncoder.knotCue.encode(draft)
    }
}
