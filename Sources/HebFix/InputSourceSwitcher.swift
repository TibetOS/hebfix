import Carbon
import HebFixCore

enum InputSourceSwitcher {
    static func select(_ language: KeyboardLanguage) {
        guard currentLanguageCode != language.code else { return }
        let layouts = enabledKeyboardLayouts()
        let preferred = language.preferredLayoutIDs.lazy.compactMap { id in layouts.first { $0.id == id } }.first
        guard let layout = preferred ?? layouts.first(where: { $0.primaryLanguage == language.code }) else { return }
        TISSelectInputSource(layout.source)
    }

    private static var currentLanguageCode: String? {
        guard let source = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue() else { return nil }
        return KeyboardLayout(source).primaryLanguage
    }

    private static func enabledKeyboardLayouts() -> [KeyboardLayout] {
        let filter: [String: Any] = [
            kTISPropertyInputSourceType as String: kTISTypeKeyboardLayout as String,
            kTISPropertyInputSourceIsSelectCapable as String: true,
        ]
        let sources = TISCreateInputSourceList(filter as CFDictionary, false)?.takeRetainedValue() as? [TISInputSource]
        return (sources ?? []).map(KeyboardLayout.init)
    }
}

private struct KeyboardLayout {
    let source: TISInputSource
    let id: String?
    let primaryLanguage: String?

    init(_ source: TISInputSource) {
        self.source = source
        id = Self.property(kTISPropertyInputSourceID, of: source) as? String
        primaryLanguage = (Self.property(kTISPropertyInputSourceLanguages, of: source) as? [String])?.first
    }

    private static func property(_ key: CFString, of source: TISInputSource) -> AnyObject? {
        guard let value = TISGetInputSourceProperty(source, key) else { return nil }
        return Unmanaged<AnyObject>.fromOpaque(value).takeUnretainedValue()
    }
}

private extension KeyboardLanguage {
    var code: String {
        switch self {
        case .english: return "en"
        case .hebrew: return "he"
        }
    }

    var preferredLayoutIDs: [String] {
        switch self {
        case .english: return ["com.apple.keylayout.ABC", "com.apple.keylayout.US"]
        case .hebrew: return ["com.apple.keylayout.Hebrew-PC", "com.apple.keylayout.Hebrew"]
        }
    }
}
