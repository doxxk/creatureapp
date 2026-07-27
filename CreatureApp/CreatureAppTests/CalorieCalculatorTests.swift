import XCTest
@testable import CreatureApp

final class CalorieCalculatorTests: XCTestCase {
    func testBMRMaleMatchesMifflinStJeor() {
        let profile = UserProfile(
            sex: .male, age: 30, heightCm: 180, weightKg: 80,
            activityLevel: .sedentary, goal: .maintain
        )
        // 10*80 + 6.25*180 - 5*30 + 5 = 800 + 1125 - 150 + 5 = 1780
        XCTAssertEqual(CalorieCalculator.bmr(profile: profile), 1780, accuracy: 0.001)
    }

    func testBMRFemaleMatchesMifflinStJeor() {
        let profile = UserProfile(
            sex: .female, age: 30, heightCm: 165, weightKg: 60,
            activityLevel: .sedentary, goal: .maintain
        )
        // 10*60 + 6.25*165 - 5*30 - 161 = 600 + 1031.25 - 150 - 161 = 1320.25
        XCTAssertEqual(CalorieCalculator.bmr(profile: profile), 1320.25, accuracy: 0.001)
    }

    func testTDEEAppliesActivityMultiplier() {
        let profile = UserProfile(
            sex: .male, age: 25, heightCm: 175, weightKg: 75,
            activityLevel: .active, goal: .maintain
        )
        let expectedBMR = CalorieCalculator.bmr(profile: profile)
        XCTAssertEqual(CalorieCalculator.tdee(profile: profile), expectedBMR * 1.725, accuracy: 0.001)
    }

    func testCalorieTargetLoseIsBelowMaintenance() {
        let profile = UserProfile(activityLevel: .moderate, goal: .lose)
        let maintain = UserProfile(activityLevel: .moderate, goal: .maintain)
        XCTAssertLessThan(CalorieCalculator.calorieTarget(profile: profile), CalorieCalculator.calorieTarget(profile: maintain))
    }

    func testCalorieTargetGainIsAboveMaintenance() {
        let profile = UserProfile(activityLevel: .moderate, goal: .gain)
        let maintain = UserProfile(activityLevel: .moderate, goal: .maintain)
        XCTAssertGreaterThan(CalorieCalculator.calorieTarget(profile: profile), CalorieCalculator.calorieTarget(profile: maintain))
    }

    func testMacroTargetsSumApproximatelyToCalorieTarget() {
        let profile = UserProfile(sex: .male, age: 28, heightCm: 178, weightKg: 82, activityLevel: .active, goal: .maintain)
        let macros = CalorieCalculator.macroTargets(profile: profile)
        let macroCalories = macros.proteinG * 4 + macros.carbsG * 4 + macros.fatG * 9
        XCTAssertEqual(macroCalories, CalorieCalculator.calorieTarget(profile: profile), accuracy: 1.0)
    }
}
