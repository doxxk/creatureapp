import SwiftUI
import SwiftData

/// Premium feature: free-text meal description turned into a nutrition
/// estimate. Uses `MockAIFoodEstimationService` by default so the flow is
/// demoable without a backend; swap in `ClaudeFoodEstimationService` once a
/// proxy endpoint is configured (see `AppConfig`).
struct AIFoodDescribeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var description: String = ""
    @State private var isLoading = false
    @State private var result: NutritionInfo?
    @State private var errorMessage: String?

    private let service: AIFoodEstimationServicing = MockAIFoodEstimationService()

    var body: some View {
        NavigationStack {
            Form {
                Section("Describe your meal") {
                    TextField("e.g. grilled chicken breast with rice and broccoli", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }
                Section {
                    Button {
                        Task { await estimate() }
                    } label: {
                        if isLoading {
                            ProgressView()
                        } else {
                            Text("Estimate nutrition")
                        }
                    }
                    .disabled(description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoading)
                }
            }
            .navigationTitle("AI Meal Estimate")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .sheet(item: $result) { nutrition in
                FoodLookupResultView(result: nutrition) { finalItem in
                    modelContext.insert(FoodEntry(nutrition: finalItem, source: .aiEstimate))
                    dismiss()
                }
            }
            .alert("Estimate failed", isPresented: .constant(errorMessage != nil), actions: {
                Button("OK") { errorMessage = nil }
            }, message: {
                Text(errorMessage ?? "")
            })
        }
    }

    private func estimate() async {
        isLoading = true
        defer { isLoading = false }
        do {
            result = try await service.estimateNutrition(description: description)
        } catch {
            errorMessage = "Couldn't estimate nutrition for that description."
        }
    }
}
