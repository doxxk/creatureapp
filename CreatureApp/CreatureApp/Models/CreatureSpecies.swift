import SwiftUI

/// All companion species. `squirrel` is the free starting creature; the rest
/// unlock as the player keeps their creature toned for consecutive days.
enum CreatureSpecies: String, Codable, CaseIterable, Identifiable {
    case squirrel
    case rabbit
    case fox
    case owl
    case wolf
    case dragon

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .squirrel: return "Squirrel"
        case .rabbit: return "Rabbit"
        case .fox: return "Fox"
        case .owl: return "Owl"
        case .wolf: return "Wolf"
        case .dragon: return "Dragon"
        }
    }

    /// Consecutive "toned" days required to unlock this species.
    var unlockRequirementDays: Int {
        switch self {
        case .squirrel: return 0
        case .rabbit: return 7
        case .fox: return 14
        case .owl: return 21
        case .wolf: return 30
        case .dragon: return 60
        }
    }

    var unlockDescription: String {
        if unlockRequirementDays == 0 {
            return "Your starting companion."
        }
        return "Keep your creature toned for \(unlockRequirementDays) days in a row to unlock."
    }

    var primaryColor: Color {
        switch self {
        case .squirrel: return Color(red: 0.62, green: 0.42, blue: 0.24)
        case .rabbit: return Color(red: 0.85, green: 0.83, blue: 0.80)
        case .fox: return Color(red: 0.86, green: 0.40, blue: 0.18)
        case .owl: return Color(red: 0.55, green: 0.47, blue: 0.36)
        case .wolf: return Color(red: 0.45, green: 0.47, blue: 0.50)
        case .dragon: return Color(red: 0.20, green: 0.55, blue: 0.45)
        }
    }

    var secondaryColor: Color {
        switch self {
        case .squirrel: return Color(red: 0.93, green: 0.87, blue: 0.76)
        case .rabbit: return Color(red: 1.0, green: 0.92, blue: 0.94)
        case .fox: return Color(red: 1.0, green: 0.97, blue: 0.93)
        case .owl: return Color(red: 0.94, green: 0.85, blue: 0.63)
        case .wolf: return Color(red: 0.85, green: 0.86, blue: 0.88)
        case .dragon: return Color(red: 0.78, green: 0.92, blue: 0.55)
        }
    }

    var earShape: AnyShape {
        switch self {
        case .squirrel, .fox, .wolf: return AnyShape(Triangle())
        case .rabbit: return AnyShape(Capsule())
        case .owl, .dragon: return AnyShape(TeardropShape())
        }
    }

    var tailShape: AnyShape {
        switch self {
        case .squirrel, .fox, .dragon: return AnyShape(TeardropShape())
        case .rabbit: return AnyShape(Circle())
        case .owl, .wolf: return AnyShape(Capsule())
        }
    }
}
