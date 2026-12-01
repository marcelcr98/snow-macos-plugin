import AppKit
import SwiftUI

@MainActor
final class DesktopOverlayManager {
    static let shared = DesktopOverlayManager()
    private var windows: [NSWindow] = []
    private var trackers: [WindowSnowTracker] = []
    private init() {}

    func show(using model: ChristmasDeskModel) {
        hide()
        for screen in NSScreen.screens {
            guard let number = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber else { continue }
            let tracker = WindowSnowTracker(displayID: CGDirectDisplayID(number.uint32Value))
            tracker.start()
            trackers.append(tracker)

            let overlay = NSWindow(
                contentRect: screen.frame, styleMask: [.borderless],
                backing: .buffered, defer: false, screen: screen
            )
            overlay.isOpaque = false
            overlay.backgroundColor = .clear
            overlay.hasShadow = false
            overlay.ignoresMouseEvents = true
            overlay.isReleasedWhenClosed = false
            overlay.level = .screenSaver
            overlay.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
            overlay.contentView = NSHostingView(rootView: SnowOverlayView(model: model, tracker: tracker))
            overlay.orderFrontRegardless()
            windows.append(overlay)
        }
    }

    func hide() {
        trackers.forEach { $0.stop() }
        trackers.removeAll()
        windows.forEach { $0.orderOut(nil) }
        windows.removeAll()
    }
}
