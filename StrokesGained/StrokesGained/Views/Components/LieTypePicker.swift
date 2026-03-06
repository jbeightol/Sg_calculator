import SwiftUI

struct LieTypePicker: View {
    @Binding var selectedLie: LieType

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Lie Type")
                .font(.headline)

            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(LieType.allCases) { lie in
                    Button {
                        selectedLie = lie
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: lie.icon)
                                .font(.title3)
                            Text(lie.displayName)
                                .font(.caption.bold())
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            selectedLie == lie
                                ? Color.blue.opacity(0.2)
                                : Color.secondary.opacity(0.1),
                            in: RoundedRectangle(cornerRadius: 10)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(selectedLie == lie ? .blue : .clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
