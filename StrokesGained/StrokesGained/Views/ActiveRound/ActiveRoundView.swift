import SwiftUI

struct ActiveRoundView: View {
    @Bindable var round: Round
    @State private var currentHoleIndex = 0
    @State private var showingFinishAlert = false

    var currentHole: Hole {
        round.sortedHoles[currentHoleIndex]
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Hole navigation bar
                HStack {
                    Button {
                        if currentHoleIndex > 0 {
                            currentHoleIndex -= 1
                        }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.title3.bold())
                    }
                    .disabled(currentHoleIndex == 0)

                    Spacer()

                    VStack(spacing: 2) {
                        Text("Hole \(currentHole.number)")
                            .font(.title2.bold())
                        Text("Par \(currentHole.par)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Button {
                        if currentHoleIndex < 17 {
                            currentHoleIndex += 1
                        }
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.title3.bold())
                    }
                    .disabled(currentHoleIndex >= 17)
                }
                .padding()
                .background(.ultraThinMaterial)

                // Hole content
                HoleView(hole: currentHole)
            }
            .navigationTitle(round.courseName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Finish") {
                        showingFinishAlert = true
                    }
                }

                ToolbarItem(placement: .topBarLeading) {
                    ParPicker(par: Binding(
                        get: { currentHole.par },
                        set: { currentHole.par = $0 }
                    ))
                }
            }
            .alert("Finish Round?", isPresented: $showingFinishAlert) {
                Button("Finish", role: .destructive) {
                    finishRound()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will calculate strokes gained for all holes and complete the round.")
            }
        }
    }

    private func finishRound() {
        StrokesGainedCalculator.calculate(round: round)
        round.isComplete = true
    }
}

struct ParPicker: View {
    @Binding var par: Int

    var body: some View {
        Menu {
            ForEach([3, 4, 5], id: \.self) { value in
                Button {
                    par = value
                } label: {
                    HStack {
                        Text("Par \(value)")
                        if par == value {
                            Image(systemName: "checkmark")
                        }
                    }
                }
            }
        } label: {
            Text("Par \(par)")
                .font(.caption.bold())
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(.secondary.opacity(0.2), in: Capsule())
        }
    }
}
