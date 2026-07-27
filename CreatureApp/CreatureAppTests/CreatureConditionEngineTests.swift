import XCTest
@testable import CreatureApp

final class CreatureConditionEngineTests: XCTestCase {
    private let calendar = Calendar.current

    private func makeProfile() -> UserProfile {
        UserProfile(
            sex: .male, age: 30, heightCm: 170, weightKg: 70,
            activityLevel: .sedentary, goal: .maintain,
            strengthSessionsPerWeekTarget: 3, cardioSessionsPerWeekTarget: 2
        )
    }

    private func day(offset: Int, from referenceDate: Date) -> Date {
        calendar.date(byAdding: .day, value: -offset, to: calendar.startOfDay(for: referenceDate))!
    }

    func testDailySummariesGroupEntriesByDay() {
        let today = Date()
        let food = FoodEntry(timestamp: day(offset: 0, from: today), name: "Test", servingDescription: "1", calories: 500, proteinG: 30, carbsG: 40, fatG: 10)
        let exercise = ExerciseEntry(timestamp: day(offset: 0, from: today), type: .strength, intensity: .moderate, durationMinutes: 30)

        let summaries = CreatureConditionEngine.dailySummaries(
            foodEntries: [food],
            exerciseEntries: [exercise],
            windowDays: 3,
            calendar: calendar,
            referenceDate: today
        )

        XCTAssertEqual(summaries.count, 3)
        XCTAssertEqual(summaries[0].caloriesConsumed, 500)
        XCTAssertEqual(summaries[0].qualifyingActivitySessions, 1)
        XCTAssertEqual(summaries[1].caloriesConsumed, 0)
    }

    func testBodyStateWithNoLoggingIsNeutral() {
        let profile = makeProfile()
        let summaries = CreatureConditionEngine.dailySummaries(foodEntries: [], exerciseEntries: [])
        let state = CreatureConditionEngine.bodyState(profile: profile, summaries: summaries)

        XCTAssertEqual(state.fatAxis, 0)
        XCTAssertEqual(state.toneAxis, 0)
        XCTAssertEqual(state.condition, .skinnyFat)
    }

    func testOvereatingProducesFatCondition() {
        let profile = makeProfile()
        let target = CalorieCalculator.calorieTarget(profile: profile)
        let today = Date()

        let foodEntries = (0..<7).map { offset in
            FoodEntry(timestamp: day(offset: offset, from: today), name: "Overfeed", servingDescription: "1", calories: target * 1.5, proteinG: 0, carbsG: 0, fatG: 0)
        }

        let summaries = CreatureConditionEngine.dailySummaries(foodEntries: foodEntries, exerciseEntries: [], referenceDate: today)
        let state = CreatureConditionEngine.bodyState(profile: profile, summaries: summaries)

        XCTAssertEqual(state.condition, .fat)
    }

    func testUndereatingProducesFrailCondition() {
        let profile = makeProfile()
        let target = CalorieCalculator.calorieTarget(profile: profile)
        let today = Date()

        let foodEntries = (0..<7).map { offset in
            FoodEntry(timestamp: day(offset: offset, from: today), name: "Underfeed", servingDescription: "1", calories: target * 0.5, proteinG: 0, carbsG: 0, fatG: 0)
        }

        let summaries = CreatureConditionEngine.dailySummaries(foodEntries: foodEntries, exerciseEntries: [], referenceDate: today)
        let state = CreatureConditionEngine.bodyState(profile: profile, summaries: summaries)

        XCTAssertEqual(state.condition, .frail)
    }

    func testAdequateCaloriesWithoutExerciseProducesSkinnyFat() {
        let profile = makeProfile()
        let target = CalorieCalculator.calorieTarget(profile: profile)
        let today = Date()

        let foodEntries = (0..<7).map { offset in
            FoodEntry(timestamp: day(offset: offset, from: today), name: "Maintenance", servingDescription: "1", calories: target, proteinG: 0, carbsG: 0, fatG: 0)
        }

        let summaries = CreatureConditionEngine.dailySummaries(foodEntries: foodEntries, exerciseEntries: [], referenceDate: today)
        let state = CreatureConditionEngine.bodyState(profile: profile, summaries: summaries)

        XCTAssertEqual(state.condition, .skinnyFat)
    }

    func testAdequateCaloriesWithConsistentTrainingProducesToned() {
        let profile = makeProfile()
        let target = CalorieCalculator.calorieTarget(profile: profile)
        let today = Date()

        let foodEntries = (0..<7).map { offset in
            FoodEntry(timestamp: day(offset: offset, from: today), name: "Maintenance", servingDescription: "1", calories: target, proteinG: 0, carbsG: 0, fatG: 0)
        }
        let exerciseEntries = (0..<5).map { offset in
            ExerciseEntry(timestamp: day(offset: offset, from: today), type: .strength, intensity: .moderate, durationMinutes: 30)
        }

        let summaries = CreatureConditionEngine.dailySummaries(foodEntries: foodEntries, exerciseEntries: exerciseEntries, referenceDate: today)
        let state = CreatureConditionEngine.bodyState(profile: profile, summaries: summaries)

        XCTAssertEqual(state.condition, .toned)
    }
}
