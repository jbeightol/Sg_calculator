import Foundation
import SwiftData

@Model
final class Shot {
    var id: UUID
    var sequence: Int
    var latitude: Double
    var longitude: Double
    var lieTypeRaw: String
    var distanceToPin: Double
    var strokesGained: Double?
    var timestamp: Date

    @Relationship(inverse: \Hole.shots)
    var hole: Hole?

    var lieType: LieType {
        get { LieType(rawValue: lieTypeRaw) ?? .fairway }
        set { lieTypeRaw = newValue.rawValue }
    }

    init(
        sequence: Int,
        latitude: Double,
        longitude: Double,
        lieType: LieType,
        distanceToPin: Double = 0
    ) {
        self.id = UUID()
        self.sequence = sequence
        self.latitude = latitude
        self.longitude = longitude
        self.lieTypeRaw = lieType.rawValue
        self.distanceToPin = distanceToPin
        self.strokesGained = nil
        self.timestamp = Date()
    }

    var sgCategory: SGCategory? {
        guard let hole = hole else { return nil }
        if lieType == .green {
            return .putting
        }
        if sequence == 1 && hole.par >= 4 {
            return .offTheTee
        }
        if distanceToPin <= 30 && lieType != .green {
            return .aroundTheGreen
        }
        return .approach
    }
}
