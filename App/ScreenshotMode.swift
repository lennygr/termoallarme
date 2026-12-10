#if DEBUG
import Foundation

/// Solo per gli screenshot del workflow: compilato unicamente in Debug, assente dall'.ipa (Release).
/// Argomenti di avvio: -ScreenshotLevel normal|warm|hot|critical, -ScreenshotSilent,
/// -ScreenshotCharging, -ScreenshotSettings.
enum ScreenshotMode {
    private static let args = ProcessInfo.processInfo.arguments

    static var level: ThermalLevel? {
        guard let i = args.firstIndex(of: "-ScreenshotLevel"), i + 1 < args.count else { return nil }
        return ["normal": .normal, "warm": .warm, "hot": .hot, "critical": .critical][args[i + 1]]
    }

    static var isActive: Bool { level != nil }
    static var silent: Bool { args.contains("-ScreenshotSilent") }
    static var charging: Bool { args.contains("-ScreenshotCharging") }
    static var showSettings: Bool { args.contains("-ScreenshotSettings") }
}
#endif
