import Foundation
import SwiftData

@Model
final class Round {
    var id: UUID
    var date: Date
    var courseName: String
    var isComplete: Bool

    @Relationship(deleteRule: .cascade)
    var holes: [Hole]

    init(courseName: String) {
        self.id = UUID()
        self.date = Date()
        self.courseName = courseName
        self.isComplete = false
        self.holes = (1...18).map { Hole(number: $0) }
    }

    var sortedHoles: [Hole] {
        holes.sorted { $0.number < $1.number }
    }

    var totalStrokes: Int {
        holes.reduce(0) { $0 + $1.totalStrokes }
    }

    var totalPar: Int {
        holes.reduce(0) { $0 + $1.par }
    }

    var scoreToPar: Int {
        totalStrokes - totalPar
    }

    var holesPlayed: Int {
        holes.filter { !$0.shots.isEmpty }.count
    }

    var totalStrokesGained: Double {
        holes.reduce(0) { $0 + $1.totalStrokesGained }
    }

    func strokesGained(for category: SGCategory) -> Double {
        holes.reduce(0) { $0 + $1.strokesGained(for: category) }
    }

    var scoreToParString: String {
        let score = scoreToPar
        if score == 0 { return "E" }
        return score > 0 ? "+\(score)" : "\(score)"
    }
}
