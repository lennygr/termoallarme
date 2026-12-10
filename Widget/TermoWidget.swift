import SwiftUI
import WidgetKit

struct ThermalEntry: TimelineEntry {
    let date: Date
    let level: ThermalLevel
}

/// Legge thermalState direttamente (niente App Groups). iOS decide quando aggiornare: chiediamo circa 15 minuti.
struct ThermalProvider: TimelineProvider {
    func placeholder(in context: Context) -> ThermalEntry {
        ThermalEntry(date: .now, level: .normal)
    }

    func getSnapshot(in context: Context, completion: @escaping (ThermalEntry) -> Void) {
        completion(ThermalEntry(date: .now, level: .current))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ThermalEntry>) -> Void) {
        let entry = ThermalEntry(date: .now, level: .current)
        completion(Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(15 * 60))))
    }
}

struct TermoWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ThermalEntry

    var body: some View {
        switch family {
        case .accessoryInline:
            Label {
                Text(entry.level.title)
            } icon: {
                Image(systemName: entry.level.symbol)
            }
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 0) {
                    Image(systemName: entry.level.symbol).font(.title3)
                    Text(entry.date, style: .time).font(.system(size: 10)).minimumScaleFactor(0.6)
                }
            }
        case .accessoryRectangular:
            HStack {
                Image(systemName: entry.level.symbol).font(.title)
                VStack(alignment: .leading) {
                    Text(entry.level.title).font(.headline)
                    Text(entry.date, style: .time).font(.caption)
                }
            }
        default:
            VStack(spacing: 6) {
                Image(systemName: entry.level.symbol)
                    .font(.system(size: 50))
                    .foregroundStyle(entry.level.color)
                Text(entry.level.title).font(.headline)
                HStack(spacing: 3) {
                    Text("Updated")
                    Text(entry.date, style: .time)
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
            }
        }
    }
}

struct TermoWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "TermoWidget", provider: ThermalProvider()) { entry in
            TermoWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("iPhone temperature")
        .description("Shows the iPhone thermal state.")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline, .systemSmall])
    }
}

@main
struct TermoWidgetBundle: WidgetBundle {
    var body: some Widget { TermoWidget() }
}
