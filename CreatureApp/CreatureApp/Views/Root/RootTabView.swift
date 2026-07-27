import SwiftUI
import SwiftData

struct RootTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var creatures: [Creature]
    @Query private var profiles: [UserProfile]

    var body: some View {
        Group {
            if let profile = profiles.first, profile.isOnboarded {
                TabView {
                    CreatureHomeView()
                        .tabItem { Label("Creature", systemImage: "pawprint.fill") }

                    FoodLogView()
                        .tabItem { Label("Log", systemImage: "fork.knife") }

                    StatsView()
                        .tabItem { Label("Stats", systemImage: "chart.bar.fill") }

                    CreatureCollectionView()
                        .tabItem { Label("Creatures", systemImage: "star.circle.fill") }

                    SettingsView()
                        .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                }
            } else {
                OnboardingView()
            }
        }
        .task { ensureCreatureExists() }
    }

    private func ensureCreatureExists() {
        if creatures.isEmpty {
            modelContext.insert(Creature())
        }
    }
}
