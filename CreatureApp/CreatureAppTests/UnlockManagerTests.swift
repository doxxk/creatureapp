import XCTest
@testable import CreatureApp

final class UnlockManagerTests: XCTestCase {
    private let calendar = Calendar.current

    func testStreakIncrementsOnConsecutiveTonedDays() {
        let creature = Creature()
        let startOfToday = calendar.startOfDay(for: Date())

        for offset in 0..<7 {
            let day = calendar.date(byAdding: .day, value: offset, to: startOfToday)!
            UnlockManager.updateStreakAndUnlocks(creature: creature, todayCondition: .toned, date: day, calendar: calendar)
        }

        XCTAssertEqual(creature.tonedStreakDays, 7)
        XCTAssertEqual(creature.bestTonedStreakDays, 7)
        XCTAssertTrue(creature.isUnlocked(.rabbit))
        XCTAssertFalse(creature.isUnlocked(.fox))
    }

    func testStreakResetsOnNonTonedDay() {
        let creature = Creature()
        let startOfToday = calendar.startOfDay(for: Date())

        UnlockManager.updateStreakAndUnlocks(creature: creature, todayCondition: .toned, date: startOfToday, calendar: calendar)
        let nextDay = calendar.date(byAdding: .day, value: 1, to: startOfToday)!
        UnlockManager.updateStreakAndUnlocks(creature: creature, todayCondition: .fat, date: nextDay, calendar: calendar)

        XCTAssertEqual(creature.tonedStreakDays, 0)
        XCTAssertEqual(creature.bestTonedStreakDays, 1)
    }

    func testSameDayEvaluationIsIdempotent() {
        let creature = Creature()
        let today = Date()

        UnlockManager.updateStreakAndUnlocks(creature: creature, todayCondition: .toned, date: today, calendar: calendar)
        UnlockManager.updateStreakAndUnlocks(creature: creature, todayCondition: .toned, date: today, calendar: calendar)
        UnlockManager.updateStreakAndUnlocks(creature: creature, todayCondition: .toned, date: today, calendar: calendar)

        XCTAssertEqual(creature.tonedStreakDays, 1)
    }

    func testSquirrelIsUnlockedByDefault() {
        let creature = Creature()
        XCTAssertTrue(creature.isUnlocked(.squirrel))
        XCTAssertEqual(creature.unlockedSpecies, [.squirrel])
    }
}
