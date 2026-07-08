import Checkedation

struct KnotCueEngine {
    static func evaluate(_ draft: KnotCueDraft, previous: KnotCueRecord?) -> (cue: KnotCueState, reason: String, cueHex: String, comparison: String) {
        guard draft.readingMode == .tested else {
            return (.watch, "No build test was logged today, so keep the knot cue visible and walk the steps before saving.", "D9911A", comparisonCopy(newCue: .watch, previous: previous))
        }
        if draft.ropePathCards.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || draft.checkpointBeads.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || draft.pocketRescueCue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || draft.stepCardCount >= 8 || draft.checkpointCount <= 1 || draft.rescueCueCount >= 8 || draft.observation == .needsCharacter {
            return (.intervene, "The knot cue is missing a clear step/checked bead path; adjust rope path cards before saving.", "D9534F", comparisonCopy(newCue: .intervene, previous: previous))
        }
        if draft.stepCardCount >= 7 || draft.observation == .needsWiderFeet || draft.observation == .headFallsForward || draft.observation == .tailMissing {
            return (.watch, "The knot cue is usable, but one step or checked bead should be adjusted before the next walk.", "D9911A", comparisonCopy(newCue: .watch, previous: previous))
        }
        return (.stable, "Rope path cards and checked-bead notes line up with a balanced knot cue.", "2FA872", comparisonCopy(newCue: .stable, previous: previous))
    }

    static func comparisonCopy(newCue: KnotCueState, previous: KnotCueRecord?) -> String {
        guard let previous else { return "First saved Knot Cue — the next one will compare cue changes here." }
        if previous.cue == newCue { return "Still \(newCue.rawValue): newest cue matches \(previous.title)." }
        return "Changed from \(previous.cue.rawValue) to \(newCue.rawValue) since \(previous.title)."
    }

    static func aiFallbackNote(for draft: KnotCueDraft) -> String {
        "Manual cue: \(draft.ropePathCards), \(draft.checkpointBeads), and \(draft.pocketRescueCue) become \(draft.stepOne), \(draft.stepTwo), \(draft.stepThree), and \(draft.confidenceStamp). Keep this editable; no AI route or save happens without your confirmation."
    }
}
