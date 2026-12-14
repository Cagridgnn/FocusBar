import Foundation
import Observation

enum Phase: Equatable {
    case focus, shortBreak, longBreak
}

/// Pomodoro durum makinesi. Kalan süre saniye sayılarak değil `endDate`'ten hesaplanır,
/// böylece Mac uykudan uyanınca süre kaymaz. `now` parametreleri testte zamanı sürmek için.
@MainActor @Observable
final class PomodoroTimer {
    var focusDuration: TimeInterval = 25 * 60
    var shortBreakDuration: TimeInterval = 5 * 60
    var longBreakDuration: TimeInterval = 15 * 60
    var focusesPerLongBreak = 4

    private(set) var phase: Phase = .focus
    private(set) var completedFocuses = 0
    private(set) var endDate: Date?                // nil = çalışmıyor
    private var pausedRemaining: TimeInterval?     // nil = fazın tam süresi
    private(set) var now = Date()

    var isRunning: Bool { endDate != nil }

    var remaining: TimeInterval {
        if let endDate { return max(0, endDate.timeIntervalSince(now)) }
        return pausedRemaining ?? duration(of: phase)
    }

    func duration(of phase: Phase) -> TimeInterval {
        switch phase {
        case .focus: focusDuration
        case .shortBreak: shortBreakDuration
        case .longBreak: longBreakDuration
        }
    }

    func start(now: Date = .now) {
        guard endDate == nil else { return }
        self.now = now
        endDate = now.addingTimeInterval(remaining)
        pausedRemaining = nil
    }

    func pause(now: Date = .now) {
        guard let endDate else { return }
        self.now = now
        pausedRemaining = max(0, endDate.timeIntervalSince(now))
        self.endDate = nil
    }

    /// Mevcut fazı baştan alır, durdurur.
    func reset() {
        endDate = nil
        pausedRemaining = nil
    }

    /// Sonraki faza geçer; atlanan odak turu sayılmaz.
    func skip() {
        advance(completed: false)
    }

    /// Saniyede bir çağrılır; süre bittiyse fazı ilerletir.
    func tick(now: Date = .now) {
        self.now = now
        if let endDate, now >= endDate {
            advance(completed: true)
        }
    }

    private func advance(completed: Bool) {
        if phase == .focus {
            if completed { completedFocuses += 1 }
            phase = completed && completedFocuses % focusesPerLongBreak == 0 ? .longBreak : .shortBreak
        } else {
            phase = .focus
        }
        reset()
    }

    /// 1499.2 sn → "25:00" (yukarı yuvarlar, böylece 0:00 sadece bitişte görünür).
    static func format(_ interval: TimeInterval) -> String {
        let total = Int(interval.rounded(.up))
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}
