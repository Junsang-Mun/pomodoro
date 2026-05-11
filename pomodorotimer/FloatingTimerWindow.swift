import AppKit
import Combine
import SwiftUI

struct FloatingTimerView: View {
    @ObservedObject var model: DialTimerModel
    @ObservedObject var preferences: TimerPreferences

    var body: some View {
        VStack(spacing: 12) {
            DialTimerView(model: model, preferences: preferences)
                .frame(width: 180, height: 180)

            HStack(spacing: 6) {
                Button(model.isRunning ? "Pause" : "Start") {
                    model.toggleStartPause()
                }
                .buttonStyle(.borderedProminent)
                .disabled(!model.canStart)

                Button("Stop") {
                    model.stop()
                }
                .buttonStyle(.bordered)
                .disabled(!model.canStop)

            }
        }
        .padding(16)
        .frame(width: 230)
        .background(Color.timerCream)
    }
}

@MainActor
final class FloatingTimerWindowController: NSObject, NSWindowDelegate {
    private var panel: NSPanel?
    private var closeHandler: (() -> Void)?

    func show(
        model: DialTimerModel,
        preferences: TimerPreferences,
        onClose: @escaping () -> Void
    ) {
        if let panel {
            panel.makeKeyAndOrderFront(nil)
            NSApplication.shared.activate(ignoringOtherApps: true)
            return
        }

        let hostingController = NSHostingController(
            rootView: FloatingTimerView(model: model, preferences: preferences)
        )
        let panel = NSPanel(contentViewController: hostingController)
        panel.title = "pomodorotimer"
        panel.styleMask = [.titled, .closable, .fullSizeContentView]
        panel.titleVisibility = .hidden
        panel.titlebarAppearsTransparent = true
        panel.isMovableByWindowBackground = true
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.level = .screenSaver
        panel.collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary,
            .ignoresCycle,
            .stationary
        ]
        panel.delegate = self
        panel.setContentSize(NSSize(width: 230, height: 250))
        panel.center()

        closeHandler = onClose
        self.panel = panel
        panel.makeKeyAndOrderFront(nil)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    func hide() {
        closeHandler = nil
        panel?.close()
        panel = nil
    }

    func windowWillClose(_ notification: Notification) {
        panel = nil
        closeHandler?()
        closeHandler = nil
    }
}

@MainActor
final class FloatingTimerCoordinator: ObservableObject {
    private let model: DialTimerModel
    private let preferences: TimerPreferences
    private let controller = FloatingTimerWindowController()
    private var cancellables = Set<AnyCancellable>()

    init(model: DialTimerModel, preferences: TimerPreferences) {
        self.model = model
        self.preferences = preferences

        preferences.$alwaysFloating
            .removeDuplicates()
            .sink { [weak self] enabled in
                Task { @MainActor in
                    self?.setFloatingEnabled(enabled)
                }
            }
            .store(in: &cancellables)

        Task { @MainActor in
            setFloatingEnabled(preferences.alwaysFloating)
        }
    }

    func sync() {
        setFloatingEnabled(preferences.alwaysFloating)
    }

    private func setFloatingEnabled(_ enabled: Bool) {
        if enabled {
            controller.show(model: model, preferences: preferences) { [weak preferences] in
                preferences?.alwaysFloating = false
            }
        } else {
            controller.hide()
        }
    }
}
