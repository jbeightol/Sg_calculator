import CoreLocation
import Foundation

enum StrokesGainedCalculator {

    /// Calculate strokes gained for all shots in a hole.
    /// Must be called after all shots are recorded and the hole is complete.
    static func calculate(hole: Hole) {
        let shots = hole.sortedShots
        guard !shots.isEmpty, hole.hasPinPosition else { return }

        let pinCoord = CLLocationCoordinate2D(
            latitude: hole.pinLatitude!,
            longitude: hole.pinLongitude!
        )

        for (index, shot) in shots.enumerated() {
            let shotCoord = CLLocationCoordinate2D(
                latitude: shot.latitude,
                longitude: shot.longitude
            )

            // Distance from this shot's position to the pin
            let distanceBefore = DistanceCalculator.distance(
                from: shotCoord,
                to: pinCoord,
                lieType: shot.lieType
            )
            shot.distanceToPin = distanceBefore

            // Expected strokes from current position
            let expectedBefore = BaselineData.expectedStrokes(
                lieType: shot.lieType,
                distance: distanceBefore
            )

            // Expected strokes from next position (or holed out if last shot)
            let expectedAfter: Double
            if index < shots.count - 1 {
                let nextShot = shots[index + 1]
                let nextCoord = CLLocationCoordinate2D(
                    latitude: nextShot.latitude,
                    longitude: nextShot.longitude
                )
                let distanceAfter = DistanceCalculator.distance(
                    from: nextCoord,
                    to: pinCoord,
                    lieType: nextShot.lieType
                )
                expectedAfter = BaselineData.expectedStrokes(
                    lieType: nextShot.lieType,
                    distance: distanceAfter
                )
            } else {
                // Last shot — the ball was holed
                expectedAfter = BaselineData.holedOut
            }

            // SG = Expected(before) - Expected(after) - 1
            shot.strokesGained = expectedBefore - expectedAfter - 1.0
        }
    }

    /// Calculate strokes gained for all holes in a round
    static func calculate(round: Round) {
        for hole in round.holes {
            calculate(hole: hole)
        }
    }

    /// Get aggregate strokes gained by category for a round
    static func categoryBreakdown(round: Round) -> [SGCategory: Double] {
        var result: [SGCategory: Double] = [:]
        for category in SGCategory.allCases {
            result[category] = round.strokesGained(for: category)
        }
        return result
    }

    /// Get aggregate strokes gained by category for a single hole
    static func categoryBreakdown(hole: Hole) -> [SGCategory: Double] {
        var result: [SGCategory: Double] = [:]
        for category in SGCategory.allCases {
            result[category] = hole.strokesGained(for: category)
        }
        return result
    }
}
