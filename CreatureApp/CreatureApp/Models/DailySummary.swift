import Foundation

/// Aggregated food + exercise totals for a single calendar day, computed
/// on the fly by `CreatureConditionEngine` — never persisted directly.
struct DailySummary: Identifiable {
    var id: Date { date }
    var date: Date
    var caloriesConsumed: Double
    var proteinG: Double
    var carbsG: Double
    var fatG: Double
    var caloriesBurnedExercise: Double
    var qualifyingActivitySessions: Int
}
