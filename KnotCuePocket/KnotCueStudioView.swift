import SwiftUI

struct KnotCueStudioView: View {
    @EnvironmentObject private var store: KnotCueStore
    @Binding var path: [AppRoute]
    @State private var draft: KnotCueDraft
    @State private var showSuggestionSheet = false
    @State private var localError: String?
    @State private var savedRecordID: UUID?

    init(path: Binding<[AppRoute]>, initialDraft: KnotCueDraft) {
        _path = path
        _draft = State(initialValue: initialDraft)
    }

    var body: some View {
        Form {
            if let localError {
                Section { ErrorBanner(message: localError, retry: save) }
            }
            Section("Knot Cue identity") {
                TextField("Knot Cue name", text: $draft.title)
                    .textInputAutocapitalization(.words)
                    .accessibilityLabel("Knot Cue name")
                Picker("Knot Cue style", selection: $draft.knotScenario) {
                    ForEach(KnotScenario.allCases) { Text($0.rawValue).tag($0) }
                }
                RopePathView(practice: draft.knotScenario, cue: previewCue)
                    .frame(height: 150)
                    .accessibilityLabel("Miniature knot cue preview")
            }
            Section("Knot Cue practice run") {
                Picker("Practice status", selection: $draft.readingMode) {
                    ForEach(ReadingMode.allCases) { Text($0.rawValue).tag($0) }
                }.pickerStyle(.segmented)
                if draft.readingMode == .tested {
                    Stepper("Rope path cards: \(draft.stepCardCount, specifier: "%.0f")", value: $draft.stepCardCount, in: 0...10, step: 1)
                    Stepper("Checkpoint beads: \(draft.checkpointCount, specifier: "%.0f")", value: $draft.checkpointCount, in: 0...10, step: 1)
                    Stepper("Pocket rescue cue: \(draft.rescueCueCount, specifier: "%.0f")", value: $draft.rescueCueCount, in: 0...10, step: 1)
                } else {
                    Text("Manual not-walked-yet state keeps the Knot Cue editable and reminds you to walk the step order before saving.")
                }
            }
            Section("Three rope path cards") {
                TextField("Rope path cards", text: $draft.ropePathCards, axis: .vertical)
                    .accessibilityLabel("Knot Cue rope path cards")
                TextField("Checkpoint beads", text: $draft.checkpointBeads, axis: .vertical)
                    .accessibilityLabel("Knot Cue checkpoint beads")
                TextField("Pocket rescue cue", text: $draft.pocketRescueCue, axis: .vertical)
                    .accessibilityLabel("Knot Cue pocket rescue cue")
            }
            Section("Rope path cards / checkpoint beads / confidence stamp") {
                TextField("Step one", text: $draft.stepOne, axis: .vertical)
                TextField("Step two", text: $draft.stepTwo, axis: .vertical)
                TextField("Step three", text: $draft.stepThree, axis: .vertical)
                TextField("Confidence stamp", text: $draft.confidenceStamp, axis: .vertical)
            }
            Section("Knot Cue posture observation") {
                Picker("Observation", selection: $draft.observation) {
                    ForEach(ObservationType.allCases) { Text($0.rawValue).tag($0) }
                }
                TextEditor(text: $draft.careNote)
                    .frame(minHeight: 96)
                    .accessibilityLabel("Knot Cue note")
                Button("Optional editable note cleanup") { showSuggestionSheet = true }
                    .accessibilityLabel("Open optional AI/manual fallback suggestion")
            }
            Section("Cue preview") {
                let preview = KnotCueEngine.evaluate(draft, previous: store.records.first)
                CuePill(cue: preview.cue, reason: preview.reason)
                Text(preview.comparison).font(.footnote).foregroundStyle(.secondary)
            }
            Section {
                Button("Save this Knot Cue.", action: save)
                    .buttonStyle(.borderedProminent)
                    .accessibilityLabel("Save this Knot Cue")
                Button("Simulate save failure for recovery") { store.simulateNextSaveFailure = true; save() }
                    .accessibilityLabel("Simulate Knot Cue save failure")
            }
        }
        .navigationTitle(draft.id == nil ? "Knot Cue Studio" : "Review your Knot Cue changes.")
        .sheet(isPresented: $showSuggestionSheet) { SuggestionSheet(draft: $draft) }
        .onDisappear { store.draft = draft }
    }

    private var previewCue: KnotCueState { KnotCueEngine.evaluate(draft, previous: store.records.first).cue }

    private func save() {
        do {
            let record = try store.save(draft)
            savedRecordID = record.id
            localError = nil
            path.append(.detail(record.id))
        } catch {
            localError = error.localizedDescription
        }
    }
}

private struct SuggestionSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var draft: KnotCueDraft

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Text("AI unavailable or declined? Manual flow still works.").font(.title2.bold())
                Text("This local suggestion is editable and skipped unless you tap Apply. No factory Kimi key, secret, or autonomous save is used.")
                Text(KnotCueEngine.aiFallbackNote(for: draft)).padding().background(Color(hex: "EAF7F3"), in: RoundedRectangle(cornerRadius: 18))
                Spacer()
                Button("Apply editable note") { draft.careNote = KnotCueEngine.aiFallbackNote(for: draft); dismiss() }
                    .buttonStyle(.borderedProminent)
                Button("Keep manual note") { dismiss() }
            }
            .padding()
            .navigationTitle("Manual fallback")
        }
    }
}
