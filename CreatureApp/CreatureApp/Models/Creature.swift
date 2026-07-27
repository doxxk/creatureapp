import Foundation
import SwiftData

/// The player's persistent companion: its species, unlock progress, and streak.
@Model
final class Creature {
    var id: UUID
    var name: String
    var selectedSpeciesRawValue: String
    var unlockedSpeciesRawValues: [String]
    var tonedStreakDays: Int
    var bestTonedStreakDays: Int
    var lastEvaluatedDate: Date?
    var createdAt: Date

    init(name: String = "Bud", species: CreatureSpecies = .squirrel) {
        self.id = UUID()
        self.name = name
        self.selectedSpeciesRawValue = species.rawValue
        self.unlockedSpeciesRawValues = [species.rawValue]
        self.tonedStreakDays = 0
        self.bestTonedStreakDays = 0
        self.lastEvaluatedDate = nil
        self.createdAt = .now
    }

    var species: CreatureSpecies {
        get { CreatureSpecies(rawValue: selectedSpeciesRawValue) ?? .squirrel }
        set { selectedSpeciesRawValue = newValue.rawValue }
    }

    var unlockedSpecies: [CreatureSpecies] {
        unlockedSpeciesRawValues.compactMap(CreatureSpecies.init(rawValue:))
    }

    func unlock(_ species: CreatureSpecies) {
        if !unlockedSpeciesRawValues.contains(species.rawValue) {
            unlockedSpeciesRawValues.append(species.rawValue)
        }
    }

    func isUnlocked(_ species: CreatureSpecies) -> Bool {
        unlockedSpeciesRawValues.contains(species.rawValue)
    }
}
