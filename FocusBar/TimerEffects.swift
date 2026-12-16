import Foundation

/// Zamanlayıcıdaki değişimleri yan etkilere çevirir. Başlatan ister menü, ister Kestirmeler,
/// ister süre bitişi olsun, bildirim tek yerden kurulur/iptal edilir.
@MainActor
final class TimerEffects {
    var onEndDateChange: (Date?, Phase) -> Void = { _, _ in }

    private var lastEndDate: Date?

    func sync(_ timer: PomodoroTimer) {
        if timer.endDate != lastEndDate {
            let finished = lastEndDate.map { $0 <= timer.now } ?? false
            lastEndDate = timer.endDate
            // Süre doldu: kurulu bildirim gösterilecek, iptal edilmemeli.
            if timer.endDate == nil && finished { return }
            onEndDateChange(timer.endDate, timer.phase)
        }
    }
}
