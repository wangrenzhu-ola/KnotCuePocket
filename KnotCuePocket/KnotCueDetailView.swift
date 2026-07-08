import SwiftUI

struct KnotCueDetailView: View {
    @EnvironmentObject private var store: KnotCueStore
    @Binding var path: [AppRoute]
    let recordID: UUID
    @State private var showDeleteConfirm = false
    @State private var showExport = false

    var record: KnotCueRecord? { store.records.first { $0.id == recordID } }

    var body: some View {
        ScrollView {
            if let record {
                VStack(alignment: .leading, spacing: 20) {
                    HeroKnotCueStage(cue: record.cue, title: record.title, subtitle: record.cueReason)
                    KnotCueCard(record: record)
                    MiniCueComparison(newText: "Newest: \(record.cue.rawValue)", previousText: KnotCueEngine.comparisonCopy(newCue: record.cue, previous: store.records.dropFirst().first))
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Build card").font(.headline)
                        Text("Rope path cards: \(record.ropePathCards)")
                        Text("Checkpoint beads: \(record.checkpointBeads)")
                        Text("Pocket rescue cue: \(record.pocketRescueCue)")
                        Text("Step one: \(record.stepOne)")
                        Text("Step two: \(record.stepTwo)")
                        Text("Step three: \(record.stepThree)")
                        Text("Confidence stamp: \(record.confidenceStamp)")
                        Text(record.careNote.isEmpty ? "No extra note saved." : record.careNote)
                    }
                    HStack {
                        Button("Edit") { path.append(.studio(KnotCueDraft(record: record))) }
                        Button("Export") { showExport = true }
                        Button("Delete", role: .destructive) { showDeleteConfirm = true }
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
            } else {
                ContentUnavailableView("Knot Cue unavailable", systemImage: "exclamationmark.triangle", description: Text("This Knot Cue may have been deleted locally."))
            }
        }
        .navigationTitle("Knot Cue Detail")
        .alert("Delete this Knot Cue?", isPresented: $showDeleteConfirm, presenting: record) { record in
            Button("Delete", role: .destructive) { store.delete(record); path.removeAll() }
            Button("Cancel", role: .cancel) { }
        } message: { record in Text("Remove \(record.title) from local storage?") }
        .sheet(isPresented: $showExport) { if let record { ExportSheet(text: store.exportText(for: record)) } }
    }
}

private struct ExportSheet: View {
    @Environment(\.dismiss) private var dismiss
    let text: String
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("Local export preview").font(.title2.bold())
                Text(text).padding().background(.thinMaterial, in: RoundedRectangle(cornerRadius: 18))
                Text("Premium unlocks extra knot scenarios export. This preview never uploads data.").font(.footnote).foregroundStyle(.secondary)
                Spacer()
            }
            .padding()
            .toolbar { Button("Done") { dismiss() } }
        }
    }
}
