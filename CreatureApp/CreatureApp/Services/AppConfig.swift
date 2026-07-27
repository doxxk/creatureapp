import Foundation

/// App-wide configuration constants.
enum AppConfig {
    /// Your own backend endpoint that proxies an LLM (e.g. the Claude API) to turn a
    /// free-text meal description into a `NutritionInfo` estimate.
    ///
    /// Never call a third-party LLM API directly from the client with an embedded
    /// API key — keys shipped inside an app binary can be extracted. Stand up a
    /// small backend that holds the key, forwards the description, and returns
    /// JSON matching `NutritionInfo`'s fields. Point this URL at that backend.
    static let aiNutritionEndpoint = URL(string: "https://api.yourbackend.example.com/v1/estimate-nutrition")!
}
