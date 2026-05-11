import AppKit
import SwiftUI

struct ScrollWheelTrackingView: NSViewRepresentable {
    let onScroll: (Int) -> Void
    let onDrag: (CGPoint) -> Void

    func makeNSView(context: Context) -> TrackingView {
        let view = TrackingView()
        view.onScroll = onScroll
        view.onDrag = onDrag
        return view
    }

    func updateNSView(_ nsView: TrackingView, context: Context) {
        nsView.onScroll = onScroll
        nsView.onDrag = onDrag
    }

    final class TrackingView: NSView {
        var onScroll: ((Int) -> Void)?
        var onDrag: ((CGPoint) -> Void)?

        override var acceptsFirstResponder: Bool {
            true
        }

        override var isFlipped: Bool {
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

        override func mouseDown(with event: NSEvent) {
            window?.makeFirstResponder(self)
            sendDragLocation(for: event)
        }

        override func mouseDragged(with event: NSEvent) {
            sendDragLocation(for: event)
        }

        private func sendDragLocation(for event: NSEvent) {
            let location = convert(event.locationInWindow, from: nil)
            onDrag?(location)
        }
    }
}
