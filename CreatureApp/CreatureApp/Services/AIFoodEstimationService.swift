import Foundation

/// Estimates nutrition facts from a free-text meal description (e.g.
/// "grilled chicken breast with rice and broccoli"). This backs the premium
/// "Describe meal (AI)" feature.
protocol AIFoodEstimationServicing {
    func estimateNutrition(description: String) async throws -> NutritionInfo
}

enum AIEstimationError: Error {
    case network
    case invalidResponse
}

/// Calls your own backend proxy (see `AppConfig.aiNutritionEndpoint`), which in
/// turn calls an LLM such as Claude to produce the estimate. The backend is
/// expected to return JSON decodable as `NutritionInfo`.
final class ClaudeFoodEstimationService: AIFoodEstimationServicing {
    private let endpoint: URL

    init(endpoint: URL = AppConfig.aiNutritionEndpoint) {
        self.endpoint = endpoint
    }

    func estimateNutrition(description: String) async throws -> NutritionInfo {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(["description": description])

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw AIEstimationError.network
        }
        return try JSONDecoder().decode(NutritionInfo.self, from: data)
    }
}

/// Offline fallback so the AI meal estimation flow is fully demoable without a
/// backend configured. Swap this for `ClaudeFoodEstimationService` once you've
/// stood up a proxy per `AppConfig`'s documentation.
final class MockAIFoodEstimationService: AIFoodEstimationServicing {
    func estimateNutrition(description: String) async throws -> NutritionInfo {
        try await Task.sleep(nanoseconds: 600_000_000)

        let lowered = description.lowercased()
        if let match = LocalFoodDatabase.items.first(where: { lowered.contains($0.name.lowercased()) }) {
            return match
        }

        return NutritionInfo(
            name: description.capitalized,
            brand: nil,
            servingDescription: "1 serving (estimated)",
            calories: 350,
            proteinG: 20,
            carbsG: 35,
            fatG: 12,
            fiberG: 4,
            sugarG: 6,
            sodiumMg: 480,
            barcode: nil
        )
    }
}
