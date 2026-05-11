import AppKit
import SwiftUI

struct ScrollWheelTrackingView: NSViewRepresentable {
    let onScroll: (Int) -> Void

    func makeNSView(context: Context) -> TrackingView {
        let view = TrackingView()
        view.onScroll = onScroll
        return view
    }

    func updateNSView(_ nsView: TrackingView, context: Context) {
        nsView.onScroll = onScroll
    }

    final class TrackingView: NSView {
        var onScroll: ((Int) -> Void)?

        override var acceptsFirstResponder: Bool {
            true
        }

        override func scrollWheel(with event: NSEvent) {
            let amount = event.scrollingDeltaY

            guard amount != 0 else {
                super.scrollWheel(with: event)
                return
            }

            onScroll?(amount > 0 ? 1 : -1)
        }
    }
}
