import BackgroundTasks
import WidgetKit

/// Aggiornamento in background (Background fetch, BGAppRefreshTask). iOS decide se e quando eseguirlo.
enum BackgroundTaskRunner {
    static func register() {
        BGTaskScheduler.shared.register(forTaskWithIdentifier: BackgroundRefresh.identifier, using: nil) { task in
            guard let refresh = task as? BGAppRefreshTask else { return task.setTaskCompleted(success: false) }
            handle(refresh)
        }
    }

    static func schedule(earliest: Date = .now.addingTimeInterval(BackgroundRefresh.interval)) {
        let request = BGAppRefreshTaskRequest(identifier: BackgroundRefresh.identifier)
        request.earliestBeginDate = earliest
        try? BGTaskScheduler.shared.submit(request)
    }

    private static func handle(_ task: BGAppRefreshTask) {
        let work = Task { @MainActor in
            let store = SharedStore.shared
            let plan = BackgroundRefresh.run(current: .current, store: store)
            schedule(earliest: plan.nextEarliestBegin)
            if let kind = plan.outcome.notification {
                await Notifier.send(kind, level: plan.outcome.level)
            }
            if plan.reloadWidgets { WidgetCenter.shared.reloadAllTimelines() }
            if plan.updateLiveActivity {
                await LiveActivityController.update(level: plan.outcome.level, check: store.lastCheck)
            }
            task.setTaskCompleted(success: !Task.isCancelled)
        }
        task.expirationHandler = { work.cancel() }
    }
}
