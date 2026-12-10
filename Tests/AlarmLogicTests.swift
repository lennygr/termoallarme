import XCTest

final class AlarmEngineTests: XCTestCase {
    private func engine(_ t: Thresholds = .default) -> AlarmEngine { AlarmEngine(thresholds: t) }

    func testNormalDoesNothing() {
        var e = engine()
        XCTAssertEqual(e.update(.normal), [])
        XCTAssertFalse(e.isRinging)
    }

    func testWarningAtWarm() {
        var e = engine()
        XCTAssertEqual(e.update(.warm), [.warn])
        XCTAssertFalse(e.isRinging)
        XCTAssertEqual(e.update(.warm), [], "no repeated warning at the same level")
    }

    func testAlarmAtHot() {
        var e = engine()
        XCTAssertEqual(e.update(.hot), [.startAlarm])
        XCTAssertTrue(e.isRinging)
        XCTAssertEqual(e.update(.hot), [], "already ringing")
    }

    func testStopDoesNotRingAgainAtSameLevel() {
        var e = engine()
        _ = e.update(.hot)
        XCTAssertEqual(e.stop(), [.stopAlarm])
        XCTAssertFalse(e.isRinging)
        XCTAssertEqual(e.update(.hot), [])
        XCTAssertEqual(e.update(.warm), [], "no warning after STOP while still hot")
        XCTAssertEqual(e.update(.hot), [], "back to hot without passing Normal: silent")
    }

    func testStopThenWorseRingsAgain() {
        var e = engine()
        _ = e.update(.hot)
        _ = e.stop()
        XCTAssertEqual(e.update(.critical), [.startAlarm])
        XCTAssertTrue(e.isRinging)
    }

    func testStopThenNormalThenHotRingsAgain() {
        var e = engine()
        _ = e.update(.hot)
        _ = e.stop()
        XCTAssertEqual(e.update(.normal), [.backToNormal])
        XCTAssertEqual(e.update(.hot), [.startAlarm])
    }

    func testBackToNormalStopsRingingAndNotifies() {
        var e = engine()
        _ = e.update(.hot)
        XCTAssertEqual(e.update(.normal), [.stopAlarm, .backToNormal])
        XCTAssertFalse(e.isRinging)
    }

    func testRingingContinuesWhenCoolingButNotNormal() {
        var e = engine()
        _ = e.update(.hot)
        XCTAssertEqual(e.update(.warm), [])
        XCTAssertTrue(e.isRinging)
    }

    func testStopWhenNotRingingDoesNothing() {
        var e = engine()
        XCTAssertEqual(e.stop(), [])
    }

    func testWarningOff() {
        var e = engine(Thresholds(warning: nil, alarm: .hot))
        XCTAssertEqual(e.update(.warm), [])
        XCTAssertEqual(e.update(.normal), [], "nothing was signalled, no back-to-normal")
    }

    func testCustomAlarmThreshold() {
        var e = engine(Thresholds(warning: .warm, alarm: .critical))
        XCTAssertEqual(e.update(.warm), [.warn])
        XCTAssertEqual(e.update(.hot), [.warn], "worse level warns again")
        XCTAssertEqual(e.update(.critical), [.startAlarm])
    }

    func testLoweringAlarmThresholdWhileHotStartsAlarm() {
        var e = engine(Thresholds(warning: .warm, alarm: .critical))
        _ = e.update(.hot)
        XCTAssertEqual(e.apply(Thresholds(warning: .warm, alarm: .hot)), [.startAlarm])
    }

    func testRaisingAlarmThresholdStopsAlarm() {
        var e = engine()
        _ = e.update(.hot)
        XCTAssertEqual(e.apply(Thresholds(warning: nil, alarm: .critical)), [.stopAlarm])
        XCTAssertFalse(e.isRinging)
    }
}

final class BackgroundCheckTests: XCTestCase {
    private func run(_ levels: [ThermalLevel], _ t: Thresholds = .default) -> [CheckNotification?] {
        var alerted = false
        return levels.map { level in
            let r = BackgroundCheck.evaluate(current: level, previouslyAlerted: alerted, thresholds: t)
            alerted = r.alerted
            return r.notification
        }
    }

    func testEvaluate() {
        XCTAssertEqual(run([.normal, .normal]), [nil, nil])
        XCTAssertEqual(run([.warm]), [.warning])
        XCTAssertEqual(run([.normal, .hot, .critical, .normal]), [nil, .alarm, .alarm, .backToNormal])
        XCTAssertEqual(run([.warm, .normal, .normal]), [.warning, .backToNormal, nil], "back-to-normal only once")
    }

    func testWarningOffInBackground() {
        let t = Thresholds(warning: nil, alarm: .hot)
        XCTAssertEqual(run([.warm, .normal], t), [nil, nil], "nothing signalled, nothing to report")
    }

    func testBackToNormalAfterAlarmEvenIfLastCheckWasBelowThresholds() {
        // Allarme, poi Caldo con avviso disattivato (nessuna notifica), poi Normale.
        let t = Thresholds(warning: nil, alarm: .hot)
        XCTAssertEqual(run([.hot, .warm, .normal], t), [.alarm, nil, .backToNormal])
    }

    func testAlertedFlagIsSaved() {
        let t = Thresholds.default
        XCTAssertTrue(BackgroundCheck.evaluate(current: .hot, previouslyAlerted: false, thresholds: t).alerted)
        XCTAssertFalse(BackgroundCheck.evaluate(current: .normal, previouslyAlerted: true, thresholds: t).alerted)
        XCTAssertTrue(BackgroundCheck.evaluate(current: .warm, previouslyAlerted: true,
                                               thresholds: Thresholds(warning: nil, alarm: .hot)).alerted)
    }
}

final class ThresholdsTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suite = "TermoAllarmeTests"

    override func setUp() {
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
    }

    override func tearDown() { defaults.removePersistentDomain(forName: suite) }

    func testDefaults() {
        XCTAssertEqual(Thresholds.load(from: defaults), Thresholds(warning: .warm, alarm: .hot))
    }

    func testLoadFromSettings() {
        defaults.set(WarningSetting.off.rawValue, forKey: SettingsKey.warning)
        defaults.set(AlarmSetting.critical.rawValue, forKey: SettingsKey.alarm)
        XCTAssertEqual(Thresholds.load(from: defaults), Thresholds(warning: nil, alarm: .critical))

        defaults.set(WarningSetting.hot.rawValue, forKey: SettingsKey.warning)
        defaults.set(AlarmSetting.warm.rawValue, forKey: SettingsKey.alarm)
        let t = Thresholds.load(from: defaults)
        XCTAssertTrue(t.isAlarm(.warm))
        XCTAssertFalse(t.isWarning(.hot), "alarm wins over warning")
    }

    func testThermalStateMapping() {
        XCTAssertEqual(ThermalLevel(.nominal), .normal)
        XCTAssertEqual(ThermalLevel(.fair), .warm)
        XCTAssertEqual(ThermalLevel(.serious), .hot)
        XCTAssertEqual(ThermalLevel(.critical), .critical)
    }

    func testAdvice() {
        XCTAssertEqual(Advice.tips(for: .normal, charging: true), [])
        XCTAssertTrue(Advice.tips(for: .warm, charging: true).contains(.unplug))
        for level in ThermalLevel.allCases {
            XCTAssertFalse(Advice.tips(for: level, charging: false).contains(.unplug))
            XCTAssertLessThanOrEqual(Advice.tips(for: level, charging: true).count, 2)
        }
    }
}
