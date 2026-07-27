import Foundation

/// Updates a creature's toned streak once per calendar day and unlocks new
/// species as streak thresholds are crossed.
enum UnlockManager {
    static func updateStreakAndUnlocks(
        creature: Creature,
        todayCondition: BodyCondition,
        date: Date,
        calendar: Calendar = .current
    ) {
        if let lastEvaluated = creature.lastEvaluatedDate, calendar.isDate(lastEvaluated, inSameDayAs: date) {
            return
        }

        if todayCondition == .toned {
            creature.tonedStreakDays += 1
        } else {
            creature.tonedStreakDays = 0
        }
        creature.bestTonedStreakDays = max(creature.bestTonedStreakDays, creature.tonedStreakDays)
        creature.lastEvaluatedDate = date

        for species in CreatureSpecies.allCases where creature.tonedStreakDays >= species.unlockRequirementDays {
            creature.unlock(species)
        }
    }
}
