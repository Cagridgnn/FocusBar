import Foundation

struct ContributionDay: Equatable {
    let date: String  // "yyyy-MM-dd", GitHub'ın döndüğü biçim
    let count: Int
}

/// GitHub takviminden bugünkü sayı, seri ve son 7 gün. `days` GitHub'daki gibi artan sırada ve boşluksuz.
struct ContributionStats: Equatable {
    let days: [ContributionDay]

    func count(on day: String) -> Int {
        days.last { $0.date == day }?.count ?? 0
    }

    /// Bugün henüz katkı yoksa seri bozulmuş sayılmaz, dünden geriye sayılır.
    func streak(today: String) -> Int {
        guard var i = days.lastIndex(where: { $0.date <= today }) else { return 0 }
        if days[i].date == today && days[i].count == 0 { i -= 1 }
        var streak = 0
        while i >= 0 && days[i].count > 0 {
            streak += 1
            i -= 1
        }
        return streak
    }

    func lastSevenDays(today: String) -> [ContributionDay] {
        Array(days.filter { $0.date <= today }.suffix(7))
    }
}
