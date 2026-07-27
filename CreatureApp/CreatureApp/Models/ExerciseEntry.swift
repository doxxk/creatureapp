import Foundation
import SwiftData

enum ExerciseType: String, Codable, CaseIterable, Identifiable {
    case strength
    case cardio
    case mobility

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .strength: return "Strength training"
        case .cardio: return "Cardio"
        case .mobility: return "Mobility / stretching"
        }
    }

    var sfSymbol: String {
        switch self {
        case .strength: return "dumbbell.fill"
        case .cardio: return "figure.run"
        case .mobility: return "figure.flexibility"
        }
    }
}

enum ExerciseIntensity: String, Codable, CaseIterable, Identifiable {
    case light, moderate, vigorous

    var id: String { rawValue }
    var displayName: String { rawValue.capitalized }

    /// Approximate metabolic equivalent (MET) value used to estimate calorie burn.
    var metValue: Double {
        switch self {
        case .light: return 3.5
        case .moderate: return 6.0
        case .vigorous: return 9.0
        }
    }
}

/// A single logged workout session, persisted to SwiftData.
@Model
final class ExerciseEntry {
    var id: UUID
    var timestamp: Date
    var typeRawValue: String
    var intensityRawValue: String
    var durationMinutes: Int
    var notes: String
    var caloriesBurned: Double

    init(
        timestamp: Date = .now,
        type: ExerciseType,
        intensity: ExerciseIntensity,
        durationMinutes: Int,
        notes: String = "",
        bodyWeightKg: Double = 75
    ) {
        self.id = UUID()
        self.timestamp = timestamp
        self.typeRawValue = type.rawValue
        self.intensityRawValue = intensity.rawValue
        self.durationMinutes = durationMinutes
        self.notes = notes
        // Standard MET formula: kcal/min = MET * 3.5 * bodyWeightKg / 200
        self.caloriesBurned = (intensity.metValue * 3.5 * bodyWeightKg / 200.0) * Double(durationMinutes)
    }

    var type: ExerciseType {
        get { ExerciseType(rawValue: typeRawValue) ?? .strength }
        set { typeRawValue = newValue.rawValue }
    }

    var intensity: ExerciseIntensity {
        get { ExerciseIntensity(rawValue: intensityRawValue) ?? .moderate }
        set { intensityRawValue = newValue.rawValue }
    }
}
