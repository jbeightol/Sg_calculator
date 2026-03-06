import SwiftUI

struct HoleSummaryView: View {
    let hole: Hole

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Hole header
                VStack(spacing: 4) {
                    Text("Hole \(hole.number)")
                        .font(.title.bold())
                    HStack(spacing: 16) {
                        Text("Par \(hole.par)")
                        Text("\(hole.totalStrokes) strokes")
                        let diff = hole.scoreToPar
                        Text(diff == 0 ? "E" : (diff > 0 ? "+\(diff)" : "\(diff)"))
                            .foregroundStyle(diff <= 0 ? .green : .red)
                    }
                    .foregroundStyle(.secondary)
                }

                // SG by category
                VStack(alignment: .leading, spacing: 8) {
                    Text("Strokes Gained")
                        .font(.headline)

                    ForEach(SGCategory.allCases) { category in
                        let sg = hole.strokesGained(for: category)
                        if sg != 0 {
                            SGCategoryCard(category: category, value: sg)
                        }
                    }
                }
                .padding()
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))

                // Shot detail
                VStack(alignment: .leading, spacing: 12) {
                    Text("Shot Detail")
                        .font(.headline)

                    ForEach(hole.sortedShots) { shot in
                        ShotDetailRow(shot: shot)
                    }
                }
                .padding()
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
            .padding()
        }
        .navigationTitle("Hole \(hole.number)")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ShotDetailRow: View {
    let shot: Shot

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Image(systemName: shot.lieType.icon)
                        .font(.caption)
                    Text("Shot \(shot.sequence)")
                        .font(.subheadline.bold())
                }

                Text("\(shot.lieType.displayName) \u{2022} \(distanceString)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if let sg = shot.strokesGained {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(formatSG(sg))
                        .font(.body.monospacedDigit().bold())
                        .foregroundStyle(sg >= 0 ? .green : .red)
                    if let category = shot.sgCategory {
                        Text(category.rawValue)
                            .font(.system(size: 9))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var distanceString: String {
        if shot.lieType == .green {
            return String(format: "%.0f ft to pin", shot.distanceToPin)
        }
        return String(format: "%.0f yds to pin", shot.distanceToPin)
    }

    private func formatSG(_ value: Double) -> String {
        let formatted = String(format: "%.2f", value)
        return value >= 0 ? "+\(formatted)" : formatted
    }
}
