import Foundation

/// Notifica da inviare dopo un controllo da Comandi Rapidi (app chiusa).
enum CheckNotification: Equatable {
    case alarm, warning, backToNormal
}

enum BackgroundCheck {
    struct Result: Equatable {
        let notification: CheckNotification?
        /// Da salvare: vero se dall'ultimo Normale è scattato un avviso o un allarme.
        let alerted: Bool
    }

    /// - Parameters:
    ///   - current: stato letto adesso
    ///   - previouslyAlerted: valore `alerted` salvato dal controllo precedente
    static func evaluate(current: ThermalLevel, previouslyAlerted: Bool, thresholds: Thresholds) -> Result {
        if thresholds.isAlarm(current) { return Result(notification: .alarm, alerted: true) }
        if thresholds.isWarning(current) { return Result(notification: .warning, alerted: true) }
        if current == .normal {
            return Result(notification: previouslyAlerted ? .backToNormal : nil, alerted: false)
        }
        // Ancora caldo ma sotto le soglie: resta in attesa del ritorno a Normale.
        return Result(notification: nil, alerted: previouslyAlerted)
    }
}
