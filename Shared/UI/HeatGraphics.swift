import SwiftUI
import WidgetKit

// Grafica condivisa da app e widget Home: sfondo per stato e termometro disegnato in SwiftUI.

/// Sfondo sfumato che cambia colore con lo stato.
struct HeatBackground: View {
    let level: ThermalLevel

    var body: some View {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private var colors: [Color] { Self.colors(for: level) }

    static func colors(for level: ThermalLevel) -> [Color] {
        switch level {
        case .normal: return [Color(red: 0.30, green: 0.75, blue: 0.40), Color(red: 0.08, green: 0.50, blue: 0.28)]
        case .warm: return [Color(red: 0.96, green: 0.78, blue: 0.18), Color(red: 0.86, green: 0.56, blue: 0.02)]
        case .hot: return [Color(red: 1.00, green: 0.60, blue: 0.20), Color(red: 0.90, green: 0.36, blue: 0.04)]
        case .critical: return [Color(red: 0.96, green: 0.30, blue: 0.24), Color(red: 0.70, green: 0.06, blue: 0.10)]
        }
    }
}

/// Termometro disegnato in SwiftUI, riempito in base al livello (1/4 … 4/4).
struct ThermometerShapeView: View {
    let fraction: Double
    let height: CGFloat

    init(level: ThermalLevel, height: CGFloat) {
        self.init(fraction: ThermometerShapeView.fraction(for: level), height: height)
    }

    init(fraction: Double, height: CGFloat) {
        self.fraction = fraction
        self.height = height
    }

    /// Normale 1/4, Caldo 2/4, Molto caldo 3/4, Critico pieno.
    static func fraction(for level: ThermalLevel) -> Double { Double(level.rawValue + 1) / 4 }

    var body: some View {
        let bulb = height * 0.36
        let tubeWidth = bulb * 0.52
        let tubeHeight = height - bulb * 0.5
        let mercuryWidth = tubeWidth * 0.5
        let travel = height - bulb / 2 - tubeWidth * 0.55
        let mercuryHeight = bulb / 2 + travel * fraction

        ZStack {
            Capsule()
                .fill(.white.opacity(0.3))
                .frame(width: tubeWidth, height: tubeHeight)
                .frame(maxHeight: .infinity, alignment: .top)
            Capsule()
                .fill(.white)
                .frame(width: mercuryWidth, height: mercuryHeight)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, bulb / 2 - 0.5)
                .widgetAccentable()
            Circle()
                .fill(.white)
                .frame(width: bulb, height: bulb)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .widgetAccentable()
        }
        .frame(width: bulb, height: height)
        .shadow(color: .black.opacity(0.15), radius: 2, y: 1)
    }
}
