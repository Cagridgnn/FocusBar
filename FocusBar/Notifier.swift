import Foundation
import UserNotifications

/// Faz başlarken bitiş anına yerel bildirim kurar; duraklatınca/sıfırlayınca iptal eder.
enum Notifier {
    private static let id = "phaseEnd"
    private static var center: UNUserNotificationCenter { .current() }

    static func requestPermission() {
        center.requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    static func schedule(at date: Date, phase: Phase) {
        let content = UNMutableNotificationContent()
        content.title = phase == .focus ? "Odak bitti" : "Mola bitti"
        content.body = phase == .focus ? "Mola zamanı." : "Yeni odak turuna hazır mısın?"
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, date.timeIntervalSinceNow), repeats: false)
        center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }

    static func cancel() {
        center.removePendingNotificationRequests(withIdentifiers: [id])
    }
}

/// Menü penceresi açıkken de bildirim banner olarak görünsün.
final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }
}
