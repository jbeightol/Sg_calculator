import MapKit
import SwiftUI

struct PinPlacementView: View {
    @Bindable var hole: Hole
    @Environment(\.dismiss) private var dismiss
    @State private var locationManager = LocationManager()
    @State private var pinPosition: CLLocationCoordinate2D?
    @State private var cameraPosition: MapCameraPosition = .automatic
    @State private var entryMode: PinEntryMode = .map

    enum PinEntryMode: String, CaseIterable {
        case map = "Map"
        case manual = "Manual"
    }

    // Manual entry state
    @State private var depthSelection: GreenDepth = .middle
    @State private var sideSelection: GreenSide = .center

    enum GreenDepth: String, CaseIterable {
        case front = "Front"
        case middle = "Middle"
        case back = "Back"

        var offsetYards: Double {
            switch self {
            case .front: return -10
            case .middle: return 0
            case .back: return 10
            }
        }
    }

    enum GreenSide: String, CaseIterable {
        case left = "Left"
        case center = "Center"
        case right = "Right"

        var offsetYards: Double {
            switch self {
            case .left: return -8
            case .center: return 0
            case .right: return 8
            }
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Entry Mode", selection: $entryMode) {
                    ForEach(PinEntryMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                switch entryMode {
                case .map:
                    mapEntryView
                case .manual:
                    manualEntryView
                }
            }
            .navigationTitle("Pin Position")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Confirm") {
                        savePinPosition()
                        dismiss()
                    }
                    .disabled(pinPosition == nil && entryMode == .map)
                }
            }
            .onAppear {
                locationManager.requestPermission()
                if let coord = locationManager.currentLocation {
                    cameraPosition = .region(MKCoordinateRegion(
                        center: coord,
                        span: MKCoordinateSpan(latitudeDelta: 0.002, longitudeDelta: 0.002)
                    ))
                    pinPosition = coord
                }
                // Load existing pin position
                if let lat = hole.pinLatitude, let lon = hole.pinLongitude {
                    let existing = CLLocationCoordinate2D(latitude: lat, longitude: lon)
                    pinPosition = existing
                    cameraPosition = .region(MKCoordinateRegion(
                        center: existing,
                        span: MKCoordinateSpan(latitudeDelta: 0.001, longitudeDelta: 0.001)
                    ))
                }
            }
        }
    }

    private var mapEntryView: some View {
        ZStack {
            Map(position: $cameraPosition, interactionModes: .all) {
                if let pin = pinPosition {
                    Annotation("Pin", coordinate: pin) {
                        Image(systemName: "flag.fill")
                            .font(.title)
                            .foregroundStyle(.red)
                    }
                }

                if let current = locationManager.currentLocation {
                    Annotation("You", coordinate: current) {
                        Circle()
                            .fill(.blue)
                            .frame(width: 12, height: 12)
                            .overlay(Circle().stroke(.white, lineWidth: 2))
                    }
                }
            }
            .mapStyle(.imagery(elevation: .flat))
            .onTapGesture { position in
                // Note: MapKit tap-to-coordinate requires MapReader in iOS 17
            }

            // Crosshair for pin placement
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "flag.fill")
                            .font(.title2)
                            .foregroundStyle(.red)
                        Text("Move map to position pin")
                            .font(.caption)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(.ultraThinMaterial, in: Capsule())
                    }
                    Spacer()
                }
                Spacer()
            }

            // Use map center as pin position
            VStack {
                Spacer()
                Button {
                    setMapCenterAsPin()
                } label: {
                    Label("Place Pin at Center", systemImage: "flag.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.green, in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.white)
                }
                .padding()
            }
        }
    }

    private var manualEntryView: some View {
        VStack(spacing: 24) {
            Text("Set approximate pin position relative to green center")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            VStack(alignment: .leading, spacing: 12) {
                Text("Depth")
                    .font(.headline)
                Picker("Depth", selection: $depthSelection) {
                    ForEach(GreenDepth.allCases, id: \.self) { depth in
                        Text(depth.rawValue)
                    }
                }
                .pickerStyle(.segmented)
            }
            .padding(.horizontal)

            VStack(alignment: .leading, spacing: 12) {
                Text("Side")
                    .font(.headline)
                Picker("Side", selection: $sideSelection) {
                    ForEach(GreenSide.allCases, id: \.self) { side in
                        Text(side.rawValue)
                    }
                }
                .pickerStyle(.segmented)
            }
            .padding(.horizontal)

            // Visual representation
            ZStack {
                Ellipse()
                    .fill(.green.opacity(0.3))
                    .frame(width: 200, height: 140)
                    .overlay(Ellipse().stroke(.green, lineWidth: 2))

                Image(systemName: "flag.fill")
                    .font(.title2)
                    .foregroundStyle(.red)
                    .offset(
                        x: sideSelection == .left ? -40 : (sideSelection == .right ? 40 : 0),
                        y: depthSelection == .front ? 30 : (depthSelection == .back ? -30 : 0)
                    )
                    .animation(.easeInOut, value: depthSelection)
                    .animation(.easeInOut, value: sideSelection)

                VStack {
                    Text("Back")
                        .font(.caption2)
                    Spacer()
                    Text("Front")
                        .font(.caption2)
                }
                .frame(height: 160)
                .foregroundStyle(.secondary)
            }
            .padding()

            Spacer()
        }
        .padding(.top)
    }

    private func setMapCenterAsPin() {
        // Use the current location as a baseline for pin placement
        if let location = locationManager.currentLocation {
            pinPosition = location
        }
    }

    private func savePinPosition() {
        switch entryMode {
        case .map:
            if let pin = pinPosition {
                hole.pinLatitude = pin.latitude
                hole.pinLongitude = pin.longitude
            }
        case .manual:
            // Offset from current location or existing pin
            if let base = locationManager.currentLocation {
                let metersPerYard = 0.9144
                let latOffset = depthSelection.offsetYards * metersPerYard / 111_111.0
                let lonOffset = sideSelection.offsetYards * metersPerYard /
                    (111_111.0 * cos(base.latitude * .pi / 180))
                hole.pinLatitude = base.latitude + latOffset
                hole.pinLongitude = base.longitude + lonOffset
            }
        }
    }
}
