import SwiftUI

struct SGCategoryCard: View {
    let category: SGCategory
    let value: Double

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(category.rawValue)
                    .font(.subheadline.bold())
                Text(categoryDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(formatSG(value))
                .font(.title3.monospacedDigit().bold())
                .foregroundStyle(value >= 0 ? .green : .red)
        }
        .padding()
        .background(categoryColor.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
    }

    private var categoryColor: Color {
        switch category {
        case .offTheTee: return .blue
        case .approach: return .green
        case .aroundTheGreen: return .orange
        case .putting: return .purple
        }
    }

    private var categoryDescription: String {
        switch category {
        case .offTheTee: return "Tee shots on par 4s & 5s"
        case .approach: return "Shots from >30 yds"
        case .aroundTheGreen: return "Shots from ≤30 yds"
        case .putting: return "Shots on the green"
        }
    }

    private func formatSG(_ value: Double) -> String {
        let formatted = String(format: "%.2f", value)
        return value >= 0 ? "+\(formatted)" : formatted
    }
}
