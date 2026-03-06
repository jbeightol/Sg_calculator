import CoreLocation
import Foundation

enum DistanceCalculator {
    /// Calculate distance between two coordinates in yards
    static func distanceInYards(
        from: CLLocationCoordinate2D,
        to: CLLocationCoordinate2D
    ) -> Double {
        let fromLocation = CLLocation(latitude: from.latitude, longitude: from.longitude)
        let toLocation = CLLocation(latitude: to.latitude, longitude: to.longitude)
        let meters = fromLocation.distance(from: toLocation)
        return meters * 1.09361 // meters to yards
    }

    /// Calculate distance between two coordinates in feet
    static func distanceInFeet(
        from: CLLocationCoordinate2D,
        to: CLLocationCoordinate2D
    ) -> Double {
        return distanceInYards(from: from, to: to) * 3.0
    }

    /// Get the appropriate distance unit value based on lie type
    /// Returns yards for off-green, feet for on-green
    static func distance(
        from: CLLocationCoordinate2D,
        to: CLLocationCoordinate2D,
        lieType: LieType
    ) -> Double {
        if lieType == .green {
            return distanceInFeet(from: from, to: to)
        }
        return distanceInYards(from: from, to: to)
    }
}
