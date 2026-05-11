import AppKit
import SwiftUI

struct TimerPopoverView: View {
    @ObservedObject var model: DialTimerModel
    @ObservedObject var preferences: TimerPreferences

    var body: some View {
        VStack(spacing: 16) {
            DialTimerView(model: model, preferences: preferences)
                .frame(width: 260, height: 260)

            HStack(spacing: 8) {
                Button(model.isRunning ? "Pause" : "Start") {
                    model.toggleStartPause()
                }
                .keyboardShortcut(.space, modifiers: [])
                .buttonStyle(.borderedProminent)
                .disabled(!model.canStart)

                Button("Stop") {
                    model.stop()
                }
                .buttonStyle(.bordered)
                .disabled(!model.canStop)

            }

            HStack(spacing: 18) {
                SettingsLink {
                    Text("Settings")
                }
                .keyboardShortcut(",", modifiers: .command)

                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
        }
        .padding(18)
        .frame(width: 320)
        .background(Color.timerCream)
    }
}

extension Color {
    static let timerCream = Color(red: 0.96, green: 0.91, blue: 0.82)
    static let timerFace = Color(red: 0.99, green: 0.96, blue: 0.88)
    static let timerInk = Color(red: 0.13, green: 0.12, blue: 0.10)
    static let timerGreen = Color(red: 0.55, green: 0.70, blue: 0.42)
}
