import SwiftUI
import SwiftData

struct CreatureHomeView: View {
    @Query private var creatures: [Creature]
    @Query private var profiles: [UserProfile]
    @Query(sort: \FoodEntry.timestamp, order: .reverse) private var foodEntries: [FoodEntry]
    @Query(sort: \ExerciseEntry.timestamp, order: .reverse) private var exerciseEntries: [ExerciseEntry]

    private var creature: Creature? { creatures.first }
    private var profile: UserProfile? { profiles.first }

    private var summaries: [DailySummary] {
        CreatureConditionEngine.dailySummaries(foodEntries: foodEntries, exerciseEntries: exerciseEntries)
    }

    private var bodyState: BodyState {
        guard let profile else { return BodyState(fatAxis: 0, toneAxis: 0) }
        return CreatureConditionEngine.bodyState(profile: profile, summaries: summaries)
    }

    private var todaySummary: DailySummary? { summaries.first }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    if let creature {
                        CreatureView(species: creature.species, bodyState: bodyState)
                            .frame(height: 240)
                            .padding(.top, 8)

                        VStack(spacing: 4) {
                            Text(creature.name)
                                .font(.title2.bold())
                            Text(bodyState.condition.title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(colorForCondition(bodyState.condition))
                            Text(bodyState.condition.message)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }

                        HStack(spacing: 6) {
                            Image(systemName: "flame.fill").foregroundStyle(.orange)
                            Text("\(creature.tonedStreakDays)-day toned streak")
                                .font(.footnote.weight(.medium))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.orange.opacity(0.12), in: Capsule())
                    }

                    if let profile, let todaySummary {
                        todayCard(profile: profile, summary: todaySummary)
                    }
                }
                .padding()
            }
            .navigationTitle("Your Creature")
            .task { evaluateToday() }
            .onChange(of: foodEntries.count) { evaluateToday() }
            .onChange(of: exerciseEntries.count) { evaluateToday() }
        }
    }

    @ViewBuilder
    private func todayCard(profile: UserProfile, summary: DailySummary) -> some View {
        let target = CalorieCalculator.calorieTarget(profile: profile)
        let activityTarget = max(1, profile.strengthSessionsPerWeekTarget + profile.cardioSessionsPerWeekTarget)

        VStack(spacing: 16) {
            Text("Today")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 20) {
                StatRingView(
                    progress: target > 0 ? summary.caloriesConsumed / target : 0,
                    label: "Calories",
                    valueText: "\(Int(summary.caloriesConsumed))",
                    tint: .green
                )
                StatRingView(
                    progress: Double(summary.qualifyingActivitySessions) / Double(activityTarget),
                    label: "Weekly activity",
                    valueText: "\(summary.qualifyingActivitySessions)",
                    tint: .blue
                )
            }

            Text("Target: \(Int(target)) kcal")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }

    private func colorForCondition(_ condition: BodyCondition) -> Color {
        switch condition {
        case .frail: return .yellow
        case .skinnyFat: return .gray
        case .toned: return .green
        case .fat: return .orange
        }
    }

    private func evaluateToday() {
        guard let creature, let profile else { return }
        let condition = CreatureConditionEngine.bodyState(profile: profile, summaries: summaries).condition
        UnlockManager.updateStreakAndUnlocks(creature: creature, todayCondition: condition, date: .now)
    }
}
