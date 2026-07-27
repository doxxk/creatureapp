import Foundation

/// Lightweight nutrition payload produced by the local database, barcode
/// lookup, or AI estimate — before it is turned into a persisted `FoodEntry`.
struct NutritionInfo: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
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
    var barcode: String?
}
