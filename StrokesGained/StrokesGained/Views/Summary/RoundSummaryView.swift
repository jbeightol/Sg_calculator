import SwiftUI

struct RoundSummaryView: View {
    let round: Round

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                VStack(spacing: 8) {
                    Text(round.courseName)
                        .font(.title2.bold())
                    Text(round.date, style: .date)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 24) {
                        VStack {
                            Text("\(round.totalStrokes)")
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                            Text("Total")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        VStack {
                            Text(round.scoreToParString)
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                                .foregroundStyle(round.scoreToPar <= 0 ? .green : .red)
                            Text("To Par")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        VStack {
                            Text(formatSG(round.totalStrokesGained))
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                                .foregroundStyle(round.totalStrokesGained >= 0 ? .green : .red)
                            Text("Total SG")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.top, 8)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))

                // SG Category Breakdown
                VStack(alignment: .leading, spacing: 12) {
                    Text("Strokes Gained Breakdown")
                        .font(.headline)

                    ForEach(SGCategory.allCases) { category in
                        SGCategoryCard(
                            category: category,
                            value: round.strokesGained(for: category)
                        )
                    }
                }
                .padding()
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))

                // Per-Hole Detail
                VStack(alignment: .leading, spacing: 12) {
                    Text("Hole by Hole")
                        .font(.headline)

                    ForEach(round.sortedHoles.filter { !$0.shots.isEmpty }) { hole in
                        NavigationLink {
                            HoleSummaryView(hole: hole)
                        } label: {
                            HoleRowView(hole: hole)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))

                // Export
                ShareLink(
                    item: ExportManager.exportCSV(round: round),
                    preview: SharePreview("Round at \(round.courseName)")
                ) {
                    Label("Export as CSV", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.blue, in: RoundedRectangle(cornerRadius: 12))
                        .foregroundStyle(.white)
                }
            }
            .padding()
        }
        .navigationTitle("Round Summary")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func formatSG(_ value: Double) -> String {
        let formatted = String(format: "%.1f", value)
        return value >= 0 ? "+\(formatted)" : formatted
    }
}

struct HoleRowView: View {
    let hole: Hole

    var body: some View {
        HStack {
            Text("#\(hole.number)")
                .font(.headline)
                .frame(width: 40, alignment: .leading)

            Text("Par \(hole.par)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 45, alignment: .leading)

            Text("\(hole.totalStrokes)")
                .font(.body.monospacedDigit())
                .frame(width: 30)

            Spacer()

            let sg = hole.totalStrokesGained
            Text(formatSG(sg))
                .font(.body.monospacedDigit().bold())
                .foregroundStyle(sg >= 0 ? .green : .red)

            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }

    private func formatSG(_ value: Double) -> String {
        let formatted = String(format: "%.2f", value)
        return value >= 0 ? "+\(formatted)" : formatted
    }
}
