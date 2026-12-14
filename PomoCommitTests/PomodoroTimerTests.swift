import Foundation
import Testing
@testable import PomoCommit

@MainActor
struct PomodoroTimerTests {
    let t0 = Date(timeIntervalSinceReferenceDate: 0)

    @Test func startsAsStoppedFocusWithFullDuration() {
        let timer = PomodoroTimer()
        #expect(timer.phase == .focus)
        #expect(!timer.isRunning)
        #expect(timer.remaining == 25 * 60)
    }

    @Test func countsDownFromEndDate() {
        let timer = PomodoroTimer()
        timer.start(now: t0)
        timer.tick(now: t0 + 60)
        #expect(timer.remaining == 24 * 60)
        #expect(timer.phase == .focus)
    }

    @Test func pauseFreezesAndResumeContinues() {
        let timer = PomodoroTimer()
        timer.start(now: t0)
        timer.pause(now: t0 + 100)
        timer.tick(now: t0 + 1000)  // duraklatılmışken zaman geçer
        #expect(timer.remaining == 25 * 60 - 100)
        timer.start(now: t0 + 1000)
        timer.tick(now: t0 + 1010)
        #expect(timer.remaining == 25 * 60 - 110)
    }

    @Test func finishedFocusMovesToShortBreakAndStops() {
        let timer = PomodoroTimer()
        timer.start(now: t0)
        timer.tick(now: t0 + 25 * 60)
        #expect(timer.phase == .shortBreak)
        #expect(timer.completedFocuses == 1)
        #expect(!timer.isRunning)
        #expect(timer.remaining == 5 * 60)
    }

    @Test func longSleepStillEndsPhaseOnlyOnce() {
        let timer = PomodoroTimer()
        timer.start(now: t0)
        timer.tick(now: t0 + 3 * 3600)  // uykudan uyanış
        #expect(timer.phase == .shortBreak)
        #expect(timer.completedFocuses == 1)
    }

    @Test func everyFourthFocusGetsLongBreak() {
        let timer = PomodoroTimer()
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
        let timer = PomodoroTimer()
        timer.start(now: t0)
        timer.skip()
        #expect(timer.phase == .shortBreak)
        #expect(timer.completedFocuses == 0)
        #expect(!timer.isRunning)
        timer.skip()
        #expect(timer.phase == .focus)
    }

    @Test func resetRestoresFullDuration() {
        let timer = PomodoroTimer()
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
