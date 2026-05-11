import AppKit
import Foundation
import SwiftUI
@preconcurrency import UserNotifications

@MainActor
final class DialTimerModel: ObservableObject {
    enum State {
        case stopped
        case running
        case paused
        case completed
    }

    static let minimumMinutes = 0
    static let maximumMinutes = 60

    @Published private(set) var selectedMinutes = 25
    @Published private(set) var remainingSeconds = 25 * 60
    @Published private(set) var state: State = .stopped

    private var endDate: Date?
    private var ticker: Timer?
    private let preferences: TimerPreferences

    init(preferences: TimerPreferences) {
        self.preferences = preferences
    }

    var isRunning: Bool {
        state == .running
    }

    var isActive: Bool {
        state == .running || state == .paused
    }

    var canStop: Bool {
        state == .running || state == .paused
    }

    var canStart: Bool {
        selectedMinutes > 0 || remainingSeconds > 0
    }

    var menuBarTitle: String {
        switch state {
        case .running, .paused, .completed:
            return Self.format(seconds: remainingSeconds)
        case .stopped:
            return Self.format(seconds: selectedMinutes * 60)
        }
    }

    var remainingTitle: String {
        Self.format(seconds: remainingSeconds)
    }

    var dialMinutes: Double {
        switch state {
        case .running, .paused:
            return Double(remainingSeconds) / 60.0
        case .stopped:
            return Double(selectedMinutes)
        case .completed:
            return Double(remainingSeconds) / 60.0
        }
    }

    func setMinutes(_ minutes: Int) {
        guard !isActive else { return }
        let clamped = Self.clamp(minutes)
        selectedMinutes = clamped
        remainingSeconds = clamped * 60
        state = .stopped
    }

    func adjustMinutes(by delta: Int) {
        setMinutes(selectedMinutes + delta)
    }

    func toggleStartPause() {
        if state == .running {
            pause()
        } else {
            start()
        }
    }

    func start() {
        guard canStart else { return }

        if state == .stopped || state == .completed {
            remainingSeconds = selectedMinutes * 60
        }

        guard remainingSeconds > 0 else { return }

        state = .running
        endDate = Date().addingTimeInterval(TimeInterval(remainingSeconds))
        startTicker()
    }

    func pause() {
        guard state == .running else { return }
        updateRemainingSeconds()
        state = .paused
        stopTicker()
    }

    func stop() {
        guard canStop else { return }
        stopTicker()
        endDate = nil
        let resetMinutes = preferences.completionResetMinutes
        selectedMinutes = resetMinutes
        remainingSeconds = resetMinutes * 60
        state = .stopped
    }

    func reset() {
        stopTicker()
        endDate = nil
        remainingSeconds = selectedMinutes * 60
        state = .stopped
    }

    private func startTicker() {
        stopTicker()
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick()
            }
        }
        timer.tolerance = 0.1
        ticker = timer
        RunLoop.main.add(timer, forMode: .common)
        tick()
    }

    private func stopTicker() {
        ticker?.invalidate()
        ticker = nil
    }

    private func tick() {
        guard state == .running else { return }
        updateRemainingSeconds()

        if remainingSeconds <= 0 {
            complete()
        }
    }

    private func updateRemainingSeconds() {
        guard let endDate else { return }
        remainingSeconds = max(0, Int(ceil(endDate.timeIntervalSinceNow)))
    }

    private func complete() {
        let completedMinutes = selectedMinutes
        let resetMinutes = preferences.completionResetMinutes
        stopTicker()
        endDate = nil
        selectedMinutes = resetMinutes
        remainingSeconds = resetMinutes * 60
        state = .stopped
        notifyCompletion(completedMinutes: completedMinutes)
    }

    private func notifyCompletion(completedMinutes: Int) {
        let completionSound = preferences.completionSound
        Self.playCompletionSound(completionSound)

        let notificationCenter = UNUserNotificationCenter.current()
        notificationCenter.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional:
                Self.deliverUserNotification(
                    completedMinutes: completedMinutes,
                    completionSound: completionSound
                )
            case .notDetermined:
                notificationCenter.requestAuthorization(options: [.alert, .sound]) { granted, _ in
                    if granted {
                        Self.deliverUserNotification(
                            completedMinutes: completedMinutes,
                            completionSound: completionSound
                        )
                    } else {
                        Self.deliverFallbackNotification(
                            completedMinutes: completedMinutes,
                            completionSound: completionSound
                        )
                    }
                }
            case .denied:
                Self.deliverFallbackNotification(
                    completedMinutes: completedMinutes,
                    completionSound: completionSound
                )
            @unknown default:
                Self.deliverFallbackNotification(
                    completedMinutes: completedMinutes,
                    completionSound: completionSound
                )
            }
        }
    }

    private nonisolated static func deliverUserNotification(
        completedMinutes: Int,
        completionSound: CompletionSound
    ) {
        let content = UNMutableNotificationContent()
        content.title = "타이머가 끝났습니다"
        content.body = "\(completedMinutes)분 타이머가 완료되었습니다."
        content.sound = nil

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request) { error in
            if error != nil {
                Self.deliverFallbackNotification(
                    completedMinutes: completedMinutes,
                    completionSound: completionSound
                )
            }
        }
    }

    private nonisolated static func deliverFallbackNotification(
        completedMinutes: Int,
        completionSound: CompletionSound
    ) {
        DispatchQueue.main.async {
            let notification = NSUserNotification()
            notification.title = "타이머가 끝났습니다"
            notification.informativeText = "\(completedMinutes)분 타이머가 완료되었습니다."
            notification.soundName = nil

            NSUserNotificationCenter.default.deliver(notification)
        }
    }

    private nonisolated static func playCompletionSound(_ completionSound: CompletionSound) {
        DispatchQueue.main.async {
            guard let soundName = completionSound.soundName else {
                NSSound.beep()
                return
            }

            if NSSound(named: soundName)?.play() != true {
                NSSound.beep()
            }
        }
    }

    private static func clamp(_ minutes: Int) -> Int {
        min(max(minutes, minimumMinutes), maximumMinutes)
    }

    static func format(seconds: Int) -> String {
        let clamped = max(0, seconds)
        return String(format: "%02d:%02d", clamped / 60, clamped % 60)
    }
}
