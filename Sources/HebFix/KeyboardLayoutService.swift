import AppKit
import HebFixCore

/// NSServices provider: receives selected text from the system, converts layout, writes it back.
/// Invoked via right-click / Services menu (no Accessibility required for this path).
/// Does not switch the keyboard input source.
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
            return
        }
        pboard.clearContents()
        pboard.setString(conversion.text, forType: .string)
    }
}
