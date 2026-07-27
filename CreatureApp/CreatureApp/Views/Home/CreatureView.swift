import SwiftUI

/// Procedurally draws the creature from composed SwiftUI shapes, so no image
/// assets are needed. Appearance is driven by two inputs: `species` (colors,
/// ear/tail shape) and `bodyState` (fat/tone axes, which control silhouette,
/// limb thickness, muscle definition, and expression).
struct CreatureView: View {
    let species: CreatureSpecies
    let bodyState: BodyState

    private var widthScale: CGFloat {
        1.0 + CGFloat(max(0, bodyState.fatAxis)) * 0.5
    }

    private var heightSquash: CGFloat {
        1.0 - CGFloat(max(0, -bodyState.fatAxis)) * 0.2
    }

    private var limbThickness: CGFloat {
        bodyState.fatAxis < -0.2 ? 0.55 : 1.0
    }

    private var toneOpacity: Double {
        max(0, min(1, bodyState.toneAxis))
    }

    private var bodyColor: Color {
        bodyState.condition == .frail ? species.primaryColor.opacity(0.6) : species.primaryColor
    }

    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)
            ZStack {
                tailShape(s)
                limbShapes(s)
                torsoShape(s)
                earShapes(s)
                faceShapes(s)
                if bodyState.fatAxis > 0.25 {
                    bellyOverlay(s)
                }
                if toneOpacity > 0.4 {
                    muscleLines(s)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(species.displayName), \(bodyState.condition.title)")
    }

    @ViewBuilder
    private func torsoShape(_ s: CGFloat) -> some View {
        Ellipse()
            .fill(bodyColor)
            .frame(width: s * 0.62 * widthScale, height: s * 0.5 * heightSquash)
            .position(x: s * 0.5, y: s * 0.58)
    }

    @ViewBuilder
    private func bellyOverlay(_ s: CGFloat) -> some View {
        Ellipse()
            .fill(species.secondaryColor.opacity(0.55))
            .frame(width: s * 0.4 * widthScale, height: s * 0.3)
            .position(x: s * 0.5, y: s * 0.68)
    }

    @ViewBuilder
    private func muscleLines(_ s: CGFloat) -> some View {
        VStack(spacing: s * 0.035) {
            ForEach(0..<3, id: \.self) { _ in
                Capsule()
                    .fill(Color.black.opacity(0.18 * toneOpacity))
                    .frame(width: s * 0.14, height: s * 0.02)
            }
        }
        .position(x: s * 0.5, y: s * 0.55)
    }

    @ViewBuilder
    private func limbShapes(_ s: CGFloat) -> some View {
        let armWidth = s * 0.09 * limbThickness
        HStack(spacing: s * 0.42 * widthScale) {
            Capsule().fill(bodyColor).frame(width: armWidth, height: s * 0.22)
            Capsule().fill(bodyColor).frame(width: armWidth, height: s * 0.22)
        }
        .position(x: s * 0.5, y: s * 0.78)
    }

    @ViewBuilder
    private func earShapes(_ s: CGFloat) -> some View {
        HStack(spacing: s * 0.3 * widthScale) {
            species.earShape.fill(species.secondaryColor).frame(width: s * 0.16, height: s * 0.2)
            species.earShape.fill(species.secondaryColor).frame(width: s * 0.16, height: s * 0.2)
        }
        .position(x: s * 0.5, y: s * 0.2)
    }

    @ViewBuilder
    private func tailShape(_ s: CGFloat) -> some View {
        species.tailShape
            .fill(species.primaryColor.opacity(0.9))
            .frame(width: s * 0.3, height: s * 0.5)
            .position(x: s * 0.86, y: s * 0.45)
    }

    @ViewBuilder
    private func faceShapes(_ s: CGFloat) -> some View {
        ZStack {
            HStack(spacing: s * 0.12) {
                Circle().fill(Color.black).frame(width: s * 0.045, height: s * 0.045)
                Circle().fill(Color.black).frame(width: s * 0.045, height: s * 0.045)
            }
            mouthShape(s)
        }
        .position(x: s * 0.5, y: s * 0.42)
    }

    @ViewBuilder
    private func mouthShape(_ s: CGFloat) -> some View {
        switch bodyState.condition {
        case .toned:
            Capsule()
                .fill(Color.black)
                .frame(width: s * 0.12, height: s * 0.02)
                .offset(y: s * 0.06)
        case .frail:
            Capsule()
                .fill(Color.black.opacity(0.6))
                .frame(width: s * 0.08, height: s * 0.015)
                .offset(y: s * 0.07)
        case .fat, .skinnyFat:
            Circle()
                .fill(Color.black)
                .frame(width: s * 0.03, height: s * 0.03)
                .offset(y: s * 0.06)
        }
    }
}

#Preview("Toned") {
    CreatureView(species: .squirrel, bodyState: BodyState(fatAxis: 0, toneAxis: 1))
        .frame(width: 240, height: 240)
}

#Preview("Fat") {
    CreatureView(species: .squirrel, bodyState: BodyState(fatAxis: 0.8, toneAxis: 0.2))
        .frame(width: 240, height: 240)
}

#Preview("Frail") {
    CreatureView(species: .squirrel, bodyState: BodyState(fatAxis: -0.8, toneAxis: 0.1))
        .frame(width: 240, height: 240)
}

#Preview("Skinny-fat") {
    CreatureView(species: .squirrel, bodyState: BodyState(fatAxis: 0, toneAxis: 0.2))
        .frame(width: 240, height: 240)
}
