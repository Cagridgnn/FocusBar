import Foundation
import Testing
@testable import PomoCommit

@MainActor
struct PomodoroTimerTests {
    let t0 = Date(timeIntervalSinceReferenceDate: 0)
    // Her test kendi boş UserDefaults'unu alır; gerçek ayarlar testleri etkilemez.
    let defaults = UserDefaults(suiteName: "PomoCommitTests-\(UUID())")!

    func makeTimer() -> PomodoroTimer { PomodoroTimer(defaults: defaults) }

    @Test func durationsPersistAcrossInstances() {
        let timer = makeTimer()
        timer.focusDuration = 50 * 60
        timer.shortBreakDuration = 10 * 60
        let reloaded = makeTimer()
        #expect(reloaded.focusDuration == 50 * 60)
        #expect(reloaded.shortBreakDuration == 10 * 60)
        #expect(reloaded.longBreakDuration == 15 * 60)
        #expect(reloaded.remaining == 50 * 60)
    }

    @Test func completedFocusIsCountedForTodayAndPersists() {
        let timer = makeTimer()
        let now = Date()
        timer.start(now: now)
        timer.tick(now: now + 25 * 60)
        #expect(timer.focusCount(on: now) == 1)
        #expect(timer.weekFocusCount(containing: now) == 1)
        #expect(makeTimer().focusCount(on: now) == 1)
    }

    @Test func skippedFocusIsNotLogged() {
        let timer = makeTimer()
        timer.start(now: t0)
        timer.skip()
        #expect(timer.focusLog.isEmpty)
    }

    @Test func focusEndingBeforeMidnightCountsForThatDayAfterLateWake() {
        let cal = Calendar.current
        let start = cal.date(bySettingHour: 23, minute: 30, second: 0, of: Date())!
        let timer = makeTimer()
        timer.start(now: start)
        timer.tick(now: start + 8 * 3600)  // sabah uyanış
        #expect(timer.focusCount(on: start) == 1)
        #expect(timer.focusCount(on: start + 8 * 3600) == 0)
    }

    @Test func weekCountSumsDaysOfSameWeekOnly() {
        let cal = Calendar.current
        let week = cal.dateInterval(of: .weekOfYear, for: Date())!
        let timer = makeTimer()
        for dayOffset in [0, 2, 2, 7] {  // 7 = sonraki haftanın ilk günü
            let day = cal.date(byAdding: .day, value: dayOffset, to: week.start)! + 3600
            timer.start(now: day)
            timer.tick(now: day + timer.focusDuration)
            timer.skip()  // moladan odak'a dön
        }
        #expect(timer.weekFocusCount(containing: week.start) == 3)
        #expect(timer.weekFocusCount(containing: week.end + 3600) == 1)
    }

    @Test func startsAsStoppedFocusWithFullDuration() {
        let timer = makeTimer()
        #expect(timer.phase == .focus)
        #expect(!timer.isRunning)
        #expect(timer.remaining == 25 * 60)
    }

    @Test func countsDownFromEndDate() {
        let timer = makeTimer()
        timer.start(now: t0)
        timer.tick(now: t0 + 60)
        #expect(timer.remaining == 24 * 60)
        #expect(timer.phase == .focus)
    }

    @Test func pauseFreezesAndResumeContinues() {
        let timer = makeTimer()
        timer.start(now: t0)
        timer.pause(now: t0 + 100)
        timer.tick(now: t0 + 1000)  // duraklatılmışken zaman geçer
        #expect(timer.remaining == 25 * 60 - 100)
        timer.start(now: t0 + 1000)
        timer.tick(now: t0 + 1010)
        #expect(timer.remaining == 25 * 60 - 110)
    }

    @Test func finishedFocusMovesToShortBreakAndStops() {
        let timer = makeTimer()
        timer.start(now: t0)
        timer.tick(now: t0 + 25 * 60)
        #expect(timer.phase == .shortBreak)
        #expect(timer.completedFocuses == 1)
        #expect(!timer.isRunning)
        #expect(timer.remaining == 5 * 60)
    }

    @Test func longSleepStillEndsPhaseOnlyOnce() {
        let timer = makeTimer()
        timer.start(now: t0)
        timer.tick(now: t0 + 3 * 3600)  // uykudan uyanış
        #expect(timer.phase == .shortBreak)
        #expect(timer.completedFocuses == 1)
    }

    @Test func everyFourthFocusGetsLongBreak() {
        let timer = makeTimer()
        var now = t0
        var breaks: [Phase] = []
        for _ in 0..<8 {
            timer.start(now: now)
            now += timer.remaining
            timer.tick(now: now)
            if timer.phase != .focus { breaks.append(timer.phase) }
        }
        #expect(breaks == [.shortBreak, .shortBreak, .shortBreak, .longBreak])
        #expect(timer.completedFocuses == 4)
    }

    @Test func skippedFocusDoesNotCount() {
        let timer = makeTimer()
        timer.start(now: t0)
        timer.skip()
        #expect(timer.phase == .shortBreak)
        #expect(timer.completedFocuses == 0)
        #expect(!timer.isRunning)
        timer.skip()
        #expect(timer.phase == .focus)
    }

    @Test func resetRestoresFullDuration() {
        let timer = makeTimer()
        timer.start(now: t0)
        timer.pause(now: t0 + 300)
        timer.reset()
        #expect(timer.remaining == 25 * 60)
        #expect(timer.phase == .focus)
    }

    @Test(arguments: [(1500.0, "25:00"), (1499.2, "25:00"), (59.5, "01:00"), (0.0, "00:00"), (61, "01:01")])
    func format(seconds: TimeInterval, expected: String) {
        #expect(PomodoroTimer.format(seconds) == expected)
    }
}
