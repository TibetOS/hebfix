import AppKit
import ApplicationServices

@MainActor
enum AccessibilityPermission {
    private static let settingsURL = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!

    static var isGranted: Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: false] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    static func showAlert() {
        let response = Alerts.show(
            "HebFix needs Accessibility access",
            message: """
            HebFix copies and pastes your selection by simulating ⌘C and ⌘V.

            Open System Settings → Privacy & Security → Accessibility and turn on HebFix. \
            If it isn't listed, click + and add HebFix.app.
            """,
            buttons: ["Open System Settings", "Later"]
        )
        if response == .alertFirstButtonReturn {
            NSWorkspace.shared.open(settingsURL)
        }
    }
}
