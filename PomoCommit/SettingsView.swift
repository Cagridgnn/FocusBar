import ServiceManagement
import SwiftUI

struct SettingsView: View {
    @Bindable var timer: PomodoroTimer
    let github: GitHubService
    @State private var launchAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginError: String?
    @AppStorage(GitHubService.usernameKey) private var username = ""
    @State private var token = ""
    @State private var tokenSaved = false

    var body: some View {
        Form {
            Section("Süreler") {
                minutes("Odak", $timer.focusDuration)
                minutes("Kısa mola", $timer.shortBreakDuration)
                minutes("Uzun mola", $timer.longBreakDuration)
            }
            Section("GitHub") {
                TextField("Kullanıcı adı", text: $username)
                SecureField(tokenSaved ? "Token kayıtlı (değiştirmek için yaz)" : "Token", text: $token)
                HStack {
                    Button("Kaydet") { saveToken() }
                    if tokenSaved {
                        Button("Token'ı sil", role: .destructive) {
                            github.keychain.delete()
                            tokenSaved = false
                            Task { await github.refresh() }
                        }
                    }
                }
                if let error = github.errorMessage {
                    Text(error).font(.caption).foregroundStyle(.secondary)
                }
            }
            Section {
                Toggle("Oturum açılışında başlat", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, enabled in setLaunchAtLogin(enabled) }
                if let loginError {
                    Text(loginError).font(.caption).foregroundStyle(.red)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 360)
        .onAppear { tokenSaved = github.keychain.read() != nil }
    }

    private func saveToken() {
        let trimmed = token.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty {
            tokenSaved = github.keychain.save(trimmed)
            token = ""  // görünür alanda tutma
        }
        Task { await github.refresh() }
    }

    private func minutes(_ title: String, _ seconds: Binding<TimeInterval>) -> some View {
        Stepper(
            "\(title): \(Int(seconds.wrappedValue / 60)) dk",
            value: Binding(get: { seconds.wrappedValue / 60 }, set: { seconds.wrappedValue = $0 * 60 }),
            in: 1...120
        )
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            loginError = nil
        } catch {
            loginError = error.localizedDescription
        }
    }
}
