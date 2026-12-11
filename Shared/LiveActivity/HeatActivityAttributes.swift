import ActivityKit
import Foundation

/// Live Activity "Monitoraggio calore" (solo aggiornamenti locali, nessun push).
struct HeatActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var levelRaw: Int
        var charging: Bool
        var checkedAt: Date
        var sourceRaw: String

        init(level: ThermalLevel, charging: Bool, checkedAt: Date, source: CheckSource) {
            levelRaw = level.rawValue
            self.charging = charging
            self.checkedAt = checkedAt
            sourceRaw = source.rawValue
        }

        var level: ThermalLevel { ThermalLevel(rawValue: levelRaw) ?? .normal }
        var source: CheckSource { CheckSource(rawValue: sourceRaw) ?? .app }
    }

    /// Inizio della Live Activity: serve per il promemoria prima delle 8 ore.
    var startedAt: Date
}
