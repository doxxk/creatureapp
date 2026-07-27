import SwiftUI
import SwiftData
import Charts

struct StatsView: View {
    @Query(sort: \FoodEntry.timestamp, order: .reverse) private var foodEntries: [FoodEntry]
    @Query(sort: \ExerciseEntry.timestamp, order: .reverse) private var exerciseEntries: [ExerciseEntry]
    @Query private var profiles: [UserProfile]

    private var summaries: [DailySummary] {
        CreatureConditionEngine.dailySummaries(
            foodEntries: foodEntries,
            exerciseEntries: exerciseEntries,
            windowDays: 14
        ).reversed()
    }

    private var target: Double {
        guard let profile = profiles.first else { return 0 }
        return CalorieCalculator.calorieTarget(profile: profile)
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Calories (last 14 days)") {
                    Chart {
                        ForEach(summaries) { summary in
                            BarMark(
                                x: .value("Day", summary.date, unit: .day),
                                y: .value("Calories", summary.caloriesConsumed)
                            )
                        }
                        RuleMark(y: .value("Target", target))
                            .foregroundStyle(.red)
                            .lineStyle(StrokeStyle(lineWidth: 1, dash: [4]))
                    }
                    .frame(height: 200)
                }

                Section("Activity sessions per day") {
                    Chart {
                        ForEach(summaries) { summary in
                            BarMark(
                                x: .value("Day", summary.date, unit: .day),
                                y: .value("Sessions", summary.qualifyingActivitySessions)
                            )
                        }
                    }
                    .frame(height: 160)
                }
            }
            .navigationTitle("Stats")
        }
    }
}
