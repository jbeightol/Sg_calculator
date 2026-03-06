import SwiftUI

struct HoleView: View {
    @Bindable var hole: Hole
    @State private var showingPinPlacement = false
    @State private var showingShotTracking = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Pin status
                pinStatusSection

                // Shot list
                if !hole.shots.isEmpty {
                    shotListSection
                }

                // Record shot button
                recordShotButton

                Spacer(minLength: 40)
            }
            .padding()
        }
        .sheet(isPresented: $showingPinPlacement) {
            PinPlacementView(hole: hole)
        }
        .sheet(isPresented: $showingShotTracking) {
            ShotTrackingView(hole: hole)
        }
    }

    private var pinStatusSection: some View {
        Group {
            if hole.hasPinPosition {
                HStack {
                    Image(systemName: "flag.fill")
                        .foregroundStyle(.green)
                    Text("Pin position set")
                        .font(.subheadline)
                    Spacer()
                    Button("Change") {
                        showingPinPlacement = true
                    }
                    .font(.caption)
                }
                .padding()
                .background(.green.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
            } else {
                Button {
                    showingPinPlacement = true
                } label: {
                    HStack {
                        Image(systemName: "flag")
                        Text("Set Pin Position")
                            .font(.subheadline.bold())
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(.orange.opacity(0.15), in: RoundedRectangle(cornerRadius: 10))
                    .foregroundStyle(.orange)
                }
            }
        }
    }

    private var shotListSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Shots")
                    .font(.headline)
                Spacer()
                Text("\(hole.shots.count) shot\(hole.shots.count == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ForEach(hole.sortedShots) { shot in
                HStack {
                    Image(systemName: shot.lieType.icon)
                        .frame(width: 24)
                        .foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Shot \(shot.sequence)")
                            .font(.subheadline.bold())
                        Text(shot.lieType.displayName)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    Text(shot.timestamp, style: .time)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)

                if shot.id != hole.sortedShots.last?.id {
                    Divider()
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private var recordShotButton: some View {
        Button {
            showingShotTracking = true
        } label: {
            HStack {
                Image(systemName: "location.fill")
                Text("Record Shot")
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(.blue, in: RoundedRectangle(cornerRadius: 14))
            .foregroundStyle(.white)
        }
    }
}
