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
    func testEvaluate() {
        let t = Thresholds.default
        XCTAssertNil(BackgroundCheck.evaluate(current: .normal, previous: nil, thresholds: t))
        XCTAssertNil(BackgroundCheck.evaluate(current: .normal, previous: .normal, thresholds: t))
        XCTAssertEqual(BackgroundCheck.evaluate(current: .warm, previous: nil, thresholds: t), .warning)
        XCTAssertEqual(BackgroundCheck.evaluate(current: .hot, previous: .normal, thresholds: t), .alarm)
        XCTAssertEqual(BackgroundCheck.evaluate(current: .critical, previous: .hot, thresholds: t), .alarm)
        XCTAssertEqual(BackgroundCheck.evaluate(current: .normal, previous: .hot, thresholds: t), .backToNormal)
        XCTAssertEqual(BackgroundCheck.evaluate(current: .normal, previous: .warm, thresholds: t), .backToNormal)
    }

    func testWarningOffInBackground() {
        let t = Thresholds(warning: nil, alarm: .hot)
        XCTAssertNil(BackgroundCheck.evaluate(current: .warm, previous: nil, thresholds: t))
        XCTAssertNil(BackgroundCheck.evaluate(current: .normal, previous: .warm, thresholds: t))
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
