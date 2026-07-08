import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: KnotCueStore
    @EnvironmentObject private var premium: PremiumStore
    @Binding var path: [AppRoute]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                HeroKnotCueStage(cue: store.records.first?.cue ?? .watch, title: "KnotCue", subtitle: store.latestComparison)
                    .accessibilityLabel("Miniature knot cue with practice cue color and saved Knot Cue comparison")

                if store.records.isEmpty {
                    EmptyKnotCueView(create: startKnotCue)
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recent Knot Cues").font(.title2.bold())
                        ForEach(store.records) { record in
                            Button { path.append(.detail(record.id)) } label: { KnotCueCard(record: record) }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Open Knot Cue \(record.title), cue \(record.cue.rawValue)")
                        }
                    }
                }

                PremiumPreviewCard(isUnlocked: premium.isPremiumUnlocked) { path.append(.paywall) }
                Button("Start your first Knot Cue.", action: startKnotCue)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .accessibilityLabel("Start your first Knot Cue")
                Button("Privacy and AI boundary") { path.append(.privacy) }
                    .accessibilityLabel("Open Privacy and AI boundary sheet")
            }
            .padding()
        }
        .navigationTitle("Knot Cues")
        .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("New") { startKnotCue() } } }
        .task { await premium.loadProducts() }
    }

    private func startKnotCue() {
        store.startNewDraft()
        path.append(.studio(.blank))
    }
}

private struct EmptyKnotCueView: View {
    let create: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Start your first Knot Cue.").font(.title2.bold())
            Text("Pick a real task scenario, follow three rope path cards, mark checkpoint beads, and save a pocket rescue cue with a confidence stamp. KnotCue stays local and never claims a live instructor, rescue guarantee, or community ranking.")
            MiniCueComparison(newText: "No saved cue yet", previousText: "Comparison appears after your first save")
            Button("Create Knot Cue", action: create).buttonStyle(.borderedProminent)
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 24))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Empty Knot Cue starter card with rope path cards, checkpoint beads, pocket rescue cue, confidence stamp, and Create Knot Cue button")
    }
}
