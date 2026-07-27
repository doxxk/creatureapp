import SwiftData

/// Central SwiftData container for the app's model schema.
enum PersistenceController {
    static let shared: ModelContainer = {
        let schema = Schema([
            Creature.self,
            UserProfile.self,
            FoodEntry.self,
            ExerciseEntry.self
        ])
        let configuration = ModelConfiguration(schema: schema)
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()
}
