import Foundation

/// Decide cosa fare quando, con l'app aperta, cambia lo stato termico.
/// Nessuna dipendenza dall'interfaccia: restituisce solo azioni da eseguire.
struct AlarmEngine {
    enum Action: Equatable {
        case startAlarm     // suono tipo sveglia in loop
        case stopAlarm
        case warn           // banner + suono breve
        case backToNormal   // notifica "Temperatura tornata normale"
    }

    var thresholds: Thresholds
    private(set) var level: ThermalLevel = .normal
    private(set) var isRinging = false
    /// Stato al momento dello STOP: l'allarme risuona solo se lo stato peggiora oltre questo.
    private(set) var silencedAt: ThermalLevel?
    private var lastWarned: ThermalLevel?
    private var hotSinceNormal = false

    init(thresholds: Thresholds) { self.thresholds = thresholds }

    mutating func update(_ newLevel: ThermalLevel) -> [Action] {
        level = newLevel
        var actions: [Action] = []

        if newLevel == .normal {
            if isRinging { isRinging = false; actions.append(.stopAlarm) }
            if hotSinceNormal { actions.append(.backToNormal) }
            hotSinceNormal = false
            silencedAt = nil
            lastWarned = nil
            return actions
        }

        if thresholds.isAlarm(newLevel) {
            hotSinceNormal = true
            let worseThanSilenced = silencedAt.map { newLevel > $0 } ?? true
            if !isRinging && worseThanSilenced {
                isRinging = true
                silencedAt = nil
                actions.append(.startAlarm)
            }
        } else if thresholds.isWarning(newLevel) {
            hotSinceNormal = true
            let worseThanWarned = lastWarned.map { newLevel > $0 } ?? true
            if !isRinging && silencedAt == nil && worseThanWarned {
                lastWarned = newLevel
                actions.append(.warn)
            }
        }
        return actions
    }

    /// Pulsante STOP.
    mutating func stop() -> [Action] {
        guard isRinging else { return [] }
        isRinging = false
        silencedAt = level
        return [.stopAlarm]
    }

    /// Le soglie sono cambiate nelle Impostazioni: rivaluta lo stato attuale.
    mutating func apply(_ newThresholds: Thresholds) -> [Action] {
        thresholds = newThresholds
        var actions: [Action] = []
        if isRinging && !newThresholds.isAlarm(level) {
            isRinging = false
            actions.append(.stopAlarm)
        }
        return actions + update(level)
    }
}
