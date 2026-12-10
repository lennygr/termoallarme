import SwiftUI
import WidgetKit

// Viste dei widget, separate dalla definizione dei widget così i test possono generarne le anteprime.

struct ThermalEntry: TimelineEntry {
    let date: Date
    let level: ThermalLevel
    let charging: Bool
}

/// Testi del widget. `lang` serve solo alle anteprime dei test; nil = lingua del telefono.
enum WidgetText {
    private final class BundleToken {}

    static func string(_ key: String, english: String, lang: String?) -> String {
        var bundle = Bundle(for: BundleToken.self)
        if let lang, let path = bundle.path(forResource: lang, ofType: "lproj"), let b = Bundle(path: path) {
            bundle = b
        }
        return bundle.localizedString(forKey: key, value: english, table: nil)
    }

    static func title(_ level: ThermalLevel, lang: String?) -> String {
        switch level {
        case .normal: return string("Normal", english: "Normal", lang: lang)
        case .warm: return string("Warm", english: "Warm", lang: lang)
        case .hot: return string("Hot", english: "Hot", lang: lang)
        case .critical: return string("Critical", english: "Critical", lang: lang)
        }
    }

    /// Nome corto per l'anello della schermata di blocco.
    static func shortTitle(_ level: ThermalLevel, lang: String?) -> String {
        switch level {
        case .normal: return string("short.normal", english: "OK", lang: lang)
        case .warm: return string("short.warm", english: "Warm", lang: lang)
        case .hot: return string("short.hot", english: "Hot", lang: lang)
        case .critical: return string("short.critical", english: "Crit.", lang: lang)
        }
    }

    /// Primo consiglio della logica `Advice`; "All good" se lo stato è Normale.
    static func tip(_ level: ThermalLevel, charging: Bool, lang: String?) -> String {
        guard let advice = Advice.tips(for: level, charging: charging).first else {
            return string("All good", english: "All good", lang: lang)
        }
        let english: String
        switch advice {
        case .unplug: english = "Unplug the charger"
        case .removeCase: english = "Remove the case"
        case .shade: english = "Move it to the shade"
        case .closeApps: english = "Close heavy apps and lower the brightness"
        case .noFridge: english = "Don't put it in the fridge or freezer"
        }
        return string(english, english: english, lang: lang)
    }
}

// MARK: - Schermata di blocco (tondo)

struct LockCircleView: View {
    let entry: ThermalEntry
    var lang: String? = nil

    var body: some View {
        Gauge(value: Double(entry.level.rawValue + 1), in: 0...4) {
            Text(WidgetText.shortTitle(entry.level, lang: lang))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .allowsTightening(true)
        } currentValueLabel: {
            LockSymbol(level: entry.level)
                .widgetAccentable()
        }
        .gaugeStyle(.accessoryCircular)
    }
}

/// Termometro basso / medio / alto; Critico con punto esclamativo.
struct LockSymbol: View {
    let level: ThermalLevel

    var body: some View {
        switch level {
        case .normal: Image(systemName: "thermometer.low")
        case .warm: Image(systemName: "thermometer.medium")
        case .hot: Image(systemName: "thermometer.high")
        case .critical:
            HStack(spacing: 0) {
                Image(systemName: "thermometer.high")
                Image(systemName: "exclamationmark").font(.caption2.weight(.black))
            }
        }
    }
}

// MARK: - Home (piccolo e medio)

/// Sfondo sfumato che cambia colore con lo stato.
struct HeatBackground: View {
    let level: ThermalLevel

    var body: some View {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    private var colors: [Color] {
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
    let level: ThermalLevel
    let height: CGFloat

    var body: some View {
        let bulb = height * 0.36
        let tubeWidth = bulb * 0.52
        let tubeHeight = height - bulb * 0.5
        let mercuryWidth = tubeWidth * 0.5
        let fraction = Double(level.rawValue + 1) / 4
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

struct HomeWidgetView: View {
    let entry: ThermalEntry
    let family: WidgetFamily
    var lang: String? = nil

    private var title: String { WidgetText.title(entry.level, lang: lang) }
    private var tip: String { WidgetText.tip(entry.level, charging: entry.charging, lang: lang) }

    var body: some View {
        Group {
            if family == .systemMedium {
                HStack(spacing: 18) {
                    ThermometerShapeView(level: entry.level, height: 120)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(title)
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .widgetAccentable()
                        Text(tip)
                            .font(.system(size: 17, weight: .semibold))
                            .lineLimit(2)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.leading, 6)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    ThermometerShapeView(level: entry.level, height: 64)
                    Spacer(minLength: 0)
                    Text(title)
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .widgetAccentable()
                    Text(tip)
                        .font(.system(size: 14, weight: .semibold))
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .foregroundStyle(.white)
        .shadow(color: .black.opacity(0.25), radius: 1.5, y: 1)
    }
}
