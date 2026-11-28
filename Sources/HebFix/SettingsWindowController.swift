import AppKit
import SwiftUI

@MainActor
final class SettingsWindowController: NSObject, NSWindowDelegate {
    private var window: NSWindow?
    private let onHotkeyChanged: () -> Void

    init(onHotkeyChanged: @escaping () -> Void = {}) {
        self.onHotkeyChanged = onHotkeyChanged
    }

    func show() {
        let window = window ?? makeWindow()
        self.window = window
        NSApp.bringToFront()
        window.makeKeyAndOrderFront(nil)
    }

    private func makeWindow() -> NSWindow {
        let root = SettingsView(onHotkeyChanged: onHotkeyChanged)
        let window = NSWindow(contentViewController: NSHostingController(rootView: root))
        window.title = "HebFix Settings"
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        return window
    }
}
