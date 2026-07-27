import SwiftUI
import SwiftData

struct FoodLogView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(StoreManager.self) private var storeManager
    @Query(sort: \FoodEntry.timestamp, order: .reverse) private var allFoodEntries: [FoodEntry]
    @Query(sort: \ExerciseEntry.timestamp, order: .reverse) private var allExerciseEntries: [ExerciseEntry]

    @State private var showAddFood = false
    @State private var showBarcodeScanner = false
    @State private var showAIDescribe = false
    @State private var showExerciseSheet = false
    @State private var showPaywall = false

    private var todayFood: [FoodEntry] {
        allFoodEntries.filter { Calendar.current.isDateInToday($0.timestamp) }
    }
    private var todayExercise: [ExerciseEntry] {
        allExerciseEntries.filter { Calendar.current.isDateInToday($0.timestamp) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Quick add") {
                    Button {
                        showAddFood = true
                    } label: {
                        Label("Search food database", systemImage: "magnifyingglass")
                    }

                    Button {
                        premiumGated { showBarcodeScanner = true }
                    } label: {
                        HStack {
                            Label("Scan barcode", systemImage: "barcode.viewfinder")
                            Spacer()
                            if !storeManager.isPremium {
                                Image(systemName: "lock.fill").foregroundStyle(.secondary)
                            }
                        }
                    }

                    Button {
                        premiumGated { showAIDescribe = true }
                    } label: {
                        HStack {
                            Label("Describe meal (AI)", systemImage: "sparkles")
                            Spacer()
                            if !storeManager.isPremium {
                                Image(systemName: "lock.fill").foregroundStyle(.secondary)
                            }
                        }
                    }

                    Button {
                        showExerciseSheet = true
                    } label: {
                        Label("Log exercise", systemImage: "dumbbell.fill")
                    }
                }

                Section("Today's food — \(Int(todayFood.reduce(0) { $0 + $1.calories })) kcal") {
                    if todayFood.isEmpty {
                        Text("Nothing logged yet today.").foregroundStyle(.secondary)
                    } else {
                        ForEach(todayFood) { entry in
                            FoodEntryRow(entry: entry)
                        }
                        .onDelete { offsets in delete(offsets, from: todayFood) }
                    }
                }

                Section("Today's exercise") {
                    if todayExercise.isEmpty {
                        Text("No exercise logged yet today.").foregroundStyle(.secondary)
                    } else {
                        ForEach(todayExercise) { entry in
                            ExerciseEntryRow(entry: entry)
                        }
                        .onDelete { offsets in deleteExercise(offsets, from: todayExercise) }
                    }
                }
            }
            .navigationTitle("Log")
            .sheet(isPresented: $showAddFood) { AddFoodView() }
            .sheet(isPresented: $showBarcodeScanner) { BarcodeScannerView() }
            .sheet(isPresented: $showAIDescribe) { AIFoodDescribeView() }
            .sheet(isPresented: $showExerciseSheet) { ExerciseLogView() }
            .sheet(isPresented: $showPaywall) { PaywallView() }
        }
    }

    private func premiumGated(_ action: () -> Void) {
        if storeManager.isPremium {
            action()
        } else {
            showPaywall = true
        }
    }

    private func delete(_ offsets: IndexSet, from list: [FoodEntry]) {
        for index in offsets { modelContext.delete(list[index]) }
    }

    private func deleteExercise(_ offsets: IndexSet, from list: [ExerciseEntry]) {
        for index in offsets { modelContext.delete(list[index]) }
    }
}

private struct FoodEntryRow: View {
    let entry: FoodEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(entry.name).font(.body)
            Text("\(Int(entry.calories)) kcal · P\(Int(entry.proteinG)) C\(Int(entry.carbsG)) F\(Int(entry.fatG))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

private struct ExerciseEntryRow: View {
    let entry: ExerciseEntry
    var body: some View {
        HStack {
            Image(systemName: entry.type.sfSymbol)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.type.displayName)
                Text("\(entry.durationMinutes) min · \(entry.intensity.displayName) · \(Int(entry.caloriesBurned)) kcal")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
