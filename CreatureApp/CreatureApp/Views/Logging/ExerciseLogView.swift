import SwiftUI
import SwiftData

struct ExerciseLogView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]

    @State private var type: ExerciseType = .strength
    @State private var intensity: ExerciseIntensity = .moderate
    @State private var duration: Int = 30
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Picker("Type", selection: $type) {
                    ForEach(ExerciseType.allCases) { type in
                        Label(type.displayName, systemImage: type.sfSymbol).tag(type)
                    }
                }
                Picker("Intensity", selection: $intensity) {
                    ForEach(ExerciseIntensity.allCases) { intensity in
                        Text(intensity.displayName).tag(intensity)
                    }
                }
                Stepper("Duration: \(duration) min", value: $duration, in: 5...180, step: 5)
                TextField("Notes (optional)", text: $notes)

                Button("Save") { save() }
            }
            .navigationTitle("Log Exercise")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func save() {
        let weight = profiles.first?.weightKg ?? 75
        let entry = ExerciseEntry(
            type: type,
            intensity: intensity,
            durationMinutes: duration,
            notes: notes,
            bodyWeightKg: weight
        )
        modelContext.insert(entry)
        dismiss()
    }
}
