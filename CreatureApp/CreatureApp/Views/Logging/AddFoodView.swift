import SwiftUI
import SwiftData

struct AddFoodView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var query: String = ""

    private var results: [NutritionInfo] {
        LocalFoodDatabase.search(query)
    }

    var body: some View {
        NavigationStack {
            List(results) { item in
                Button {
                    add(item)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.name)
                        Text("\(Int(item.calories)) kcal · \(item.servingDescription)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .foregroundStyle(.primary)
            }
            .searchable(text: $query, prompt: "Search foods")
            .navigationTitle("Add Food")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func add(_ item: NutritionInfo) {
        modelContext.insert(FoodEntry(nutrition: item, source: .database))
        dismiss()
    }
}
