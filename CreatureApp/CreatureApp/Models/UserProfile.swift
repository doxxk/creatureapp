import Foundation
import SwiftData

enum BiologicalSex: String, Codable, CaseIterable, Identifiable {
    case male, female
    var id: String { rawValue }
    var displayName: String { rawValue.capitalized }
}

enum ActivityLevel: String, Codable, CaseIterable, Identifiable {
    case sedentary, light, moderate, active, veryActive

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .sedentary: return "Sedentary (little to no exercise)"
        case .light: return "Lightly active (1-3 days/week)"
        case .moderate: return "Moderately active (3-5 days/week)"
        case .active: return "Active (6-7 days/week)"
        case .veryActive: return "Very active (physical job or 2x/day)"
        }
    }

    /// Multiplier applied to BMR to estimate total daily energy expenditure.
    var multiplier: Double {
        switch self {
        case .sedentary: return 1.2
        case .light: return 1.375
        case .moderate: return 1.55
        case .active: return 1.725
        case .veryActive: return 1.9
        }
    }
}

enum FitnessGoal: String, Codable, CaseIterable, Identifiable {
    case lose, maintain, gain

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .lose: return "Lose fat"
        case .maintain: return "Maintain & tone"
        case .gain: return "Build muscle"
        }
    }

    /// Fractional adjustment applied to TDEE to produce the daily calorie target.
    var calorieAdjustmentFraction: Double {
        switch self {
        case .lose: return -0.20
        case .maintain: return 0.0
        case .gain: return 0.12
        }
    }
}

/// The player's biometric and goal data, used to compute calorie/macro targets
/// and drive the creature's condition engine.
@Model
final class UserProfile {
    var id: UUID
    var sexRawValue: String
    var age: Int
    var heightCm: Double
    var weightKg: Double
    var activityLevelRawValue: String
    var goalRawValue: String
    var strengthSessionsPerWeekTarget: Int
    var cardioSessionsPerWeekTarget: Int
    var isOnboarded: Bool
    var isPremium: Bool

    init(
        sex: BiologicalSex = .male,
        age: Int = 25,
        heightCm: Double = 175,
        weightKg: Double = 75,
        activityLevel: ActivityLevel = .moderate,
        goal: FitnessGoal = .maintain,
        strengthSessionsPerWeekTarget: Int = 3,
        cardioSessionsPerWeekTarget: Int = 2
    ) {
        self.id = UUID()
        self.sexRawValue = sex.rawValue
        self.age = age
        self.heightCm = heightCm
        self.weightKg = weightKg
        self.activityLevelRawValue = activityLevel.rawValue
        self.goalRawValue = goal.rawValue
        self.strengthSessionsPerWeekTarget = strengthSessionsPerWeekTarget
        self.cardioSessionsPerWeekTarget = cardioSessionsPerWeekTarget
        self.isOnboarded = false
        self.isPremium = false
    }

    var sex: BiologicalSex {
        get { BiologicalSex(rawValue: sexRawValue) ?? .male }
        set { sexRawValue = newValue.rawValue }
    }

    var activityLevel: ActivityLevel {
        get { ActivityLevel(rawValue: activityLevelRawValue) ?? .moderate }
        set { activityLevelRawValue = newValue.rawValue }
    }

    var goal: FitnessGoal {
        get { FitnessGoal(rawValue: goalRawValue) ?? .maintain }
        set { goalRawValue = newValue.rawValue }
    }
}
