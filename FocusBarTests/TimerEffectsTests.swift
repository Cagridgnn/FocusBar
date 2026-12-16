import Foundation
import Testing
@testable import FocusBar

@MainActor @Suite(.serialized)
struct TimerEffectsTests {
    private func makeTimer() -> PomodoroTimer {
        let defaults = UserDefaults(suiteName: "FocusBarTests.Effects")!
        defaults.removePersistentDomain(forName: "FocusBarTests.Effects")
        return PomodoroTimer(defaults: defaults)
    }

    @Test func notificationNotCancelledWhenPhaseFinishes() {
        let timer = makeTimer()
        let effects = TimerEffects()
        var ends: [Date?] = []
        effects.onEndDateChange = { end, _ in ends.append(end) }
        let t0 = Date(timeIntervalSince1970: 0)

        timer.start(now: t0); effects.sync(timer)
        timer.tick(now: t0.addingTimeInterval(timer.focusDuration)); effects.sync(timer)
        #expect(ends == [t0.addingTimeInterval(25 * 60)])
    }

    @Test func notificationCancelledOnPause() {
        let timer = makeTimer()
        let effects = TimerEffects()
        var ends: [Date?] = []
        effects.onEndDateChange = { end, _ in ends.append(end) }
        let t0 = Date(timeIntervalSince1970: 0)

        timer.start(now: t0); effects.sync(timer)
        timer.pause(now: t0.addingTimeInterval(60)); effects.sync(timer)
        #expect(ends == [t0.addingTimeInterval(25 * 60), nil])
    }
}
