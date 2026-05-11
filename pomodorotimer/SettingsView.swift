import SwiftUI

struct SettingsView: View {
    @ObservedObject var preferences: TimerPreferences

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            header

            VStack(alignment: .leading, spacing: 16) {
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
