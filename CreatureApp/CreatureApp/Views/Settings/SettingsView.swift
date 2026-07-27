import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(StoreManager.self) private var storeManager
    @Query private var profiles: [UserProfile]
    @Query private var creatures: [Creature]

    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            Form {
                if let profile = profiles.first {
                    Section("Profile") {
                        LabeledContent("Age", value: "\(profile.age)")
                        LabeledContent("Height", value: "\(Int(profile.heightCm)) cm")
                        LabeledContent("Weight", value: "\(Int(profile.weightKg)) kg")
                        LabeledContent("Goal", value: profile.goal.displayName)
                        LabeledContent("Daily target", value: "\(Int(CalorieCalculator.calorieTarget(profile: profile))) kcal")
                    }
                }

                if let creature = creatures.first {
                    Section("Creature") {
                        TextField("Name", text: Binding(
                            get: { creature.name },
                            set: { creature.name = $0 }
                        ))
                        LabeledContent("Best toned streak", value: "\(creature.bestTonedStreakDays) days")
                    }
                }

                Section("Subscription") {
                    if storeManager.isPremium {
                        Label("Premium active", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(.green)
                    } else {
                        Button("Unlock Premium") { showPaywall = true }
                    }
                    Button("Restore purchases") {
                        Task { await storeManager.restorePurchases() }
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showPaywall) { PaywallView() }
        }
    }
}
