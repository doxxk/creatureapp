import Foundation

/// The four visible body conditions a creature can be in.
enum BodyCondition: String, Codable, CaseIterable {
    case frail
    case skinnyFat
    case toned
    case fat

    var title: String {
        switch self {
        case .frail: return "Frail"
        case .skinnyFat: return "Skinny-fat"
        case .toned: return "Toned"
        case .fat: return "Overweight"
        }
    }

    var message: String {
        switch self {
        case .frail:
            return "Not eating enough — your creature feels weak. Try adding more calories."
        case .skinnyFat:
            return "Calories look okay, but your creature needs more cardio and strength training to tone up."
        case .toned:
            return "Your creature is fit and toned. Keep it up!"
        case .fat:
            return "Consistently eating above target — dial back portions a bit."
        }
    }
}

/// Continuous simulation state driving both the creature's rendered shape
/// and its discrete `BodyCondition`.
struct BodyState {
    /// -1 (undereating) ... 0 (at target) ... 1 (overeating)
    var fatAxis: Double
    /// 0 (no qualifying activity) ... 1 (fully meeting the weekly activity target)
    var toneAxis: Double

    var condition: BodyCondition {
        if fatAxis <= -0.5 { return .frail }
        if fatAxis >= 0.5 { return .fat }
        return toneAxis >= 0.7 ? .toned : .skinnyFat
    }
}

/// Turns raw food/exercise logs into the rolling body-condition simulation.
enum CreatureConditionEngine {
    static let evaluationWindowDays = 7
    /// Minimum session length to count toward the weekly activity target.
    static let minimumQualifyingMinutes = 15

    /// Builds one `DailySummary` per day for the last `windowDays`, most recent first.
    static func dailySummaries(
        foodEntries: [FoodEntry],
        exerciseEntries: [ExerciseEntry],
        windowDays: Int = evaluationWindowDays,
        calendar: Calendar = .current,
        referenceDate: Date = .now
    ) -> [DailySummary] {
        let today = calendar.startOfDay(for: referenceDate)
        var summaries: [DailySummary] = []

        for offset in 0..<windowDays {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            let dayFood = foodEntries.filter { calendar.isDate($0.timestamp, inSameDayAs: day) }
            let dayExercise = exerciseEntries.filter { calendar.isDate($0.timestamp, inSameDayAs: day) }

            summaries.append(
                DailySummary(
                    date: day,
                    caloriesConsumed: dayFood.reduce(0) { $0 + $1.calories },
                    proteinG: dayFood.reduce(0) { $0 + $1.proteinG },
                    carbsG: dayFood.reduce(0) { $0 + $1.carbsG },
                    fatG: dayFood.reduce(0) { $0 + $1.fatG },
                    caloriesBurnedExercise: dayExercise.reduce(0) { $0 + $1.caloriesBurned },
                    qualifyingActivitySessions: dayExercise.filter { $0.durationMinutes >= minimumQualifyingMinutes }.count
                )
            )
        }
        return summaries
    }

    /// Derives the fat/tone axes from a set of daily summaries.
    ///
    /// The fat axis only averages over days that actually have food logged, so a
    /// brand-new user (or someone who forgot to log for a day) isn't mistaken for
    /// someone under-eating. The tone axis intentionally counts real zero-activity
    /// days, since skipped training is a genuine signal.
    static func bodyState(profile: UserProfile, summaries: [DailySummary]) -> BodyState {
        let loggedFoodDays = summaries.filter { $0.caloriesConsumed > 0 }

        let fatAxis: Double
        if loggedFoodDays.isEmpty {
            fatAxis = 0
        } else {
            let targetCalories = CalorieCalculator.calorieTarget(profile: profile)
            let avgCalories = loggedFoodDays.reduce(0) { $0 + $1.caloriesConsumed } / Double(loggedFoodDays.count)
            let calorieDeltaFraction = targetCalories > 0 ? (avgCalories - targetCalories) / targetCalories : 0
            fatAxis = max(-1, min(1, calorieDeltaFraction / 0.30))
        }

        let weeklyActivityTarget = Double(profile.strengthSessionsPerWeekTarget + profile.cardioSessionsPerWeekTarget)
        let totalSessions = summaries.reduce(0) { $0 + $1.qualifyingActivitySessions }
        let toneAxis = weeklyActivityTarget > 0 ? max(0, min(1, Double(totalSessions) / weeklyActivityTarget)) : 0

        return BodyState(fatAxis: fatAxis, toneAxis: toneAxis)
    }
}
