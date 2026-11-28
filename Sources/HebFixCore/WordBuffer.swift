import Foundation

/// In-memory current/last word buffers of physical keystrokes.
/// Word ends on Space/Tab; Enter/Esc/click/app-switch clear both.
public struct WordBuffer: Equatable, Sendable {
    public private(set) var current: [BufferedKey]
    public private(set) var last: [BufferedKey]
    public var maxKeysPerWord: Int

    public init(current: [BufferedKey] = [], last: [BufferedKey] = [], maxKeysPerWord: Int = 64) {
        self.current = current
        self.last = last
        self.maxKeysPerWord = maxKeysPerWord
    }

    /// Keys that should be converted on double-tap Shift: current if non-empty, else last.
    public var wordForConversion: [BufferedKey] {
        current.isEmpty ? last : current
    }

    public var hasWordForConversion: Bool {
        !wordForConversion.isEmpty
    }

    public mutating func append(_ key: BufferedKey) {
        if current.count >= maxKeysPerWord { return }
        current.append(key)
    }

    /// Space/Tab: commit current → last and start a fresh current word.
    public mutating func commitWord() {
        guard !current.isEmpty else { return }
        last = current
        current = []
    }

    public mutating func clearAll() {
        current = []
        last = []
    }

    /// Backspace only pops from the current word (never steals from last).
    public mutating func backspace() {
        guard !current.isEmpty else { return }
        current.removeLast()
    }
}

/// Classifies keys that affect word boundaries without storing character text.
public enum WordBoundaryKey: Equatable, Sendable {
    case letterLike
    case spaceOrTab
    case clearAll  // Return, Enter, Escape
    case backspace
    case ignore    // modifiers, arrows, function keys, etc.

    public static func classify(keyCode: UInt16) -> WordBoundaryKey {
        switch keyCode {
        case 49, 48: // space, tab
            return .spaceOrTab
        case 36, 76, 53: // return, keypad enter, escape
            return .clearAll
        case 51: // delete (backspace)
            return .backspace
        // Modifier / lock / arrow / function / media — not part of a typed word.
        case 54, 55, 56, 57, 58, 59, 60, 61, 62, 63,
             123, 124, 125, 126, 115, 116, 117, 119, 121,
             122, 120, 99, 118, 96, 97, 98, 100, 101, 103, 105, 107, 109, 111, 113,
             114, 110, 112:
            return .ignore
        default:
            return .letterLike
        }
    }
}
