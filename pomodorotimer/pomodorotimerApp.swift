import AppKit
import SwiftUI
@preconcurrency import UserNotifications

@main
struct pomodorotimerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var preferences: TimerPreferences
    @StateObject private var timerModel: DialTimerModel

    init() {
        let preferences = TimerPreferences()
        _preferences = StateObject(wrappedValue: preferences)
        _timerModel = StateObject(wrappedValue: DialTimerModel(preferences: preferences))
    }

    var body: some Scene {
        MenuBarExtra {
            TimerPopoverView(model: timerModel, preferences: preferences)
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
