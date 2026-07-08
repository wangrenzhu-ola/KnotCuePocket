import Foundation
import SwiftUI

struct KnotCueRecord: Identifiable, Codable, Hashable {
    var id: UUID
    var title: String
    var knotScenario: KnotScenario
    var readingMode: ReadingMode
    var stepCardCount: Double
    var checkpointCount: Double
    var rescueCueCount: Double
    var observation: ObservationType
    var ropePathCards: String
    var checkpointBeads: String
    var pocketRescueCue: String
    var stepOne: String
    var stepTwo: String
    var stepThree: String
    var confidenceStamp: String
    var careNote: String
    var cue: KnotCueState
    var cueReason: String
    var knotCueHex: String
    var createdAt: Date
    var updatedAt: Date
}

enum KnotScenario: String, CaseIterable, Codable, Identifiable, Hashable {
    case dockLine = "Dock line"
    case tarpCorner = "Tarp corner"
    case campRidgeline = "Camp ridgeline"
    case giftWrap = "Gift wrap"

    var id: String { rawValue }
    var accentHex: String {
        switch self {
        case .dockLine: return "E9A43A"
        case .tarpCorner: return "B86B4B"
        case .campRidgeline: return "5F9F79"
        case .giftWrap: return "48607A"
        }
    }
}

enum ReadingMode: String, CaseIterable, Codable, Identifiable, Hashable {
    case tested = "Practiced steps"
    case notTested = "Need practice"
    var id: String { rawValue }
}

enum ObservationType: String, CaseIterable, Codable, Identifiable, Hashable {
    case standsUpright = "Confident tie"
    case needsWiderFeet = "Needs wider loop"
    case headFallsForward = "Step order confusing"
    case tailMissing = "Missing checkpoint"
    case needsCharacter = "Needs confidence stamp"
    var id: String { rawValue }
}


enum KnotCueState: String, CaseIterable, Codable, Identifiable, Hashable {
    case stable = "Ready"
    case watch = "Practice"
    case intervene = "Review"

    var id: String { rawValue }
    var color: Color {
        switch self {
        case .stable: return Color(hex: "2FA872")
        case .watch: return Color(hex: "D9911A")
        case .intervene: return Color(hex: "D9534F")
        }
    }
}

struct KnotCueDraft: Codable, Hashable {
    var id: UUID?
    var title: String
    var knotScenario: KnotScenario
    var readingMode: ReadingMode
    var stepCardCount: Double
    var checkpointCount: Double
    var rescueCueCount: Double
    var observation: ObservationType
    var ropePathCards: String
    var checkpointBeads: String
    var pocketRescueCue: String
    var stepOne: String
    var stepTwo: String
    var stepThree: String
    var confidenceStamp: String
    var careNote: String
    var lastGeneratedCue: KnotCueState?
    var lastGeneratedReason: String?

    static let blank = KnotCueDraft(
        id: nil,
        title: "",
        knotScenario: .dockLine,
        readingMode: .tested,
        stepCardCount: 5.0,
        checkpointCount: 4.0,
        rescueCueCount: 2.0,
        observation: .standsUpright,
        ropePathCards: "anchor turn, wrap turn, lock turn",
        checkpointBeads: "tail length checked, crossing clean, knot dressed",
        pocketRescueCue: "bowline cue: rabbit exits, circles tree, returns home",
        stepOne: "Make a small loop with the working end on top.",
        stepTwo: "Pass the working end up through the loop and around the standing line.",
        stepThree: "Bring the working end back through the loop and dress the knot.",
        confidenceStamp: "Practiced twice with tail length checked",
        careNote: "",
        lastGeneratedCue: nil,
        lastGeneratedReason: nil
    )

    init(record: KnotCueRecord) {
        id = record.id
        title = record.title
        knotScenario = record.knotScenario
        readingMode = record.readingMode
        stepCardCount = record.stepCardCount
        checkpointCount = record.checkpointCount
        rescueCueCount = record.rescueCueCount
        observation = record.observation
        ropePathCards = record.ropePathCards
        checkpointBeads = record.checkpointBeads
        pocketRescueCue = record.pocketRescueCue
        stepOne = record.stepOne
        stepTwo = record.stepTwo
        stepThree = record.stepThree
        confidenceStamp = record.confidenceStamp
        careNote = record.careNote
        lastGeneratedCue = record.cue
        lastGeneratedReason = record.cueReason
    }

    init(id: UUID?, title: String, knotScenario: KnotScenario, readingMode: ReadingMode, stepCardCount: Double, checkpointCount: Double, rescueCueCount: Double, observation: ObservationType, ropePathCards: String, checkpointBeads: String, pocketRescueCue: String, stepOne: String, stepTwo: String, stepThree: String, confidenceStamp: String, careNote: String, lastGeneratedCue: KnotCueState?, lastGeneratedReason: String?) {
        self.id = id
        self.title = title
        self.knotScenario = knotScenario
        self.readingMode = readingMode
        self.stepCardCount = stepCardCount
        self.checkpointCount = checkpointCount
        self.rescueCueCount = rescueCueCount
        self.observation = observation
        self.ropePathCards = ropePathCards
        self.checkpointBeads = checkpointBeads
        self.pocketRescueCue = pocketRescueCue
        self.stepOne = stepOne
        self.stepTwo = stepTwo
        self.stepThree = stepThree
        self.confidenceStamp = confidenceStamp
        self.careNote = careNote
        self.lastGeneratedCue = lastGeneratedCue
        self.lastGeneratedReason = lastGeneratedReason
    }

    var trimmedTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }
}

enum KnotCueSaveError: LocalizedError, Equatable {
    case emptyTitle
    case simulatedFailure
    case storageFailure(String)

    var errorDescription: String? {
        switch self {
        case .emptyTitle:
            return "Name this Knot Cue before saving."
        case .simulatedFailure:
            return "Couldn’t save this Knot Cue. Try again."
        case .storageFailure(let message):
            return "Couldn’t save this Knot Cue: \(message)"
        }
    }
}

enum AppRoute: Hashable {
    case studio(KnotCueDraft)
    case detail(UUID)
    case paywall
    case privacy
}

extension Color {
    init(hex: String) {
        let clean = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: clean).scanHexInt64(&value)
        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
