import AppKit
import SwiftUI

@MainActor
final class TimerPreferences: ObservableObject {
    private enum Keys {
        static let completionSound = "completionSound"
        static let accentColor = "accentColor"
    }

    @Published var completionSound: CompletionSound {
        didSet {
            UserDefaults.standard.set(completionSound.rawValue, forKey: Keys.completionSound)
        }
    }

    @Published var accentColor: TimerAccentColor {
        didSet {
            UserDefaults.standard.set(accentColor.rawValue, forKey: Keys.accentColor)
        }
    }

    init() {
        let defaults = UserDefaults.standard

        if
            let rawSound = defaults.string(forKey: Keys.completionSound),
            let savedSound = CompletionSound(rawValue: rawSound)
        {
            completionSound = savedSound
        } else {
            completionSound = .systemDefault
        }

        if
            let rawColor = defaults.string(forKey: Keys.accentColor),
            let savedColor = TimerAccentColor(rawValue: rawColor)
        {
            accentColor = savedColor
        } else {
            accentColor = .green
        }
    }
}

enum CompletionSound: String, CaseIterable, Identifiable {
    case systemDefault
    case glass
    case ping
    case pop
    case tink
    case basso

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .systemDefault:
            return "System Default"
        case .glass:
            return "Glass"
        case .ping:
            return "Ping"
        case .pop:
            return "Pop"
        case .tink:
            return "Tink"
        case .basso:
            return "Basso"
        }
    }

    var soundName: String? {
        switch self {
        case .systemDefault:
            return nil
        case .glass:
            return "Glass"
        case .ping:
            return "Ping"
        case .pop:
            return "Pop"
        case .tink:
            return "Tink"
        case .basso:
            return "Basso"
        }
    }

    func playPreview() {
        guard let soundName else {
            NSSound.beep()
            return
        }

        if NSSound(named: soundName)?.play() != true {
            NSSound.beep()
        }
    }
}

enum TimerAccentColor: String, CaseIterable, Identifiable {
    case green
    case purple
    case blue
    case red
    case orange

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .green:
            return "Green"
        case .purple:
            return "Purple"
        case .blue:
            return "Blue"
        case .red:
            return "Red"
        case .orange:
            return "Orange"
        }
    }

    var color: Color {
        switch self {
        case .green:
            return Color(red: 0.62, green: 0.76, blue: 0.52)
        case .purple:
            return Color(red: 0.72, green: 0.62, blue: 0.86)
        case .blue:
            return Color(red: 0.56, green: 0.72, blue: 0.88)
        case .red:
            return Color(red: 0.90, green: 0.55, blue: 0.55)
        case .orange:
            return Color(red: 0.92, green: 0.66, blue: 0.42)
        }
    }
}
