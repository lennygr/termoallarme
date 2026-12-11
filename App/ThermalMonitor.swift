import AVFoundation
import Observation
import UIKit
import WidgetKit

/// Collega AlarmEngine (logica) al sistema: notifiche di stato termico, suoni, batteria, volume.
@MainActor
@Observable
final class ThermalMonitor {
    private(set) var level: ThermalLevel = .current
    private(set) var isCharging = false
    private(set) var volumeIsZero = false
    private(set) var showWarningBanner = false
    private(set) var isTestRinging = false
    var isRinging: Bool { engine.isRinging || isTestRinging }

    private var engine = AlarmEngine(thresholds: SharedStore.shared.thresholds)
    @ObservationIgnored private let sound = SoundPlayer()
    @ObservationIgnored private var observers: [NSObjectProtocol] = []
    @ObservationIgnored private var volumeObservation: NSKeyValueObservation?
    @ObservationIgnored private var bannerTask: Task<Void, Never>?

    init() {
        SoundPlayer.configureSession()
        UIDevice.current.isBatteryMonitoringEnabled = true
        let center = NotificationCenter.default
        observers = [
            center.addObserver(forName: ProcessInfo.thermalStateDidChangeNotification, object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor in self?.refresh() }
            },
            center.addObserver(forName: UIDevice.batteryStateDidChangeNotification, object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor in self?.updateBattery() }
            },
            center.addObserver(forName: UserDefaults.didChangeNotification, object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor in self?.settingsChanged() }
            },
            center.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor in
                    SoundPlayer.configureSession()
                    self?.updateVolume()
                    self?.refresh()
                    await self?.startLiveActivityIfEnabled()
                }
            },
            center.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { _ in
                BackgroundTaskRunner.schedule()
            },
        ]
        volumeObservation = AVAudioSession.sharedInstance().observe(\.outputVolume, options: [.new]) { [weak self] _, _ in
            Task { @MainActor in self?.updateVolume() }
        }
        updateBattery()
        updateVolume()
        refresh()
    }

    func refresh() {
        var newLevel = ThermalLevel.current
        #if DEBUG
        if let forced = ScreenshotMode.level { newLevel = forced }
        if ScreenshotMode.silent { level = newLevel; return }
        #endif
        let changed = newLevel != level
        level = newLevel
        perform(engine.update(newLevel))
        let store = SharedStore.shared
        store.record(LastCheck(date: .now, level: newLevel, source: .app))
        if changed {
            WidgetCenter.shared.reloadAllTimelines()
            if store.liveActivityEnabled {
                Task { await LiveActivityController.update(level: newLevel, check: store.lastCheck) }
            }
        }
    }

    /// Avvia (o riusa) la Live Activity all'apertura dell'app, se il monitoraggio è attivo.
    func startLiveActivityIfEnabled() async {
        #if DEBUG
        if ScreenshotMode.isActive { return }
        #endif
        let store = SharedStore.shared
        guard store.liveActivityEnabled else { return }
        await LiveActivityController.startOrReuse(level: level, check: store.lastCheck)
    }

    func stop() {
        if isTestRinging {
            isTestRinging = false
            sound.stop()
        }
        perform(engine.stop())
    }

    func testAlarm() {
        isTestRinging = true
        sound.play("alarm", loop: true)
    }

    func testNotification() {
        Task { await Notifier.send(.alarm, level: .hot, delay: 5) }
    }

    private func settingsChanged() {
        let thresholds = SharedStore.shared.thresholds
        guard thresholds != engine.thresholds else { return }
        perform(engine.apply(thresholds))
    }

    private func perform(_ actions: [AlarmEngine.Action]) {
        for action in actions {
            switch action {
            case .startAlarm:
                sound.play("alarm", loop: true)
            case .stopAlarm:
                if !isTestRinging { sound.stop() }
            case .warn:
                sound.play("warning", loop: false)
                showBanner()
            case .backToNormal:
                showWarningBanner = false
                Task { await Notifier.send(.backToNormal, level: .normal) }
            }
        }
    }

    private func showBanner() {
        showWarningBanner = true
        bannerTask?.cancel()
        bannerTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(10))
            guard !Task.isCancelled else { return }
            self?.showWarningBanner = false
        }
    }

    private func updateBattery() {
        let state = UIDevice.current.batteryState
        isCharging = state == .charging || state == .full
        #if DEBUG
        if ScreenshotMode.charging { isCharging = true }
        #endif
    }

    private func updateVolume() {
        volumeIsZero = AVAudioSession.sharedInstance().outputVolume < 0.01
        #if DEBUG
        if ScreenshotMode.isActive { volumeIsZero = false }
        #endif
    }
}
