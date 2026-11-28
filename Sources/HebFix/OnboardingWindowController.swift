import AppKit
import ApplicationServices
import SwiftUI

@MainActor
final class OnboardingWindowController: NSObject, NSWindowDelegate {
    private var window: NSWindow?
    var onPermissionGranted: (() -> Void)?

    private var pollTimer: Timer?
    private var needsInputMonitoringHint = false

    func show(needsInputMonitoring: Bool = false) {
        needsInputMonitoringHint = needsInputMonitoring
        let window = window ?? makeWindow()
        self.window = window
        refreshContent()
        NSApp.bringToFront()
        window.makeKeyAndOrderFront(nil)
        startPolling()
    }

    func close() {
        pollTimer?.invalidate()
        pollTimer = nil
        window?.orderOut(nil)
    }

    func applicationDidBecomeActive() {
        if isTrusted() {
            dismissIfGranted()
        }
    }

    private func makeWindow() -> NSWindow {
        let window = NSWindow(
            contentViewController: NSHostingController(
                rootView: OnboardingView(
                    needsInputMonitoring: needsInputMonitoringHint,
                    openAccessibility: { [weak self] in self?.openAccessibilitySettings() },
                    openInputMonitoring: { [weak self] in self?.openInputMonitoringSettings() }
                )
            )
        )
        window.title = "HebFix Setup"
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        return window
    }

    private func refreshContent() {
        guard let window else { return }
        window.contentViewController = NSHostingController(
            rootView: OnboardingView(
                needsInputMonitoring: needsInputMonitoringHint,
                openAccessibility: { [weak self] in self?.openAccessibilitySettings() },
                openInputMonitoring: { [weak self] in self?.openInputMonitoringSettings() }
            )
        )
    }

    private func startPolling() {
        pollTimer?.invalidate()
        pollTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.dismissIfGranted()
            }
        }
    }

    private func dismissIfGranted() {
        guard isTrusted() else { return }
        Preferences.shared.hasCompletedOnboarding = true
        close()
        onPermissionGranted?()
    }

    private func isTrusted() -> Bool {
        AXIsProcessTrusted()
    }

    private func openAccessibilitySettings() {
        // Prefer the Privacy & Security → Accessibility pane. Owner grants permission.
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    private func openInputMonitoringSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") {
            NSWorkspace.shared.open(url)
        }
    }
}

struct OnboardingView: View {
    var needsInputMonitoring: Bool
    var openAccessibility: () -> Void
    var openInputMonitoring: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("HebFix needs Accessibility")
                .font(.title2.bold())
            Text(
                """
                HebFix remembers the physical keys of the word you are typing (in memory only) \
                so Double-tap Shift can fix it in place, and uses Accessibility to replace \
                selected text. Nothing is written to disk, there is no network use, and typed \
                text is never logged.

                Grant Accessibility yourself in System Settings. On newer macOS, adding a \
                non-designated app may show System & App Protection Override — that is expected \
                for this architecture; approve it only if you choose to.
                """
            )
            .fixedSize(horizontal: false, vertical: true)

            Button("Open Accessibility Settings") {
                openAccessibility()
            }
            .keyboardShortcut(.defaultAction)

            if needsInputMonitoring {
                Text(
                    """
                    The keyboard listen tap also needs Input Monitoring on this Mac. \
                    Open that pane and enable HebFix after Accessibility is granted.
                    """
                )
                .fixedSize(horizontal: false, vertical: true)
                Button("Open Input Monitoring Settings") {
                    openInputMonitoring()
                }
            }

            Text("This window closes automatically once permission is granted.")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(width: 460)
    }
}
