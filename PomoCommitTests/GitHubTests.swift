import Foundation
import Testing
@testable import PomoCommit

struct GitHubParseTests {
    // GitHub GraphQL yanıtının kısaltılmış hali; CI'da gerçek token kullanılmaz.
    let sample = """
    {"data":{"user":{"contributionsCollection":{"contributionCalendar":{"weeks":[
      {"contributionDays":[{"date":"2026-12-06","contributionCount":0},{"date":"2026-12-07","contributionCount":3},
                           {"date":"2026-12-08","contributionCount":1},{"date":"2026-12-09","contributionCount":0},
                           {"date":"2026-12-10","contributionCount":2},{"date":"2026-12-11","contributionCount":5},
                           {"date":"2026-12-12","contributionCount":4}]},
      {"contributionDays":[{"date":"2026-12-13","contributionCount":1},{"date":"2026-12-14","contributionCount":0}]}
    ]}}}}}
    """

    @Test func parsesDaysInOrder() throws {
        let days = try GitHubService.parse(Data(sample.utf8))
        #expect(days.count == 9)
        #expect(days.first == ContributionDay(date: "2026-12-06", count: 0))
        #expect(days.last == ContributionDay(date: "2026-12-14", count: 0))
    }

    @Test func apiErrorIsSurfaced() {
        let json = #"{"data":{"user":null},"errors":[{"message":"Could not resolve to a User with the login of 'x'."}]}"#
        #expect(throws: GitHubError.api("Could not resolve to a User with the login of 'x'.")) {
            try GitHubService.parse(Data(json.utf8))
        }
    }

    @Test func missingUserWithoutErrors() {
        #expect(throws: GitHubError.api("Kullanıcı bulunamadı.")) {
            try GitHubService.parse(Data(#"{"data":{"user":null}}"#.utf8))
        }
    }

    @Test func statsFromSample() throws {
        let stats = ContributionStats(days: try GitHubService.parse(Data(sample.utf8)))
        // Bugün (14) 0 katkı: seri dünden sayılır → 13,12,11,10 = 4 gün.
        #expect(stats.count(on: "2026-12-14") == 0)
        #expect(stats.streak(today: "2026-12-14") == 4)
        // 13'ü bugün kabul edersek de 4 (13 dahil).
        #expect(stats.streak(today: "2026-12-13") == 4)
        #expect(stats.streak(today: "2026-12-09") == 2)  // 09 boş → 08, 07
        #expect(stats.streak(today: "2026-12-06") == 0)  // ilk gün boş, öncesi yok
        #expect(stats.streak(today: "2026-12-08") == 2)
        #expect(stats.lastSevenDays(today: "2026-12-14").map(\.date).first == "2026-12-08")
        #expect(stats.lastSevenDays(today: "2026-12-14").count == 7)
    }

    @Test func emptyStats() {
        let stats = ContributionStats(days: [])
        #expect(stats.streak(today: "2026-12-14") == 0)
        #expect(stats.count(on: "2026-12-14") == 0)
        #expect(stats.lastSevenDays(today: "2026-12-14").isEmpty)
    }

    @Test func errorMessages() {
        #expect(GitHubService.message(for: URLError(.notConnectedToInternet)) == "İnternet bağlantısı yok.")
        #expect(GitHubService.message(for: URLError(.timedOut)) == "İnternet bağlantısı yok.")
        #expect(GitHubService.message(for: GitHubError.unauthorized) == GitHubError.unauthorized.localizedDescription)
        #expect(GitHubService.message(for: URLError(.badServerResponse)) == "GitHub verisi alınamadı.")
        let decoding = Result { try GitHubService.parse(Data("çöp".utf8)) }
        if case .failure(let error) = decoding {
            #expect(GitHubService.message(for: error) == "GitHub'dan beklenmedik yanıt geldi.")
        } else {
            Issue.record("bozuk JSON hata vermeliydi")
        }
    }

    @Test @MainActor func refreshWithoutCredentialsShowsHint() async {
        let service = GitHubService(
            keychain: KeychainStore(service: "PomoCommitTests-\(UUID())", account: "none"),
            defaults: UserDefaults(suiteName: "PomoCommitTests-\(UUID())")!
        )
        await service.refresh()
        #expect(service.stats == nil)
        #expect(service.errorMessage == GitHubError.missingCredentials.localizedDescription)
    }

    @Test func keychainRoundTrip() {
        let store = KeychainStore(service: "PomoCommitTests-\(UUID())", account: "test")
        defer { store.delete() }
        #expect(store.read() == nil)
        #expect(store.save("abc"))
        #expect(store.read() == "abc")
        #expect(store.save("def"))  // var olanı günceller
        #expect(store.read() == "def")
        #expect(store.delete())
        #expect(store.read() == nil)
    }
}
