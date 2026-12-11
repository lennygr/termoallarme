import XCTest

final class SharedStoreTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "TermoAllarmeSharedStoreTests"

    override func setUp() {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() { defaults.removePersistentDomain(forName: suite) }

    func testDefaults() {
        let store = SharedStore(defaults: defaults)
        XCTAssertEqual(store.thresholds, .default)
        XCTAssertNil(store.lastCheckedLevel)
        XCTAssertNil(store.lastCheck)
        XCTAssertFalse(store.lastCheckAlerted)
        XCTAssertTrue(store.liveActivityEnabled, "monitoraggio attivo di default")
    }

    func testValuesAreSavedAndReadBack() {
        let store = SharedStore(defaults: defaults)
        store.setThresholds(warning: .off, alarm: .critical)
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        store.record(LastCheck(date: date, level: .hot, source: .background))
        store.lastCheckAlerted = true
        store.liveActivityEnabled = false

        let reread = SharedStore(defaults: UserDefaults(suiteName: suite)!)
        XCTAssertEqual(reread.thresholds, Thresholds(warning: nil, alarm: .critical))
        XCTAssertEqual(reread.lastCheck, LastCheck(date: date, level: .hot, source: .background))
        XCTAssertEqual(reread.lastCheckedLevel, .hot)
        XCTAssertTrue(reread.lastCheckAlerted)
        XCTAssertFalse(reread.liveActivityEnabled)
    }

    func testSharedUsesStandardWhileAppGroupDisabled() {
        XCTAssertFalse(AppConfig.appGroupEnabled)
        XCTAssertEqual(AppConfig.appGroupID, "group.com.lennygr.termoallarme")
        XCTAssertTrue(SharedStore.shared.defaults === UserDefaults.standard)
    }
}

final class BackgroundRefreshTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "TermoAllarmeBackgroundTests"
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    override func setUp() {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() { defaults.removePersistentDomain(forName: suite) }

    func testHotSendsAlarmSavesCheckAndReschedules() {
        let store = SharedStore(defaults: defaults)
        let plan = BackgroundRefresh.run(current: .hot, store: store, now: now)
        XCTAssertEqual(plan.outcome, TemperatureCheck.Outcome(level: .hot, notification: .alarm))
        XCTAssertEqual(store.lastCheck, LastCheck(date: now, level: .hot, source: .background))
        XCTAssertTrue(plan.reloadWidgets)
        XCTAssertTrue(plan.updateLiveActivity)
        XCTAssertEqual(plan.nextEarliestBegin, now.addingTimeInterval(15 * 60))
    }

    func testBackToNormalAfterShortcutsCheck() {
        let store = SharedStore(defaults: defaults)
        _ = TemperatureCheck.run(current: .warm, notify: true, source: .shortcuts, store: store, now: now)
        let plan = BackgroundRefresh.run(current: .normal, store: store, now: now.addingTimeInterval(900))
        XCTAssertEqual(plan.outcome.notification, .backToNormal)
        let again = BackgroundRefresh.run(current: .normal, store: store, now: now.addingTimeInterval(1800))
        XCTAssertNil(again.outcome.notification, "ritorno a Normale una sola volta")
    }

    func testNormalDoesNothingAndRespectsLiveActivitySetting() {
        let store = SharedStore(defaults: defaults)
        store.liveActivityEnabled = false
        let plan = BackgroundRefresh.run(current: .normal, store: store, now: now)
        XCTAssertNil(plan.outcome.notification)
        XCTAssertFalse(plan.updateLiveActivity)
    }

    func testLiveActivityPolicy() {
        let start = now
        XCTAssertEqual(LiveActivityPolicy.reminderDate(startedAt: start), start.addingTimeInterval(7.5 * 3600))
        XCTAssertTrue(LiveActivityPolicy.shouldReuse(startedAt: start, now: start.addingTimeInterval(3600)))
        XCTAssertFalse(LiveActivityPolicy.shouldReuse(startedAt: start, now: start.addingTimeInterval(7.6 * 3600)))
    }
}
