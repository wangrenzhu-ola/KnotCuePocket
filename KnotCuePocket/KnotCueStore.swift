import Checkedation
import Combine

@MainActor
final class KnotCueStore: ObservableObject {
    @Published private(set) var records: [KnotCueRecord] = []
    @Published var draft: KnotCueDraft = .blank { didSet { persistDraft() } }
    @Published var privacyChoice = PrivacyChoice() { didSet { persistPrivacy() } }
    @Published var lastErrorMessage: String?
    @Published var lastSuccessMessage: String?
    @Published var simulateNextSaveFailure = false

    private let recordsURL: URL
    private let draftKey = "KnotCuePocket.draft"
    private let privacyKey = "KnotCuePocket.privacy"

    init(fileManager: FileManager = .default) {
        let docs = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first ?? URL(fileURLWithPath: NSTemporaryDirectory())
        recordsURL = docs.appendingPathComponent("knotcue-pocket-practices.json")
        load()
    }

    var latestComparison: String {
        guard let newest = records.first else { return "No saved comparison yet. Save the first Knot Cue to start a local history." }
        return KnotCueEngine.comparisonCopy(newCue: newest.cue, previous: records.dropFirst().first)
    }

    func startNewDraft() { draft = .blank }

    func applyOptionalSuggestion() {
        draft.careNote = KnotCueEngine.aiFallbackNote(for: draft)
    }

    @discardableResult
    func save(_ incoming: KnotCueDraft) throws -> KnotCueRecord {
        guard !incoming.trimmedTitle.isEmpty else { throw KnotCueSaveError.emptyTitle }
        if simulateNextSaveFailure {
            simulateNextSaveFailure = false
            lastErrorMessage = KnotCueSaveError.simulatedFailure.localizedDescription
            throw KnotCueSaveError.simulatedFailure
        }
        let previous = records.first(where: { $0.id != incoming.id })
        let evaluation = KnotCueEngine.evaluate(incoming, previous: previous)
        let now = Date()
        let record = KnotCueRecord(
            id: incoming.id ?? UUID(),
            title: incoming.trimmedTitle,
            knotScenario: incoming.knotScenario,
            readingMode: incoming.readingMode,
            stepCardCount: incoming.stepCardCount,
            checkpointCount: incoming.checkpointCount,
            rescueCueCount: incoming.rescueCueCount,
            observation: incoming.observation,
            ropePathCards: incoming.ropePathCards,
            checkpointBeads: incoming.checkpointBeads,
            pocketRescueCue: incoming.pocketRescueCue,
            stepOne: incoming.stepOne,
            stepTwo: incoming.stepTwo,
            stepThree: incoming.stepThree,
            confidenceStamp: incoming.confidenceStamp,
            careNote: incoming.careNote,
            cue: evaluation.cue,
            cueReason: evaluation.reason,
            knotCueHex: evaluation.cueHex,
            createdAt: records.first(where: { $0.id == incoming.id })?.createdAt ?? now,
            updatedAt: now
        )
        if let index = records.firstIndex(where: { $0.id == record.id }) { records[index] = record } else { records.insert(record, at: 0) }
        records.sort { $0.updatedAt > $1.updatedAt }
        draft = KnotCueDraft(record: record)
        do { try persistRecords() } catch { throw KnotCueSaveError.storageFailure(error.localizedDescription) }
        lastErrorMessage = nil
        lastSuccessMessage = "Knot Cue saved."
        return record
    }

    func delete(_ record: KnotCueRecord) {
        records.removeAll { $0.id == record.id }
        try? persistRecords()
    }

    func exportText(for record: KnotCueRecord) -> String {
        """
        \(record.title) — \(record.cue.rawValue): \(record.cueReason)
        Rope path cards: \(record.ropePathCards)
        Checkpoint beads: \(record.checkpointBeads)
        Pocket rescue cue: \(record.pocketRescueCue)
        Steps/checkpoint beads/practice string: \(record.stepOne); \(record.stepTwo); \(record.stepThree); \(record.confidenceStamp)
        """
    }

    private func load() {
        if let data = try? Data(contentsOf: recordsURL), let decoded = try? JSONDecoder.knotCue.decode([KnotCueRecord].self, from: data) { records = decoded.sorted { $0.updatedAt > $1.updatedAt } }
        if let data = UserDefaults.standard.data(forKey: draftKey), let decoded = try? JSONDecoder.knotCue.decode(KnotCueDraft.self, from: data) { draft = decoded }
        if let data = UserDefaults.standard.data(forKey: privacyKey), let decoded = try? JSONDecoder.knotCue.decode(PrivacyChoice.self, from: data) { privacyChoice = decoded }
        if let pending = UserDefaults.standard.string(forKey: "pendingKnotCueTitle"), !pending.isEmpty {
            draft.title = pending
            UserDefaults.standard.removeObject(forKey: "pendingKnotCueTitle")
        }
    }

    private func persistRecords() throws {
        let data = try JSONEncoder.knotCue.encode(records)
        try data.write(to: recordsURL, options: [.atomic])
    }

    private func persistDraft() {
        if let data = try? JSONEncoder.knotCue.encode(draft) { UserDefaults.standard.set(data, forKey: draftKey) }
    }

    private func persistPrivacy() {
        if let data = try? JSONEncoder.knotCue.encode(privacyChoice) { UserDefaults.standard.set(data, forKey: privacyKey) }
    }
}

struct PrivacyChoice: Codable, Hashable {
    var optionalAIRoutingAllowed = false
    var seedExamplesVisible = true
    var localExportAllowed = true
}

extension JSONEncoder {
    static var knotCue: JSONEncoder { let encoder = JSONEncoder(); encoder.dateEncodingStrategy = .iso8601; return encoder }
}

extension JSONDecoder {
    static var knotCue: JSONDecoder { let decoder = JSONDecoder(); decoder.dateDecodingStrategy = .iso8601; return decoder }
}
