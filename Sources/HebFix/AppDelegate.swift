import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private lazy var converter = SelectionConverter()
    private lazy var hotKeyModel = HotKeyModel { [weak self] in self?.converter.run() }
    private lazy var settingsWindow = SettingsWindowController(model: hotKeyModel)
    private lazy var convertItem = menuItem("Convert Selection", action: #selector(convertSelection))
    private lazy var launchAtLoginItem = menuItem("Launch at Login", action: #selector(toggleLaunchAtLogin))
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = makeStatusItem()
        hotKeyModel.activate()
        if !AccessibilityPermission.isGranted {
            AccessibilityPermission.showAlert()
        }
    }

    func menuWillOpen(_ menu: NSMenu) {
        convertItem.title = "Convert Selection (\(hotKeyModel.hotKey.displayString))"
        launchAtLoginItem.state = LaunchAtLogin.isEnabled ? .on : .off
    }

    private func makeStatusItem() -> NSStatusItem {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: "HebFix")
        let menu = NSMenu()
        menu.delegate = self
        let quitItem = NSMenuItem(title: "Quit HebFix", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        let items = [
            convertItem,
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

    @objc private func convertSelection() {
        converter.run()
    }

    @objc private func openSettings() {
        settingsWindow.show()
    }

    @objc private func toggleLaunchAtLogin() {
        LaunchAtLogin.toggle()
    }
}
