# pomodorotimer

macOS menu bar dial timer inspired by a simple physical kitchen timer.

## Project Structure

- `pomodorotimer.xcodeproj`
  - Xcode project for the macOS SwiftUI app.
- `pomodorotimer/pomodorotimerApp.swift`
  - App entry point. Owns the shared `DialTimerModel` and shows the timer in `MenuBarExtra`.
- `pomodorotimer/DialTimerModel.swift`
  - Timer state, selected minutes, remaining seconds, start, pause, reset, Date-based countdown, sound, and notification logic.
- `pomodorotimer/TimerPopoverView.swift`
  - Menu bar popover layout with dial, time text, Start/Pause, Reset, and Quit controls.
- `pomodorotimer/DialTimerView.swift`
  - Retro circular dial UI, 0-55 labels, tick marks, selected sector, center knob, and drag-to-minutes conversion.
- `pomodorotimer/ScrollWheelTrackingView.swift`
  - AppKit bridge for scroll wheel events so the dial can change in 1-minute steps.
- `pomodorotimer/TimerPreferences.swift`
  - Persisted settings for completion sound, pastel accent color, floating window, and completion reset minutes.
- `pomodorotimer/SettingsView.swift`
  - Settings window UI for sound and color choices.
- `pomodorotimer/FloatingTimerWindow.swift`
  - Always-on-top floating timer panel and the coordinator that syncs it with settings.
- `pomodorotimer/Info.plist`
  - macOS bundle settings. `LSUIElement` keeps the app as a menu bar utility.

## Run

Open `pomodorotimer.xcodeproj` in Xcode and run the `pomodorotimer` scheme.

The deployment target is macOS 14.0 so settings can use SwiftUI `SettingsLink` as the single entry point.

## Build DMG

Run:

```sh
./scripts/build_dmg.sh
```

The script builds a Release app and creates `dist/pomodorotimer.dmg`.
