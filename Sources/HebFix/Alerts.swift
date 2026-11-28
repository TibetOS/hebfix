import AppKit

@MainActor
enum Alerts {
    @discardableResult
    static func show(_ title: String, message: String, buttons: [String] = ["OK"]) -> NSApplication.ModalResponse {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        for button in buttons {
            alert.addButton(withTitle: button)
        }
        NSApp.bringToFront()
        return alert.runModal()
    }
}

extension NSApplication {
    func bringToFront() {
        if #available(macOS 14, *) {
            activate()
        } else {
            activate(ignoringOtherApps: true)
        }
    }
}
