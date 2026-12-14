import Foundation
import Testing
@testable import FocusBar

@MainActor
struct TimerEffectsTests {
    private func makeTimer() -> PomodoroTimer {
        PomodoroTimer(defaults: UserDefaults(suiteName: "FocusBarTests-\(UUID())")!)
    }

    @Test func notificationScheduledOnStartAndCancelledOnStop() {
        let timer = makeTimer()
        let effects = TimerEffects()
        var ends: [Date?] = []
        effects.onEndDateChange = { end, _ in ends.append(end) }
        let t0 = Date(timeIntervalSince1970: 0)

        timer.start(now: t0); effects.sync(timer)
        timer.tick(now: t0.addingTimeInterval(timer.focusDuration)); effects.sync(timer)
        #expect(ends == [t0.addingTimeInterval(25 * 60), nil])
    }
}
