import SwiftUI
import WidgetKit

// Viste della Live Activity "Monitoraggio calore", separate dalla configurazione così i test ne generano le anteprime.

extension WidgetText {
    static func source(_ source: CheckSource, lang: String?) -> String {
        switch source {
        case .app: return string("source.app", english: "App", lang: lang)
        case .shortcuts: return string("source.shortcuts", english: "Shortcuts", lang: lang)
        case .background: return string("source.background", english: "Background", lang: lang)
        }
    }
}

/// Colore di fondo della Live Activity sulla schermata di blocco (tono scuro del gradiente del widget Home).
extension ThermalLevel {
    var activityTint: Color { HeatBackground.colors(for: self)[1] }
}

/// "Ultimo controllo 9:41 · App"
struct LastCheckLine: View {
    let state: HeatActivityAttributes.ContentState
    var lang: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            Text(WidgetText.string("Last check", english: "Last check", lang: lang))
            Text(state.checkedAt, style: .time)
            Text(verbatim: "· " + WidgetText.source(state.source, lang: lang))
        }
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }
}

/// Schermata di blocco.
struct LiveLockView: View {
    let state: HeatActivityAttributes.ContentState
    var lang: String? = nil

    var body: some View {
        HStack(spacing: 16) {
            ThermometerShapeView(level: state.level, height: 64)
            VStack(alignment: .leading, spacing: 3) {
                Text(WidgetText.title(state.level, lang: lang))
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .widgetAccentable()
                Text(WidgetText.tip(state.level, charging: state.charging, lang: lang))
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                LastCheckLine(state: state, lang: lang)
                    .font(.caption)
                    .opacity(0.85)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(.white)
        .padding(16)
    }
}

// MARK: - Dynamic Island

struct IslandCompactLeading: View {
    let state: HeatActivityAttributes.ContentState
    var body: some View {
        Image(systemName: state.level.symbol)
            .foregroundStyle(state.level.color)
    }
}

struct IslandCompactTrailing: View {
    let state: HeatActivityAttributes.ContentState
    var lang: String? = nil
    var body: some View {
        Text(WidgetText.shortTitle(state.level, lang: lang))
            .font(.caption.weight(.semibold))
            .foregroundStyle(state.level.color)
    }
}

struct IslandExpandedLeading: View {
    let state: HeatActivityAttributes.ContentState
    var body: some View {
        ThermometerShapeView(level: state.level, height: 52)
            .colorMultiply(state.level.color)
            .padding(.leading, 6)
    }
}

struct IslandExpandedCenter: View {
    let state: HeatActivityAttributes.ContentState
    var lang: String? = nil
    var body: some View {
        Text(WidgetText.title(state.level, lang: lang))
            .font(.title2.bold())
            .foregroundStyle(state.level.color)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }
}

struct IslandExpandedTrailing: View {
    let state: HeatActivityAttributes.ContentState
    var body: some View {
        Text(state.checkedAt, style: .time)
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(.trailing, 6)
    }
}

struct IslandExpandedBottom: View {
    let state: HeatActivityAttributes.ContentState
    var lang: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(WidgetText.tip(state.level, charging: state.charging, lang: lang))
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
            LastCheckLine(state: state, lang: lang)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 6)
    }
}
