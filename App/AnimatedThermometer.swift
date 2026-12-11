import SwiftUI

/// Termometro grande della schermata principale.
/// - riempimento fluido quando cambia lo stato;
/// - pulsazione leggera con Molto caldo e Critico;
/// - onde di calore sopra il termometro da Caldo in su.
/// Le animazioni girano a max 30 fps e solo se `animate` è vero (app attiva e "Riduci movimento" spento).
struct AnimatedThermometer: View {
    let level: ThermalLevel
    let animate: Bool
    var height: CGFloat = 270

    var body: some View {
        let moving = animate && level >= .warm
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: !moving)) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            let pulse = moving && level >= .hot ? 1 + 0.03 * sin(time * 2 * .pi / 1.6) : 1
            VStack(spacing: 6) {
                HeatWaves(time: time, visible: moving)
                    .frame(width: height * 0.4, height: height * 0.22)
                ThermometerShapeView(fraction: ThermometerShapeView.fraction(for: level), height: height)
                    .animation(.smooth(duration: 1.2), value: level)
                    .scaleEffect(pulse, anchor: .bottom)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Tre linee ondulate che salgono e svaniscono, disegnate con Canvas (economico).
private struct HeatWaves: View {
    let time: Double
    let visible: Bool

    var body: some View {
        Canvas { context, size in
            guard visible else { return }
            for i in 0..<3 {
                let x0 = size.width * (0.22 + 0.28 * Double(i))
                let rise = (time * 0.45 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                let length = size.height * 0.65
                let bottom = size.height - rise * size.height * 0.35
                var path = Path()
                for step in stride(from: 0.0, through: 1.0, by: 0.05) {
                    let point = CGPoint(x: x0 + sin(time * 2.4 + Double(i) * 1.7 + step * 7) * 5,
                                        y: bottom - step * length)
                    if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
                }
                context.stroke(path, with: .color(.white.opacity(0.6 * sin(rise * .pi))),
                               style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
            }
        }
    }
}
