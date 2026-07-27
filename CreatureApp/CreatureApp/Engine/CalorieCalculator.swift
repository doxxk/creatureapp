import Foundation

/// Computes calorie and macro targets from a user's profile.
enum CalorieCalculator {
    /// Mifflin-St Jeor equation.
    static func bmr(profile: UserProfile) -> Double {
        let base = 10 * profile.weightKg + 6.25 * profile.heightCm - 5 * Double(profile.age)
        switch profile.sex {
        case .male: return base + 5
        case .female: return base - 161
        }
    }

    /// Total daily energy expenditure: BMR scaled by activity level.
    static func tdee(profile: UserProfile) -> Double {
        bmr(profile: profile) * profile.activityLevel.multiplier
    }

    /// Daily calorie target after applying the user's goal adjustment.
    static func calorieTarget(profile: UserProfile) -> Double {
        tdee(profile: profile) * (1 + profile.goal.calorieAdjustmentFraction)
    }

    struct MacroTargets {
        var proteinG: Double
        var carbsG: Double
        var fatG: Double
    }

    /// Splits the calorie target into protein/carb/fat grams.
    /// Protein is weight-based (1.8 g/kg), fat is 28% of calories, carbs fill the remainder.
    static func macroTargets(profile: UserProfile) -> MacroTargets {
        let calories = calorieTarget(profile: profile)
        let proteinG = profile.weightKg * 1.8
        let proteinCalories = proteinG * 4
        let fatCalories = calories * 0.28
        let fatG = fatCalories / 9
        let remainingCalories = max(0, calories - proteinCalories - fatCalories)
        let carbsG = remainingCalories / 4
        return MacroTargets(proteinG: proteinG, carbsG: carbsG, fatG: fatG)
    }
}
