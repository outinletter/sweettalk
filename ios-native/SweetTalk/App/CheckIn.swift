import Foundation
import UserNotifications

/// 4일 동안 대화가 없으면 마지막 대화 상대가 한 번 안부를 보내는 로컬 알림.
enum CheckIn {
    struct Pending: Codable { var personaId: String; var text: String; var due: Date }
    static let identifier = "check-in"
    private static let delay: TimeInterval = 4 * 24 * 60 * 60

    static var enabled: Bool {
        get { UserDefaults.standard.bool(forKey: "checkInEnabled") }
        set { UserDefaults.standard.set(newValue, forKey: "checkInEnabled") }
    }
    private static var pending: Pending? {
        get { UserDefaults.standard.data(forKey: "checkInPending").flatMap { try? JSONDecoder().decode(Pending.self, from: $0) } }
        set { UserDefaults.standard.set(newValue.flatMap { try? JSONEncoder().encode($0) }, forKey: "checkInPending") }
    }

    /// 권한이 거부되면 false.
    static func enable(for persona: Persona) async -> Bool {
        let granted = (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
        enabled = granted
        if granted { schedule(for: persona) }
        return granted
    }

    static func schedule(for persona: Persona) {
        guard enabled else { return }
        let next = Pending(personaId: persona.id, text: L("잘 지내고 있어? 편할 때 이야기해 줘."), due: Date().addingTimeInterval(delay))
        pending = next
        let content = UNMutableNotificationContent()
        content.title = "\(persona.name.prefix(60)) · AI"
        content.body = next.text
        content.sound = .default
        content.userInfo = ["personaId": persona.id]
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: delay, repeats: false)
        UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: identifier, content: content, trigger: trigger))
    }

    static func cancel(personaId: String? = nil) {
        if let personaId, pending?.personaId != personaId { return }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
        pending = nil
        if personaId == nil { enabled = false }
    }

    static func takeDue() -> Pending? {
        guard enabled, let value = pending, value.due <= Date() else { return nil }
        pending = nil
        return value
    }
}
