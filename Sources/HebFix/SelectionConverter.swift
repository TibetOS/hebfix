import AppKit
import Carbon.HIToolbox
import HebFixCore

@MainActor
final class SelectionConverter {
    private static let copyTimeout = Duration.seconds(1)
    private static let pasteSettleDelay = Duration.milliseconds(500)
    private var isConverting = false

    func run() {
        guard !isConverting else { return }
        guard AccessibilityPermission.isGranted else {
            AccessibilityPermission.showAlert()
            return
        }
        isConverting = true
        Task {
            await convertSelection()
            isConverting = false
        }
    }

    private func convertSelection() async {
        await SyntheticKeys.waitForModifierRelease()
        let pasteboard = NSPasteboard.general
        let snapshot = PasteboardSnapshot(of: pasteboard)
        let changeCountBeforeCopy = pasteboard.changeCount
        SyntheticKeys.pressWithCommand(kVK_ANSI_C)
        guard await waitForPasteboardChange(pasteboard, from: changeCountBeforeCopy),
              let text = pasteboard.string(forType: .string),
              let conversion = LayoutConverter.convert(text) else {
            if pasteboard.changeCount != changeCountBeforeCopy {
                snapshot.restore(to: pasteboard)
            }
            NSSound.beep()
            return
        }
        pasteboard.clearContents()
        pasteboard.setString(conversion.text, forType: .string)
        let changeCountAfterWrite = pasteboard.changeCount
        SyntheticKeys.pressWithCommand(kVK_ANSI_V)
        InputSourceSwitcher.select(conversion.direction.target)
        // The target app reads the pasteboard asynchronously; restoring too early would paste the old contents.
        try? await Task.sleep(for: Self.pasteSettleDelay)
        if pasteboard.changeCount == changeCountAfterWrite {
            snapshot.restore(to: pasteboard)
        }
    }

    private func waitForPasteboardChange(_ pasteboard: NSPasteboard, from changeCount: Int) async -> Bool {
        let deadline = ContinuousClock.now + Self.copyTimeout
        while pasteboard.changeCount == changeCount {
            guard ContinuousClock.now < deadline else { return false }
            try? await Task.sleep(for: .milliseconds(20))
        }
        return true
    }
}
