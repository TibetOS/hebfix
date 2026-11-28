import Foundation

#if canImport(Carbon)
import Carbon
#endif

/// Translates physical keyCodes into characters for a given keyboard layout.
public enum KeyCodeTranslator {
    public typealias TranslateCallback = (_ key: BufferedKey) -> String

    /// Render a sequence of keys with an injectable translator (unit-test friendly).
    public static func render(_ keys: [BufferedKey], using translate: TranslateCallback) -> String {
        keys.map { translate($0) }.joined()
    }

    /// Translate one key via UCKeyTranslate against layout data, or static fallback.
    public static func character(
        for key: BufferedKey,
        layoutData: Data?,
        fallbackToStaticTable: Bool = true
    ) -> String {
        if let layoutData, let value = translateUC(key: key, layoutData: layoutData), !value.isEmpty {
            return value
        }
        guard fallbackToStaticTable else { return "" }
        return staticFallbackCharacter(for: key)
    }

    public static func render(
        _ keys: [BufferedKey],
        layoutData: Data?,
        fallbackToStaticTable: Bool = true
    ) -> String {
        keys.map { character(for: $0, layoutData: layoutData, fallbackToStaticTable: fallbackToStaticTable) }
            .joined()
    }

    // MARK: - UCKeyTranslate

    private static func translateUC(key: BufferedKey, layoutData: Data) -> String? {
        #if canImport(Carbon)
        var deadKeyState: UInt32 = 0
        var chars = [UniChar](repeating: 0, count: 16)
        var length = 0
        let modifierKeyState = carbonModifierState(for: key)
        let kbdType = UInt32(LMGetKbdType())

        let status: OSStatus = layoutData.withUnsafeBytes { raw in
            guard let base = raw.baseAddress else { return OSStatus(paramErr) }
            let layout = base.assumingMemoryBound(to: UCKeyboardLayout.self)
            return UCKeyTranslate(
                layout,
                key.keyCode,
                UInt16(kUCKeyActionDown),
                modifierKeyState,
                kbdType,
                OptionBits(kUCKeyTranslateNoDeadKeysMask),
                &deadKeyState,
                chars.count,
                &length,
                &chars
            )
        }
        guard status == noErr, length > 0 else { return nil }
        return String(utf16CodeUnits: chars, count: Int(length))
        #else
        return nil
        #endif
    }

    private static func carbonModifierState(for key: BufferedKey) -> UInt32 {
        #if canImport(Carbon)
        var mods: UInt32 = 0
        if key.shift { mods |= UInt32(shiftKey) }
        if key.capsLock { mods |= UInt32(alphaLock) }
        if key.option { mods |= UInt32(optionKey) }
        // UCKeyTranslate expects modifiers in the high byte of the classic key state.
        return (mods >> 8) & 0xFF
        #else
        return 0
        #endif
    }

    // MARK: - Static fallback (US keyCode → English char → HebrewLayout table)

    /// Minimal US QWERTY keyCode map used only when layout data is unavailable.
    private static let usKeyCodeToBase: [UInt16: Character] = [
        0: "a", 1: "s", 2: "d", 3: "f", 4: "h", 5: "g", 6: "z", 7: "x", 8: "c", 9: "v",
        11: "b", 12: "q", 13: "w", 14: "e", 15: "r", 16: "y", 17: "t",
        18: "1", 19: "2", 20: "3", 21: "4", 22: "6", 23: "5", 24: "=", 25: "9",
        26: "7", 27: "-", 28: "8", 29: "0", 30: "]", 31: "o", 32: "u", 33: "[",
        34: "i", 35: "p", 37: "l", 38: "j", 39: "'", 40: "k", 41: ";", 42: "\\",
        43: ",", 44: "/", 45: "n", 46: "m", 47: ".", 50: "`",
    ]

    private static let usShiftedDigits: [Character: Character] = [
        "1": "!", "2": "@", "3": "#", "4": "$", "5": "%",
        "6": "^", "7": "&", "8": "*", "9": "(", "0": ")",
        "-": "_", "=": "+", "[": "{", "]": "}", "\\": "|",
        ";": ":", "'": "\"", ",": "<", ".": ">", "/": "?", "`": "~",
    ]

    private static func staticFallbackCharacter(for key: BufferedKey) -> String {
        guard let base = usKeyCodeToBase[key.keyCode] else { return "" }
        let english: Character
        if base.isLetter {
            let upper = key.shift != key.capsLock
            english = upper ? Character(base.uppercased()) : base
        } else if key.shift, let shifted = usShiftedDigits[base] {
            english = shifted
        } else {
            english = base
        }
        // Fallback path only produces the English side; callers that need Hebrew
        // map through HebrewLayout after choosing direction.
        return String(english)
    }

    /// Maps an English fallback string through the static SI-1452 table to Hebrew.
    public static func staticEnglishToHebrew(_ english: String) -> String {
        LayoutConverter.convert(english, direction: .englishToHebrew)
    }
}
