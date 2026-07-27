import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]

    @State private var sex: BiologicalSex = .male
    @State private var age: Int = 25
    @State private var heightCm: Double = 175
    @State private var weightKg: Double = 75
    @State private var activityLevel: ActivityLevel = .moderate
    @State private var goal: FitnessGoal = .maintain
    @State private var strengthTarget: Int = 3
    @State private var cardioTarget: Int = 2

    var body: some View {
        NavigationStack {
            Form {
                Section("About you") {
                    Picker("Biological sex", selection: $sex) {
                        ForEach(BiologicalSex.allCases) { Text($0.displayName).tag($0) }
                    }
                    Stepper("Age: \(age)", value: $age, in: 13...90)
                    Stepper("Height: \(Int(heightCm)) cm", value: $heightCm, in: 120...220, step: 1)
                    Stepper("Weight: \(Int(weightKg)) kg", value: $weightKg, in: 30...200, step: 1)
                }

                Section("Activity") {
                    Picker("Activity level", selection: $activityLevel) {
                        ForEach(ActivityLevel.allCases) { Text($0.displayName).tag($0) }
                    }
                    Stepper("Strength sessions/week goal: \(strengthTarget)", value: $strengthTarget, in: 0...7)
                    Stepper("Cardio sessions/week goal: \(cardioTarget)", value: $cardioTarget, in: 0...7)
                }

                Section("Goal") {
                    Picker("Goal", selection: $goal) {
                        ForEach(FitnessGoal.allCases) { Text($0.displayName).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    Button("Start raising your squirrel") {
                        saveProfile()
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("Welcome")
        }
    }

    private func saveProfile() {
        let profile = profiles.first ?? UserProfile()
        profile.sex = sex
        profile.age = age
        profile.heightCm = heightCm
        profile.weightKg = weightKg
        profile.activityLevel = activityLevel
        profile.goal = goal
        profile.strengthSessionsPerWeekTarget = strengthTarget
        profile.cardioSessionsPerWeekTarget = cardioTarget
        profile.isOnboarded = true
        if profiles.isEmpty {
            modelContext.insert(profile)
        }
    }
}
