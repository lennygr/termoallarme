import Foundation

/// Notifica da inviare dopo un controllo da Comandi Rapidi (app chiusa).
enum CheckNotification: Equatable {
    case alarm, warning, backToNormal
}

enum BackgroundCheck {
    /// - Parameters:
    ///   - current: stato letto adesso
    ///   - previous: stato dell'ultimo controllo salvato (nil se mai controllato)
    static func evaluate(current: ThermalLevel, previous: ThermalLevel?, thresholds: Thresholds) -> CheckNotification? {
        if thresholds.isAlarm(current) { return .alarm }
        if thresholds.isWarning(current) { return .warning }
        if current == .normal, let previous, previous != .normal, thresholds.isHot(previous) { return .backToNormal }
        return nil
    }
}
