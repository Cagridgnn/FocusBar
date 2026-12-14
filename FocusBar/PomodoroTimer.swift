import Foundation
import Observation

enum Phase: Equatable {
    case focus, shortBreak, longBreak
}

/// Pomodoro durum makinesi. Kalan süre saniye sayılarak değil `endDate`'ten hesaplanır,
/// böylece Mac uykudan uyanınca süre kaymaz. `now` parametreleri testte zamanı sürmek için.
@MainActor @Observable
final class PomodoroTimer {
    private enum Key {
        static let focus = "focusDuration", shortBreak = "shortBreakDuration", longBreak = "longBreakDuration"
        static let log = "focusLog", autoStart = "autoStartNext"
    }

    @ObservationIgnored private let defaults: UserDefaults

    var focusDuration: TimeInterval { didSet { defaults.set(focusDuration, forKey: Key.focus) } }
    var shortBreakDuration: TimeInterval { didSet { defaults.set(shortBreakDuration, forKey: Key.shortBreak) } }
    var longBreakDuration: TimeInterval { didSet { defaults.set(longBreakDuration, forKey: Key.longBreak) } }
    var focusesPerLongBreak = 4
    /// Süre bitince sonraki faz kendiliğinden başlasın mı.
    var autoStartNext: Bool { didSet { defaults.set(autoStartNext, forKey: Key.autoStart) } }

    /// "yyyy-MM-dd" → o gün tamamlanan odak turu. Günde bir kayıt, büyümesi önemsiz.
    private(set) var focusLog: [String: Int] { didSet { defaults.set(focusLog, forKey: Key.log) } }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        focusDuration = defaults.object(forKey: Key.focus) as? TimeInterval ?? 25 * 60
        shortBreakDuration = defaults.object(forKey: Key.shortBreak) as? TimeInterval ?? 5 * 60
        longBreakDuration = defaults.object(forKey: Key.longBreak) as? TimeInterval ?? 15 * 60
        focusLog = defaults.dictionary(forKey: Key.log) as? [String: Int] ?? [:]
        autoStartNext = defaults.bool(forKey: Key.autoStart)
    }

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
            // Bitiş anından değil şimdiden başlar: uykudan dönünce turlar art arda "tamamlanmasın".
            if autoStartNext { start(now: now) }
        }
    }

    private func advance(completed: Bool) {
        if phase == .focus {
            if completed {
                completedFocuses += 1
                // Uykudan geç uyanılsa da tur, bittiği güne yazılır.
                focusLog[Self.dayKey(endDate ?? now), default: 0] += 1
            }
            phase = completed && completedFocuses % focusesPerLongBreak == 0 ? .longBreak : .shortBreak
        } else {
            phase = .focus
        }
        reset()
    }

    func focusCount(on date: Date) -> Int {
        focusLog[Self.dayKey(date)] ?? 0
    }

    /// `date` dahil son `count` gün, eskiden yeniye: grafik için.
    func recentDays(_ count: Int, endingAt date: Date) -> [(date: Date, count: Int)] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: date)
        return (0..<count).reversed()
            .compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }
            .map { ($0, focusCount(on: $0)) }
    }

    static func dayKey(_ date: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// 1499.2 sn → "25:00" (yukarı yuvarlar, böylece 0:00 sadece bitişte görünür).
    static func format(_ interval: TimeInterval) -> String {
        let total = Int(interval.rounded(.up))
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}
