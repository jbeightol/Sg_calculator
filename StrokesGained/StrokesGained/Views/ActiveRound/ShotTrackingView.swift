import CoreLocation
import SwiftUI

struct ShotTrackingView: View {
    @Bindable var hole: Hole
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var locationManager = LocationManager()
    @State private var selectedLie: LieType = .tee
    @State private var capturedLocation: CLLocationCoordinate2D?
    @State private var hasRecorded = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Location status
                locationStatusView

                // Lie type picker
                LieTypePicker(selectedLie: $selectedLie)

                // Distance to pin (if available)
                if let location = capturedLocation, hole.hasPinPosition {
                    distanceToPinView(from: location)
                }

                Spacer()

                // Action button
                if hasRecorded {
                    savedConfirmation
                } else {
                    recordButton
                }
            }
            .padding()
            .navigationTitle("Record Shot")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear {
                locationManager.requestPermission()
                // Auto-detect first shot should be from tee
                if hole.shots.isEmpty {
                    selectedLie = .tee
                } else {
                    selectedLie = .fairway
                }
                // Immediately capture location
                capturedLocation = locationManager.currentLocation
            }
            .onChange(of: locationManager.currentLocation) { _, newValue in
                if !hasRecorded {
                    capturedLocation = newValue
                }
            }
        }
    }

    private var locationStatusView: some View {
        VStack(spacing: 8) {
            if let location = capturedLocation {
                HStack {
                    Image(systemName: "location.fill")
                        .foregroundStyle(.green)
                    Text("Location captured")
                        .font(.subheadline)
                }
                Text(String(format: "%.6f, %.6f", location.latitude, location.longitude))
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
            } else if let error = locationManager.locationError {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            } else {
                HStack {
                    ProgressView()
                        .scaleEffect(0.8)
                    Text("Getting location...")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }

    private func distanceToPinView(from location: CLLocationCoordinate2D) -> some View {
        let pinCoord = CLLocationCoordinate2D(
            latitude: hole.pinLatitude!,
            longitude: hole.pinLongitude!
        )
        let dist = DistanceCalculator.distance(from: location, to: pinCoord, lieType: selectedLie)
        let unit = selectedLie == .green ? "ft" : "yds"

        return VStack(spacing: 4) {
            Text(String(format: "%.0f", dist))
                .font(.system(size: 48, weight: .bold, design: .rounded))
            Text("\(unit) to pin")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.blue.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
    }

    private var recordButton: some View {
        Button {
            recordShot()
        } label: {
            HStack {
                Image(systemName: "plus.circle.fill")
                Text("Record Shot")
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(capturedLocation != nil ? .blue : .gray,
                        in: RoundedRectangle(cornerRadius: 14))
            .foregroundStyle(.white)
        }
        .disabled(capturedLocation == nil)
    }

    private var savedConfirmation: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 48))
                .foregroundStyle(.green)
            Text("Shot \(hole.shots.count) recorded!")
                .font(.headline)

            Button("Done") {
                dismiss()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }

    private func recordShot() {
        guard let location = capturedLocation else { return }

        let shot = Shot(
            sequence: hole.shots.count + 1,
            latitude: location.latitude,
            longitude: location.longitude,
            lieType: selectedLie
        )

        // Calculate distance to pin if pin is set
        if hole.hasPinPosition {
            let pinCoord = CLLocationCoordinate2D(
                latitude: hole.pinLatitude!,
                longitude: hole.pinLongitude!
            )
            shot.distanceToPin = DistanceCalculator.distance(
                from: location,
                to: pinCoord,
                lieType: selectedLie
            )
        }

        hole.shots.append(shot)
        hasRecorded = true
    }
}
