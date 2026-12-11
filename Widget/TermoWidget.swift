import SwiftUI
import UIKit
import WidgetKit

/// Legge thermalState direttamente (niente App Groups). Chiede un aggiornamento circa ogni 15 minuti (decide iOS).
/// Si aggiorna anche da app e App Intent con WidgetCenter.shared.reloadAllTimelines().
struct ThermalProvider: TimelineProvider {
    func placeholder(in context: Context) -> ThermalEntry {
        ThermalEntry(date: .now, level: .normal, charging: false, lastCheck: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (ThermalEntry) -> Void) {
        completion(Self.currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ThermalEntry>) -> Void) {
        completion(Timeline(entries: [Self.currentEntry()], policy: .after(.now.addingTimeInterval(15 * 60))))
    }

    static func currentEntry() -> ThermalEntry {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let battery = UIDevice.current.batteryState
        // Con l'App Group attivo il widget legge anche l'ultimo controllo salvato da app, Comandi Rapidi e background.
        let lastCheck = AppConfig.appGroupEnabled ? SharedStore.shared.lastCheck : nil
        return ThermalEntry(date: .now, level: .current, charging: battery == .charging || battery == .full,
                            lastCheck: lastCheck)
    }
}

/// Schermata di blocco: anello a livelli.
struct TermoLockWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "TermoLockWidget", provider: ThermalProvider()) { entry in
            LockCircleView(entry: entry)
                .containerBackground(for: .widget) { AccessoryWidgetBackground() }
        }
        .configurationDisplayName("TermoAllarme - Heat status")
        .description("Heat level ring for the Lock Screen.")
        .supportedFamilies([.accessoryCircular])
    }
}

/// Home: sfondo colorato, termometro e consiglio.
struct TermoHomeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "TermoHomeWidget", provider: ThermalProvider()) { entry in
            HomeEntryView(entry: entry)
        }
        .configurationDisplayName("TermoAllarme - Heat status")
        .description("Heat status in color, with a tip.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

private struct HomeEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ThermalEntry

    var body: some View {
        HomeWidgetView(entry: entry, family: family)
            .containerBackground(for: .widget) { HeatBackground(level: entry.level) }
    }
}

@main
struct TermoWidgetBundle: WidgetBundle {
    var body: some Widget {
        TermoLockWidget()
        TermoHomeWidget()
        HeatLiveActivity()
    }
}
