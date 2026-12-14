import Foundation
import Observation

enum GitHubError: LocalizedError, Equatable {
    case missingCredentials
    case unauthorized
    case http(Int)
    case api(String)

    var errorDescription: String? {
        switch self {
        case .missingCredentials: "Ayarlar'dan GitHub kullanıcı adı ve token gir."
        case .unauthorized: "Token geçersiz ya da süresi dolmuş; Ayarlar'dan yenile."
        case .http(let code): "GitHub yanıt vermedi (HTTP \(code))."
        case .api(let message): message
        }
    }
}

/// GitHub GraphQL'den katkı takvimini çeker.
@MainActor @Observable
final class GitHubService {
    static let usernameKey = "githubUsername"

    private(set) var stats: ContributionStats?
    private(set) var errorMessage: String?

    @ObservationIgnored let keychain: KeychainStore
    @ObservationIgnored private let defaults: UserDefaults

    init(keychain: KeychainStore = KeychainStore(), defaults: UserDefaults = .standard) {
        self.keychain = keychain
        self.defaults = defaults
    }

    func refresh() async {
        do {
            guard let username = defaults.string(forKey: Self.usernameKey), !username.isEmpty,
                  let token = keychain.read(), !token.isEmpty else { throw GitHubError.missingCredentials }
            stats = ContributionStats(days: try await fetch(username: username, token: token))
            errorMessage = nil
        } catch {
            if error is GitHubError { stats = nil }  // ağ hatasında eski veri kalsın
            errorMessage = Self.message(for: error)
        }
    }

    nonisolated static func message(for error: Error) -> String {
        if let error = error as? GitHubError { return error.localizedDescription }
        if let error = error as? URLError {
            switch error.code {
            case .notConnectedToInternet, .networkConnectionLost, .timedOut,
                 .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed:
                return "İnternet bağlantısı yok."
            default: break
            }
        }
        if error is DecodingError { return "GitHub'dan beklenmedik yanıt geldi." }
        return "GitHub verisi alınamadı."
    }

    private func fetch(username: String, token: String) async throws -> [ContributionDay] {
        let now = Date()
        // shortcut: API en fazla 1 yıllık aralık veriyor; 364 günden uzun seri kırpılır.
        let from = now.addingTimeInterval(-364 * 24 * 3600)
        let iso = ISO8601DateFormatter()
        struct Body: Encodable {
            let query: String
            let variables: [String: String]
        }
        var request = URLRequest(url: URL(string: "https://api.github.com/graphql")!)
        request.httpMethod = "POST"
        request.setValue("bearer \(token)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONEncoder().encode(Body(
            query: Self.query,
            variables: ["login": username, "from": iso.string(from: from), "to": iso.string(from: now)]
        ))

        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        if status == 401 { throw GitHubError.unauthorized }
        guard status == 200 else { throw GitHubError.http(status) }
        return try Self.parse(data)
    }

    static let query = """
    query($login: String!, $from: DateTime!, $to: DateTime!) {
      user(login: $login) {
        contributionsCollection(from: $from, to: $to) {
          contributionCalendar {
            weeks { contributionDays { date contributionCount } }
          }
        }
      }
    }
    """

    nonisolated static func parse(_ data: Data) throws -> [ContributionDay] {
        struct Day: Decodable { let date: String; let contributionCount: Int }
        struct Week: Decodable { let contributionDays: [Day] }
        struct Calendar: Decodable { let weeks: [Week] }
        struct Collection: Decodable { let contributionCalendar: Calendar }
        struct User: Decodable { let contributionsCollection: Collection }
        struct Payload: Decodable { let user: User? }
        struct APIError: Decodable { let message: String }
        struct Response: Decodable { let data: Payload?; let errors: [APIError]? }

        let response = try JSONDecoder().decode(Response.self, from: data)
        if let message = response.errors?.first?.message { throw GitHubError.api(message) }
        guard let user = response.data?.user else { throw GitHubError.api("Kullanıcı bulunamadı.") }
        return user.contributionsCollection.contributionCalendar.weeks
            .flatMap(\.contributionDays)
            .map { ContributionDay(date: $0.date, count: $0.contributionCount) }
    }
}
