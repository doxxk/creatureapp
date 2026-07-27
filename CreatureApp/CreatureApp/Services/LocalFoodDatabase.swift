import Foundation

/// A small curated set of common foods available for free, offline, manual
/// search — no network call or subscription required. Barcode scanning and
/// AI meal estimation (see `FoodLookupService` / `AIFoodEstimationService`)
/// are the premium, always-up-to-date alternatives.
enum LocalFoodDatabase {
    static let items: [NutritionInfo] = [
        NutritionInfo(name: "Chicken breast, grilled", brand: nil, servingDescription: "100 g", calories: 165, proteinG: 31, carbsG: 0, fatG: 3.6, fiberG: 0, sugarG: 0, sodiumMg: 74, barcode: nil),
        NutritionInfo(name: "Brown rice, cooked", brand: nil, servingDescription: "1 cup (195 g)", calories: 216, proteinG: 5, carbsG: 45, fatG: 1.8, fiberG: 3.5, sugarG: 0.7, sodiumMg: 10, barcode: nil),
        NutritionInfo(name: "White rice, cooked", brand: nil, servingDescription: "1 cup (158 g)", calories: 205, proteinG: 4.3, carbsG: 44.5, fatG: 0.4, fiberG: 0.6, sugarG: 0.1, sodiumMg: 2, barcode: nil),
        NutritionInfo(name: "Broccoli, steamed", brand: nil, servingDescription: "1 cup (156 g)", calories: 55, proteinG: 3.7, carbsG: 11.2, fatG: 0.6, fiberG: 5.1, sugarG: 2.2, sodiumMg: 33, barcode: nil),
        NutritionInfo(name: "Egg, large", brand: nil, servingDescription: "1 egg", calories: 72, proteinG: 6.3, carbsG: 0.4, fatG: 4.8, fiberG: 0, sugarG: 0.2, sodiumMg: 71, barcode: nil),
        NutritionInfo(name: "Oatmeal, cooked", brand: nil, servingDescription: "1 cup (234 g)", calories: 166, proteinG: 5.9, carbsG: 28, fatG: 3.6, fiberG: 4, sugarG: 1.1, sodiumMg: 9, barcode: nil),
        NutritionInfo(name: "Banana", brand: nil, servingDescription: "1 medium", calories: 105, proteinG: 1.3, carbsG: 27, fatG: 0.4, fiberG: 3.1, sugarG: 14, sodiumMg: 1, barcode: nil),
        NutritionInfo(name: "Apple", brand: nil, servingDescription: "1 medium", calories: 95, proteinG: 0.5, carbsG: 25, fatG: 0.3, fiberG: 4.4, sugarG: 19, sodiumMg: 2, barcode: nil),
        NutritionInfo(name: "Greek yogurt, plain nonfat", brand: nil, servingDescription: "170 g", calories: 100, proteinG: 17, carbsG: 6, fatG: 0.7, fiberG: 0, sugarG: 4, sodiumMg: 61, barcode: nil),
        NutritionInfo(name: "Almonds", brand: nil, servingDescription: "1 oz (28 g)", calories: 164, proteinG: 6, carbsG: 6.1, fatG: 14.2, fiberG: 3.5, sugarG: 1.2, sodiumMg: 0, barcode: nil),
        NutritionInfo(name: "Peanut butter", brand: nil, servingDescription: "2 tbsp (32 g)", calories: 188, proteinG: 8, carbsG: 6, fatG: 16, fiberG: 2, sugarG: 3, sodiumMg: 147, barcode: nil),
        NutritionInfo(name: "Salmon, grilled", brand: nil, servingDescription: "100 g", calories: 208, proteinG: 20, carbsG: 0, fatG: 13, fiberG: 0, sugarG: 0, sodiumMg: 59, barcode: nil),
        NutritionInfo(name: "Sweet potato, baked", brand: nil, servingDescription: "1 medium (128 g)", calories: 103, proteinG: 2.3, carbsG: 24, fatG: 0.2, fiberG: 3.8, sugarG: 5.4, sodiumMg: 41, barcode: nil),
        NutritionInfo(name: "Avocado", brand: nil, servingDescription: "1/2 fruit", calories: 120, proteinG: 1.5, carbsG: 6.4, fatG: 10.5, fiberG: 5, sugarG: 0.4, sodiumMg: 5, barcode: nil),
        NutritionInfo(name: "Whole wheat bread", brand: nil, servingDescription: "1 slice", calories: 81, proteinG: 4, carbsG: 14, fatG: 1.1, fiberG: 1.9, sugarG: 1.4, sodiumMg: 144, barcode: nil),
        NutritionInfo(name: "Ground beef 90/10, cooked", brand: nil, servingDescription: "100 g", calories: 217, proteinG: 26, carbsG: 0, fatG: 12, fiberG: 0, sugarG: 0, sodiumMg: 75, barcode: nil),
        NutritionInfo(name: "Whey protein shake", brand: nil, servingDescription: "1 scoop + water", calories: 120, proteinG: 24, carbsG: 3, fatG: 1.5, fiberG: 0, sugarG: 1, sodiumMg: 130, barcode: nil),
        NutritionInfo(name: "Quinoa, cooked", brand: nil, servingDescription: "1 cup (185 g)", calories: 222, proteinG: 8.1, carbsG: 39, fatG: 3.6, fiberG: 5.2, sugarG: 1.6, sodiumMg: 13, barcode: nil),
        NutritionInfo(name: "Spinach, raw", brand: nil, servingDescription: "1 cup (30 g)", calories: 7, proteinG: 0.9, carbsG: 1.1, fatG: 0.1, fiberG: 0.7, sugarG: 0.1, sodiumMg: 24, barcode: nil),
        NutritionInfo(name: "Cottage cheese, low fat", brand: nil, servingDescription: "1 cup (226 g)", calories: 163, proteinG: 28, carbsG: 6.2, fatG: 2.3, fiberG: 0, sugarG: 6, sodiumMg: 700, barcode: nil),
        NutritionInfo(name: "Olive oil", brand: nil, servingDescription: "1 tbsp", calories: 119, proteinG: 0, carbsG: 0, fatG: 13.5, fiberG: 0, sugarG: 0, sodiumMg: 0, barcode: nil),
        NutritionInfo(name: "Tuna, canned in water", brand: nil, servingDescription: "100 g", calories: 116, proteinG: 25.5, carbsG: 0, fatG: 0.8, fiberG: 0, sugarG: 0, sodiumMg: 247, barcode: nil),
        NutritionInfo(name: "Black beans, cooked", brand: nil, servingDescription: "1 cup (172 g)", calories: 227, proteinG: 15.2, carbsG: 40.8, fatG: 0.9, fiberG: 15, sugarG: 0.6, sodiumMg: 2, barcode: nil),
        NutritionInfo(name: "Turkey breast, roasted", brand: nil, servingDescription: "100 g", calories: 135, proteinG: 25, carbsG: 0, fatG: 2.7, fiberG: 0, sugarG: 0, sodiumMg: 45, barcode: nil),
        NutritionInfo(name: "Protein bar", brand: nil, servingDescription: "1 bar (60 g)", calories: 220, proteinG: 20, carbsG: 24, fatG: 7, fiberG: 9, sugarG: 4, sodiumMg: 200, barcode: nil),
        NutritionInfo(name: "Milk, 2%", brand: nil, servingDescription: "1 cup (244 g)", calories: 122, proteinG: 8.1, carbsG: 11.7, fatG: 4.8, fiberG: 0, sugarG: 12.3, sodiumMg: 115, barcode: nil),
        NutritionInfo(name: "Pasta, cooked", brand: nil, servingDescription: "1 cup (140 g)", calories: 221, proteinG: 8.1, carbsG: 43.2, fatG: 1.3, fiberG: 2.5, sugarG: 0.8, sodiumMg: 1, barcode: nil),
        NutritionInfo(name: "Blueberries", brand: nil, servingDescription: "1 cup (148 g)", calories: 84, proteinG: 1.1, carbsG: 21.4, fatG: 0.5, fiberG: 3.6, sugarG: 14.7, sodiumMg: 1, barcode: nil)
    ]

    static func search(_ query: String) -> [NutritionInfo] {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return items }
        return items.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }
}
