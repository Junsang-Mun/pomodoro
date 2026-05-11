import AppKit
import SwiftUI
@preconcurrency import UserNotifications

@main
struct pomodorotimerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var preferences: TimerPreferences
    @StateObject private var timerModel: DialTimerModel
    @StateObject private var floatingCoordinator: FloatingTimerCoordinator

    init() {
        let preferences = TimerPreferences()
        let timerModel = DialTimerModel(preferences: preferences)
        _preferences = StateObject(wrappedValue: preferences)
        _timerModel = StateObject(wrappedValue: timerModel)
        _floatingCoordinator = StateObject(
            wrappedValue: FloatingTimerCoordinator(model: timerModel, preferences: preferences)
        )
    }

    var body: some Scene {
        MenuBarExtra {
            TimerPopoverView(model: timerModel, preferences: preferences)
                .onAppear {
                    floatingCoordinator.sync()
                }
        } label: {
            Text(timerModel.menuBarTitle)
                .monospacedDigit()
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView(preferences: preferences)
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate, NSUserNotificationCenterDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        let notificationCenter = UNUserNotificationCenter.current()
        notificationCenter.delegate = self
        notificationCenter.requestAuthorization(options: [.alert, .sound]) { _, _ in }

        NSUserNotificationCenter.default.delegate = self
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .list, .sound])
    }

    func userNotificationCenter(
        _ center: NSUserNotificationCenter,
        shouldPresent notification: NSUserNotification
    ) -> Bool {
        true
    }
}
