import AppKit
import SwiftUI

struct SettingsView: View {
    @ObservedObject var preferences: TimerPreferences

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            header

            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    Label("항상 위에 표시", systemImage: "macwindow.on.rectangle")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.timerInk)

                    Spacer()

                    Toggle("", isOn: $preferences.alwaysFloating)
                        .labelsHidden()
                        .toggleStyle(.switch)
                }

                Divider()
                    .overlay(Color.timerInk.opacity(0.16))

                VStack(alignment: .leading, spacing: 8) {
                    Label("완료 후 돌아갈 시간", systemImage: "arrow.counterclockwise")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.timerInk)

                    HStack(spacing: 8) {
                        TextField("", value: completionResetMinutesBinding, format: .number)
                            .textFieldStyle(.roundedBorder)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 58)

                        Text("분")
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(Color.timerInk.opacity(0.72))

                        Stepper("", value: completionResetMinutesBinding, in: 0...60)
                            .labelsHidden()

                        Spacer()

                        Text("0-60")
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundStyle(Color.timerInk.opacity(0.54))
                    }
                }

                Divider()
                    .overlay(Color.timerInk.opacity(0.16))

                VStack(alignment: .leading, spacing: 8) {
                    Label("완료 소리", systemImage: "bell.fill")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.timerInk)

                    HStack(spacing: 10) {
                        Picker("", selection: $preferences.completionSound) {
                            ForEach(CompletionSound.allCases) { sound in
                                Text(sound.title).tag(sound)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Button {
                            preferences.completionSound.playPreview()
                        } label: {
                            Image(systemName: "speaker.wave.2.fill")
                                .frame(width: 28, height: 28)
                        }
                        .buttonStyle(.plain)
                        .background(Color.timerFace, in: Circle())
                        .overlay(
                            Circle()
                                .stroke(Color.timerInk.opacity(0.12), lineWidth: 1)
                        )
                        .help("미리 듣기")
                    }
                }

                Divider()
                    .overlay(Color.timerInk.opacity(0.16))

                VStack(alignment: .leading, spacing: 12) {
                    Label("색깔", systemImage: "paintpalette.fill")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(Color.timerInk)

                    HStack(spacing: 12) {
                        ForEach(TimerAccentColor.allCases) { option in
                            colorButton(for: option)
                        }
                    }
                }
            }
            .padding(18)
            .background(Color.timerFace, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.timerInk.opacity(0.10), lineWidth: 1)
            )
        }
        .padding(22)
        .frame(width: 380)
        .background(Color.timerCream)
        .background(SettingsWindowLevelConfigurator())
    }

    private var completionResetMinutesBinding: Binding<Int> {
        Binding {
            preferences.completionResetMinutes
        } set: { newValue in
            preferences.completionResetMinutes = min(
                max(newValue, DialTimerModel.minimumMinutes),
                DialTimerModel.maximumMinutes
            )
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(preferences.accentColor.color)
                    .frame(width: 42, height: 42)

                Circle()
                    .fill(Color.timerFace)
                    .frame(width: 16, height: 16)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Settings")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.timerInk)

                Text("pomodorotimer")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.timerInk.opacity(0.62))
            }

            Spacer()
        }
    }

    private func colorButton(for option: TimerAccentColor) -> some View {
        Button {
            preferences.accentColor = option
        } label: {
            ZStack {
                Circle()
                    .fill(option.color)
                    .frame(width: 34, height: 34)

                if preferences.accentColor == option {
                    Circle()
                        .stroke(Color.timerInk, lineWidth: 2)
                        .frame(width: 42, height: 42)

                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.timerInk)
                }
            }
            .frame(width: 46, height: 46)
        }
        .buttonStyle(.plain)
        .help(option.title)
    }
}

private struct SettingsWindowLevelConfigurator: NSViewRepresentable {
    func makeNSView(context: Context) -> ConfiguringView {
        ConfiguringView()
    }

    func updateNSView(_ nsView: ConfiguringView, context: Context) {
        nsView.configureWindow()
    }

    final class ConfiguringView: NSView {
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            configureWindow()
        }

        func configureWindow() {
            DispatchQueue.main.async { [weak self] in
                guard let window = self?.window else { return }

                window.level = .screenSaver
                window.collectionBehavior = [
                    .canJoinAllSpaces,
                    .fullScreenAuxiliary,
                    .ignoresCycle,
                    .stationary
                ]
                window.orderFrontRegardless()
            }
        }
    }
}
