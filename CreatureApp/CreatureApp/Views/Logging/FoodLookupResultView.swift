import SwiftUI

/// Confirmation screen shown after a barcode scan or AI estimate, before the
/// item is added to today's log.
struct FoodLookupResultView: View {
    let result: NutritionInfo
    let onAdd: (NutritionInfo) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(result.name).font(.headline)
                    if let brand = result.brand, !brand.isEmpty {
                        Text(brand).foregroundStyle(.secondary)
                    }
                    Text(result.servingDescription).font(.caption).foregroundStyle(.secondary)
                }
                Section("Nutrition") {
                    LabeledContent("Calories", value: "\(Int(result.calories)) kcal")
                    LabeledContent("Protein", value: "\(Int(result.proteinG)) g")
                    LabeledContent("Carbs", value: "\(Int(result.carbsG)) g")
                    LabeledContent("Fat", value: "\(Int(result.fatG)) g")
                    LabeledContent("Fiber", value: "\(Int(result.fiberG)) g")
                    LabeledContent("Sugar", value: "\(Int(result.sugarG)) g")
                    LabeledContent("Sodium", value: "\(Int(result.sodiumMg)) mg")
                }
                Button("Add to today's log") {
                    onAdd(result)
                    dismiss()
                }
            }
            .navigationTitle("Confirm")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
