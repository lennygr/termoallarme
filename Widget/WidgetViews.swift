import SwiftUI
import WidgetKit

// Viste dei widget, separate dalla definizione dei widget così i test possono generarne le anteprime.

struct ThermalEntry: TimelineEntry {
    let date: Date
    let level: ThermalLevel
    let charging: Bool
    /// Ultimo controllo salvato (solo con App Group attivo; oggi sempre nil).
    var lastCheck: LastCheck? = nil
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
                        if let lastCheck = entry.lastCheck {
                            HStack(spacing: 4) {
                                Text(WidgetText.string("Last check", english: "Last check", lang: lang))
                                Text(lastCheck.date, style: .time)
                                Text(verbatim: "· " + WidgetText.source(lastCheck.source, lang: lang))
                            }
                            .font(.caption)
                            .opacity(0.85)
                            .lineLimit(1)
                        }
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
