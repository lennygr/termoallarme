import Foundation

/// Stato termico dell'iPhone, ordinato dal più fresco al più caldo.
enum ThermalLevel: Int, Comparable, CaseIterable, Sendable {
    case normal = 0   // nominal
    case warm = 1     // fair
    case hot = 2      // serious
    case critical = 3 // critical

    init(_ state: ProcessInfo.ThermalState) {
        switch state {
        case .nominal: self = .normal
        case .fair: self = .warm
        case .serious: self = .hot
        case .critical: self = .critical
        @unknown default: self = .critical
        }
    }

    /// Stato letto adesso dal sistema.
    static var current: ThermalLevel { ThermalLevel(ProcessInfo.processInfo.thermalState) }

    static func < (lhs: ThermalLevel, rhs: ThermalLevel) -> Bool { lhs.rawValue < rhs.rawValue }
}
