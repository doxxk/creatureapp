import Foundation
import SwiftData

enum FoodSource: String, Codable {
    case database
    case barcode
    case aiEstimate
    case custom
}

/// A single logged food item, persisted to SwiftData.
@Model
final class FoodEntry {
    var id: UUID
    var timestamp: Date
    var name: String
    var brand: String?
    var servingDescription: String
    var calories: Double
    var proteinG: Double
    var carbsG: Double
    var fatG: Double
    var fiberG: Double
    var sugarG: Double
    var sodiumMg: Double
    var sourceRawValue: String

    init(
        timestamp: Date = .now,
        name: String,
        brand: String? = nil,
        servingDescription: String,
        calories: Double,
        proteinG: Double,
        carbsG: Double,
        fatG: Double,
        fiberG: Double = 0,
        sugarG: Double = 0,
        sodiumMg: Double = 0,
        source: FoodSource = .database
    ) {
        self.id = UUID()
        self.timestamp = timestamp
        self.name = name
        self.brand = brand
        self.servingDescription = servingDescription
        self.calories = calories
        self.proteinG = proteinG
        self.carbsG = carbsG
        self.fatG = fatG
        self.fiberG = fiberG
        self.sugarG = sugarG
        self.sodiumMg = sodiumMg
        self.sourceRawValue = source.rawValue
    }

    convenience init(nutrition: NutritionInfo, source: FoodSource, timestamp: Date = .now) {
        self.init(
            timestamp: timestamp,
            name: nutrition.name,
            brand: nutrition.brand,
            servingDescription: nutrition.servingDescription,
            calories: nutrition.calories,
            proteinG: nutrition.proteinG,
            carbsG: nutrition.carbsG,
            fatG: nutrition.fatG,
            fiberG: nutrition.fiberG,
            sugarG: nutrition.sugarG,
            sodiumMg: nutrition.sodiumMg,
            source: source
        )
    }

    var source: FoodSource {
        get { FoodSource(rawValue: sourceRawValue) ?? .database }
        set { sourceRawValue = newValue.rawValue }
    }
}
