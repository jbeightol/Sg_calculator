import Foundation
import SwiftData

@Model
final class Hole {
    var id: UUID
    var number: Int
    var par: Int
    var pinLatitude: Double?
    var pinLongitude: Double?

    @Relationship(deleteRule: .cascade)
    var shots: [Shot]

    @Relationship(inverse: \Round.holes)
    var round: Round?

    init(number: Int, par: Int = 4) {
        self.id = UUID()
        self.number = number
        self.par = par
        self.shots = []
    }

    var sortedShots: [Shot] {
        shots.sorted { $0.sequence < $1.sequence }
    }

    var totalStrokes: Int {
        shots.count
    }

    var scoreToPar: Int {
        totalStrokes - par
    }

    var totalStrokesGained: Double {
        shots.compactMap(\.strokesGained).reduce(0, +)
    }

    var hasPinPosition: Bool {
        pinLatitude != nil && pinLongitude != nil
    }

    func strokesGained(for category: SGCategory) -> Double {
        shots
            .filter { $0.sgCategory == category }
            .compactMap(\.strokesGained)
            .reduce(0, +)
    }
}
