import SwiftUI

/// A generic circular progress ring used for calorie and activity stats.
struct StatRingView: View {
    let progress: Double // 0...1+, values above 1 render as a full ring
    let label: String
    let valueText: String
    var tint: Color = .accentColor

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .stroke(tint.opacity(0.2), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: min(1, max(0, progress)))
                    .stroke(tint, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text(valueText)
                    .font(.headline)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                    .padding(.horizontal, 4)
            }
            .frame(width: 90, height: 90)
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
