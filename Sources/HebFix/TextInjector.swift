import AppKit
import CoreGraphics

/// Posts backspaces and Unicode keyboard events, stamped so our event tap ignores them.
enum TextInjector {
    /// Private marker written into CGEventSource userData / eventSourceUserData.
    static let markerUserData: Int64 = 0x48_42_46_58 // 'HBFX'

    private static let source: CGEventSource? = {
        let src = CGEventSource(stateID: .privateState)
        src?.userData = markerUserData
        return src
    }()

    static func isInjected(_ event: CGEvent) -> Bool {
        event.getIntegerValueField(.eventSourceUserData) == markerUserData
    }

    /// Wait briefly for modifier keys to release so apps don't see Alt/Cmd+Backspace.
    static func waitForModifiersRelease(timeout: TimeInterval = 0.35) {
        let watched: CGEventFlags = [.maskCommand, .maskAlternate, .maskControl, .maskShift]
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            let state = CGEventSource.flagsState(.combinedSessionState)
            if state.intersection(watched).isEmpty { return }
            usleep(8_000)
        }
    }

    static func replaceInPlace(deleting characterCount: Int, inserting text: String) {
        waitForModifiersRelease()
        backspace(characterCount)
        typeUnicode(text)
    }

    static func backspace(_ count: Int) {
        guard count > 0 else { return }
        for _ in 0..<count {
            postKey(virtualKey: 51, flags: []) // kVK_Delete
        }
    }

    static func typeUnicode(_ text: String) {
        guard !text.isEmpty else { return }
        for character in text {
            let string = String(character)
            postUnicode(string)
        }
    }

    /// Last-resort paste via synthetic ⌘V (only after pasteboard write when AX Paste is unavailable).
    static func syntheticCommandV() {
        postKey(virtualKey: 9, flags: .maskCommand) // kVK_ANSI_V
    }

    private static func postKey(virtualKey: CGKeyCode, flags: CGEventFlags) {
        guard let down = CGEvent(keyboardEventSource: source, virtualKey: virtualKey, keyDown: true),
              let up = CGEvent(keyboardEventSource: source, virtualKey: virtualKey, keyDown: false) else {
            return
        }
        stamp(down)
        stamp(up)
        let strip: CGEventFlags = [.maskAlternate, .maskCommand, .maskControl, .maskShift]
        down.flags = flags.isEmpty ? down.flags.subtracting(strip) : flags
        up.flags = flags.isEmpty ? up.flags.subtracting(strip) : flags
        if flags.isEmpty {
            // Ensure no leftover modifiers for backspace/unicode typing.
            down.flags = []
            up.flags = []
        }
        down.post(tap: .cghidEventTap)
        up.post(tap: .cghidEventTap)
    }

    private static func postUnicode(_ string: String) {
        guard let down = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: true),
              let up = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: false) else {
            return
        }
        stamp(down)
        stamp(up)
        down.flags = []
        up.flags = []
        let utf16 = Array(string.utf16)
        utf16.withUnsafeBufferPointer { buffer in
            guard let base = buffer.baseAddress else { return }
            down.keyboardSetUnicodeString(stringLength: buffer.count, unicodeString: base)
            up.keyboardSetUnicodeString(stringLength: buffer.count, unicodeString: base)
        }
        down.post(tap: .cghidEventTap)
        up.post(tap: .cghidEventTap)
    }

    private static func stamp(_ event: CGEvent) {
        event.setIntegerValueField(.eventSourceUserData, value: markerUserData)
    }
}
