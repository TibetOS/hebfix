import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let service = KeyboardLayoutService()
    private lazy var settingsWindow = SettingsWindowController()
    private lazy var launchAtLoginItem = menuItem("Launch at Login", action: #selector(toggleLaunchAtLogin))
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.servicesProvider = service
        NSUpdateDynamicServices()
        statusItem = makeStatusItem()
    }

    func menuWillOpen(_ menu: NSMenu) {
        launchAtLoginItem.state = LaunchAtLogin.isEnabled ? .on : .off
    }

    private func makeStatusItem() -> NSStatusItem {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: "HebFix")
        let menu = NSMenu()
        menu.delegate = self
        let quitItem = NSMenuItem(title: "Quit HebFix", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        let items = [
            menuItem("Convert Clipboard", action: #selector(convertClipboard)),
            .separator(),
            menuItem("Settings…", action: #selector(openSettings), key: ","),
            launchAtLoginItem,
            .separator(),
            quitItem,
        ]
        for menuItem in items {
            menu.addItem(menuItem)
        }
        item.menu = menu
        return item
    }

    private func menuItem(_ title: String, action: Selector, key: String = "") -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.target = self
        return item
    }

    @objc private func convertClipboard() {
        service.convertClipboard()
    }

    @objc private func openSettings() {
        settingsWindow.show()
    }

    @objc private func toggleLaunchAtLogin() {
        LaunchAtLogin.toggle()
    }
}
