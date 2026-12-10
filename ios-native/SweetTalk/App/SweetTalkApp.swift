import SwiftUI
import UserNotifications

final class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    var onOpen: ((String) -> Void)? {
        didSet { if let id = launchPersona { launchPersona = nil; onOpen?(id) } }
    }
    private var launchPersona: String?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    @MainActor
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        guard let id = response.notification.request.content.userInfo["personaId"] as? String else { return }
        if let onOpen { onOpen(id) } else { launchPersona = id }
    }
}

@main
struct SweetTalkApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @Environment(\.scenePhase) private var scenePhase
    @State private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            Group {
                if store.consented {
                    RootView()
                } else {
                    WelcomeView()
                }
            }
            .environment(store)
            .environment(\.locale, AppLanguage.current.locale)
            .onAppear {
                delegate.onOpen = { store.receiveCheckIn(open: $0) }
                store.receiveCheckIn()
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { store.receiveCheckIn() } else { store.save() }
        }
    }
}
