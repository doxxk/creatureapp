import Foundation

/// Looks up nutrition facts for a scanned barcode using the free, public
/// Open Food Facts API (no API key required). This is the premium
/// "scan barcode" feature's data source.
enum FoodLookupService {
    enum LookupError: Error {
        case notFound
        case network
    }

    static func lookup(barcode: String) async throws -> NutritionInfo {
        guard let url = URL(
            string: "https://world.openfoodfacts.org/api/v2/product/\(barcode).json?fields=product_name,brands,serving_size,nutriments"
        ) else {
            throw LookupError.network
        }

        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw LookupError.network
        }

        let decoded = try JSONDecoder().decode(OpenFoodFactsResponse.self, from: data)
        guard decoded.status == 1, let product = decoded.product else {
            throw LookupError.notFound
        }
        return product.toNutritionInfo(barcode: barcode)
    }
}

private struct OpenFoodFactsResponse: Decodable {
    let status: Int
    let product: OFFProduct?
}

private struct OFFProduct: Decodable {
    let product_name: String?
    let brands: String?
    let serving_size: String?
    let nutriments: OFFNutriments?

    func toNutritionInfo(barcode: String) -> NutritionInfo {
        let name = product_name?.isEmpty == false ? product_name! : "Unknown item"
        return NutritionInfo(
            name: name,
            brand: brands,
            // Open Food Facts nutriments are per 100 g unless a serving size is given.
            servingDescription: serving_size ?? "per 100 g",
            calories: nutriments?.energyKcal100g ?? 0,
            proteinG: nutriments?.proteins100g ?? 0,
            carbsG: nutriments?.carbohydrates100g ?? 0,
            fatG: nutriments?.fat100g ?? 0,
            fiberG: nutriments?.fiber100g ?? 0,
            sugarG: nutriments?.sugars100g ?? 0,
            sodiumMg: (nutriments?.sodium100g ?? 0) * 1000,
            barcode: barcode
        )
    }
}

private struct OFFNutriments: Decodable {
    let energyKcal100g: Double?
    let proteins100g: Double?
    let carbohydrates100g: Double?
    let fat100g: Double?
    let fiber100g: Double?
    let sugars100g: Double?
    let sodium100g: Double?

    enum CodingKeys: String, CodingKey {
        case energyKcal100g = "energy-kcal_100g"
        case proteins100g = "proteins_100g"
        case carbohydrates100g = "carbohydrates_100g"
        case fat100g = "fat_100g"
        case fiber100g = "fiber_100g"
        case sugars100g = "sugars_100g"
        case sodium100g = "sodium_100g"
    }
}
