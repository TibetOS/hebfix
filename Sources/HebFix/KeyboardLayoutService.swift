import AppKit
import HebFixCore

/// NSServices provider: receives selected text from the system, converts layout, writes it back.
/// Invoked via right-click / Services menu or a user-assigned Services shortcut (no Accessibility).
final class KeyboardLayoutService: NSObject {
    @objc func convertKeyboardLayout(
        _ pboard: NSPasteboard,
        userData: String,
        error: AutoreleasingUnsafeMutablePointer<NSString?>
    ) {
        let types: [NSPasteboard.PasteboardType] = [.string, .init("public.utf8-plain-text")]
        guard let text = types.lazy.compactMap({ pboard.string(forType: $0) }).first,
              !text.isEmpty else {
            return
        }
        guard let conversion = LayoutConverter.convert(text) else {
            // Unconvertible input (e.g. digits only): leave the selection unchanged.
            return
        }
        pboard.clearContents()
        pboard.setString(conversion.text, forType: .string)
    }

    /// Converts the general pasteboard string in place (menu-bar fallback when Services unavailable).
    @MainActor
    func convertClipboard() {
        let pasteboard = NSPasteboard.general
        guard let text = pasteboard.string(forType: .string),
              !text.isEmpty,
              let conversion = LayoutConverter.convert(text) else {
            NSSound.beep()
            return
        }
        pasteboard.clearContents()
        pasteboard.setString(conversion.text, forType: .string)
    }
}
