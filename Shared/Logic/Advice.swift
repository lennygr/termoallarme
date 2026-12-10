import Foundation

/// Consigli mostrati sotto lo stato.
enum Advice: CaseIterable {
    case unplug, removeCase, shade, closeApps, noFridge

    /// Al massimo due consigli; nessuno se lo stato è Normale. "Stacca il caricatore" solo in carica.
    static func tips(for level: ThermalLevel, charging: Bool) -> [Advice] {
        switch level {
        case .normal: return []
        case .warm: return charging ? [.unplug, .removeCase] : [.removeCase, .shade]
        case .hot: return charging ? [.unplug, .shade] : [.shade, .closeApps]
        case .critical: return charging ? [.unplug, .noFridge] : [.closeApps, .noFridge]
        }
    }
}
