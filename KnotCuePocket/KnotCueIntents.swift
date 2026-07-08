import AppIntents
import Checkedation

struct DraftKnotCueIntent: AppIntent {
    static var title: LocalizedStringResource = "Draft Knot Cue"
    static var description = IntentDescription("Creates an editable KnotCue Pocket draft title and opens the app. It never saves autonomously.")
    static var openAppWhenRun: Bool = true

    @Parameter(title: "Knot Cue Title") var title: String

    init() { self.title = "" }
    init(title: String) { self.title = title }

    func perform() async throws -> some IntentResult & ProvidesDialog {
        UserDefaults.standard.set(title, forKey: "pendingKnotCueTitle")
        return .result(dialog: "Editable Knot Cue draft ready. Review it before saving.")
    }
}

struct KnotCueShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: DraftKnotCueIntent(), phrases: ["Draft a \(.applicationName) knot cue"], shortTitle: "Draft Knot Cue", systemImageName: "figure.rope")
    }
}
