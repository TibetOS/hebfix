import AppKit
import ApplicationServices

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let service = KeyboardLayoutService()
    private let monitor = KeyboardMonitor()
    private lazy var conversion = ConversionController(monitor: monitor)
    private let hotkeyManager = HotkeyManager()
    private lazy var settingsWindow = SettingsWindowController(onHotkeyChanged: { [weak self] in
        self?.hotkeyManager.reregisterFromPreferences()
    })
    private lazy var onboarding = OnboardingWindowController()
    private lazy var launchAtLoginItem = menuItem("Launch at Login", action: #selector(toggleLaunchAtLogin))
    private lazy var pauseItem = menuItem("Pause", action: #selector(togglePause))
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.servicesProvider = service
        NSUpdateDynamicServices()
        statusItem = makeStatusItem()

        hotkeyManager.onHotkey = { [weak self] in
            self?.conversion.convertSelection()
        }
        monitor.onDoubleTapShift = { [weak self] in
            self?.conversion.convertLastWord()
        }

        onboarding.onPermissionGranted = { [weak self] in
            self?.startMonitoringIfPossible()
        }

        refreshPauseMenuTitle()
        bootstrapPermissionsAndMonitoring()
        hotkeyManager.reregisterFromPreferences()
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        onboarding.applicationDidBecomeActive()
        if AXIsProcessTrusted() {
            startMonitoringIfPossible()
        }
    }

    func menuWillOpen(_ menu: NSMenu) {
        launchAtLoginItem.state = LaunchAtLogin.isEnabled ? .on : .off
        refreshPauseMenuTitle()
    }

    // MARK: - Menu

    private func makeStatusItem() -> NSStatusItem {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: "HebFix")
        let menu = NSMenu()
        menu.delegate = self
        let quitItem = NSMenuItem(title: "Quit HebFix", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        let items: [NSMenuItem] = [
            menuItem("Convert Selection", action: #selector(convertSelection)),
            pauseItem,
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

    private func refreshPauseMenuTitle() {
        let paused = Preferences.shared.isPaused
        pauseItem.title = paused ? "Enable" : "Pause"
        monitor.isEnabled = !paused
    }

    @objc private func convertSelection() {
        conversion.convertSelection()
    }

    @objc private func togglePause() {
        Preferences.shared.isPaused.toggle()
        refreshPauseMenuTitle()
    }

    @objc private func openSettings() {
        settingsWindow.show()
    }

    @objc private func toggleLaunchAtLogin() {
        LaunchAtLogin.toggle()
    }

    // MARK: - Permissions / tap

    private func bootstrapPermissionsAndMonitoring() {
        let trusted = AXIsProcessTrusted()
        if !trusted {
            // prompt:false — explain first; owner grants in System Settings.
            let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: false] as CFDictionary
            _ = AXIsProcessTrustedWithOptions(opts)
            onboarding.show(needsInputMonitoring: false)
            return
        }
        startMonitoringIfPossible()
    }

    private func startMonitoringIfPossible() {
        guard AXIsProcessTrusted() else { return }
        if monitor.start() {
            return
        }
        // Tap failed — likely Input Monitoring.
        let needsListen: Bool
        if #available(macOS 10.15, *) {
            needsListen = !CGPreflightListenEventAccess()
        } else {
            needsListen = true
        }
        onboarding.show(needsInputMonitoring: needsListen)
    }
}
