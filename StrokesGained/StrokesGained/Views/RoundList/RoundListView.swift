import SwiftData
import SwiftUI

struct RoundListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Round.date, order: .reverse) private var rounds: [Round]
    @State private var showingNewRound = false
    @State private var newCourseName = ""

    var body: some View {
        NavigationStack {
            List {
                if rounds.isEmpty {
                    ContentUnavailableView(
                        "No Rounds Yet",
                        systemImage: "figure.golf",
                        description: Text("Tap + to start tracking your first round.")
                    )
                }

                ForEach(rounds) { round in
                    NavigationLink(value: round) {
                        RoundRowView(round: round)
                    }
                }
                .onDelete(perform: deleteRounds)
            }
            .navigationTitle("Rounds")
            .navigationDestination(for: Round.self) { round in
                if round.isComplete {
                    RoundSummaryView(round: round)
                } else {
                    ActiveRoundView(round: round)
                }
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingNewRound = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .alert("New Round", isPresented: $showingNewRound) {
                TextField("Course Name", text: $newCourseName)
                Button("Start") {
                    startNewRound()
                }
                Button("Cancel", role: .cancel) {
                    newCourseName = ""
                }
            } message: {
                Text("Enter the course name to begin tracking.")
            }
        }
    }

    private func startNewRound() {
        let round = Round(courseName: newCourseName.isEmpty ? "Unknown Course" : newCourseName)
        modelContext.insert(round)
        newCourseName = ""
    }

    private func deleteRounds(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(rounds[index])
        }
    }
}

struct RoundRowView: View {
    let round: Round

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(round.courseName)
                    .font(.headline)
                Spacer()
                if round.isComplete {
                    Text(round.scoreToParString)
                        .font(.headline)
                        .foregroundStyle(scoreColor)
                } else {
                    Text("In Progress")
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(.orange.opacity(0.15), in: Capsule())
                }
            }

            HStack {
                Text(round.date, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if round.isComplete {
                    Spacer()
                    Text("\(round.totalStrokes) strokes")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("(\(round.holesPlayed) holes)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if round.isComplete {
                HStack(spacing: 12) {
                    ForEach(SGCategory.allCases) { category in
                        let sg = round.strokesGained(for: category)
                        VStack(spacing: 1) {
                            Text(categoryAbbrev(category))
                                .font(.system(size: 9))
                                .foregroundStyle(.secondary)
                            Text(formatSG(sg))
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .foregroundStyle(sg >= 0 ? .green : .red)
                        }
                    }
                }
                .padding(.top, 2)
            }
        }
        .padding(.vertical, 4)
    }

    private var scoreColor: Color {
        let score = round.scoreToPar
        if score < 0 { return .red }
        if score == 0 { return .primary }
        return .primary
    }

    private func categoryAbbrev(_ category: SGCategory) -> String {
        switch category {
        case .offTheTee: return "OTT"
        case .approach: return "APP"
        case .aroundTheGreen: return "ARG"
        case .putting: return "PUTT"
        }
    }

    private func formatSG(_ value: Double) -> String {
        let formatted = String(format: "%.1f", value)
        return value >= 0 ? "+\(formatted)" : formatted
    }
}
