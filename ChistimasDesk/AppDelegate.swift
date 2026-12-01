import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    static var model: ChristmasDeskModel?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let model = Self.model else { return }
        DesktopOverlayManager.shared.show(using: model)
    }

    func applicationWillTerminate(_ notification: Notification) {
        DesktopOverlayManager.shared.hide()
    }
}
