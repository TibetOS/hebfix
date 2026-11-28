import AppKit
import Carbon.HIToolbox

struct HotKey: Equatable {
    let keyCode: UInt32
    let modifiers: UInt32

    static let defaultValue = HotKey(keyCode: UInt32(kVK_ANSI_H), modifiers: UInt32(controlKey | optionKey))

    private static let keyCodeDefaultsKey = "hotKeyCode"
    private static let modifiersDefaultsKey = "hotKeyModifiers"
    private static let modifierSymbols: [(carbon: Int, flag: NSEvent.ModifierFlags, symbol: String)] = [
        (controlKey, .control, "⌃"), (optionKey, .option, "⌥"), (shiftKey, .shift, "⇧"), (cmdKey, .command, "⌘"),
    ]

    init(keyCode: UInt32, modifiers: UInt32) {
        self.keyCode = keyCode
        self.modifiers = modifiers
    }

    init?(event: NSEvent) {
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        guard !flags.isDisjoint(with: [.command, .control, .option]) else { return nil }
        let carbonModifiers = Self.modifierSymbols.filter { flags.contains($0.flag) }.reduce(0) { $0 | $1.carbon }
        self.init(keyCode: UInt32(event.keyCode), modifiers: UInt32(carbonModifiers))
    }

    var displayString: String {
        let symbols = Self.modifierSymbols.filter { modifiers & UInt32($0.carbon) != 0 }.map(\.symbol)
        return symbols.joined() + KeyNames.name(for: keyCode)
    }

    static func load() -> HotKey {
        let defaults = UserDefaults.standard
        guard let keyCode = (defaults.object(forKey: keyCodeDefaultsKey) as? Int).flatMap(UInt32.init(exactly:)),
              let modifiers = (defaults.object(forKey: modifiersDefaultsKey) as? Int).flatMap(UInt32.init(exactly:))
        else { return defaultValue }
        return HotKey(keyCode: keyCode, modifiers: modifiers)
    }

    func save() {
        UserDefaults.standard.set(Int(keyCode), forKey: Self.keyCodeDefaultsKey)
        UserDefaults.standard.set(Int(modifiers), forKey: Self.modifiersDefaultsKey)
    }
}

enum KeyNames {
    private static let specialKeys: [Int: String] = [
        kVK_Space: "Space", kVK_Return: "↩", kVK_Tab: "⇥", kVK_Delete: "⌫", kVK_ForwardDelete: "⌦",
        kVK_Escape: "⎋", kVK_LeftArrow: "←", kVK_RightArrow: "→", kVK_UpArrow: "↑", kVK_DownArrow: "↓",
        kVK_Home: "↖", kVK_End: "↘", kVK_PageUp: "⇞", kVK_PageDown: "⇟",
    ]
    private static let functionKeys = [
        kVK_F1, kVK_F2, kVK_F3, kVK_F4, kVK_F5, kVK_F6, kVK_F7, kVK_F8, kVK_F9, kVK_F10,
        kVK_F11, kVK_F12, kVK_F13, kVK_F14, kVK_F15, kVK_F16, kVK_F17, kVK_F18, kVK_F19, kVK_F20,
    ]

    static func name(for keyCode: UInt32) -> String {
        let code = Int(keyCode)
        if let name = specialKeys[code] { return name }
        if let index = functionKeys.firstIndex(of: code) { return "F\(index + 1)" }
        return character(for: keyCode)?.uppercased() ?? "#\(keyCode)"
    }

    private static func character(for keyCode: UInt32) -> String? {
        guard let source = TISCopyCurrentASCIICapableKeyboardLayoutInputSource()?.takeRetainedValue(),
              let layoutData = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData) else { return nil }
        let data = Unmanaged<CFData>.fromOpaque(layoutData).takeUnretainedValue() as Data
        return data.withUnsafeBytes { buffer -> String? in
            guard let layout = buffer.bindMemory(to: UCKeyboardLayout.self).baseAddress else { return nil }
            var deadKeyState: UInt32 = 0
            var length = 0
            var characters = [UniChar](repeating: 0, count: 4)
            let status = UCKeyTranslate(
                layout, UInt16(keyCode), UInt16(kUCKeyActionDisplay), 0, UInt32(LMGetKbdType()),
                OptionBits(kUCKeyTranslateNoDeadKeysBit), &deadKeyState, characters.count, &length, &characters
            )
            guard status == noErr, length > 0 else { return nil }
            return String(utf16CodeUnits: characters, count: length)
        }
    }
}
