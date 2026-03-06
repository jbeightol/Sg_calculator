import Foundation

enum LieType: String, Codable, CaseIterable, Identifiable {
    case tee
    case fairway
    case rough
    case sand
    case recovery
    case green

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .tee: return "Tee"
        case .fairway: return "Fairway"
        case .rough: return "Rough"
        case .sand: return "Sand"
        case .recovery: return "Recovery"
        case .green: return "Green"
        }
    }

    var icon: String {
        switch self {
        case .tee: return "figure.golf"
        case .fairway: return "leaf.fill"
        case .rough: return "leaf"
        case .sand: return "sun.dust.fill"
        case .recovery: return "tree.fill"
        case .green: return "flag.fill"
        }
    }

    var isOnGreen: Bool {
        self == .green
    }
}

enum SGCategory: String, CaseIterable, Identifiable {
    case offTheTee = "Off the Tee"
    case approach = "Approach"
    case aroundTheGreen = "Around the Green"
    case putting = "Putting"

    var id: String { rawValue }

    var color: String {
        switch self {
        case .offTheTee: return "blue"
        case .approach: return "green"
        case .aroundTheGreen: return "orange"
        case .putting: return "red"
        }
    }
}
