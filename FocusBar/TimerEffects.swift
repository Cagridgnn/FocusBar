import Foundation

/// Zamanlayıcıdaki değişimleri yan etkilere çevirir. Başlatan ister menü, ister Kestirmeler,
/// ister süre bitişi olsun, bildirim tek yerden kurulur/iptal edilir.
@MainActor
final class TimerEffects {
    var onEndDateChange: (Date?, Phase) -> Void = { _, _ in }

    private var lastEndDate: Date?

    func sync(_ timer: PomodoroTimer) {
        if timer.endDate != lastEndDate {
            lastEndDate = timer.endDate
            onEndDateChange(timer.endDate, timer.phase)
        }
    }
}
