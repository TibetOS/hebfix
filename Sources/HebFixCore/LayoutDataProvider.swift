import Foundation

#if canImport(Carbon)
import Carbon
#endif

/// Resolves installed English/Hebrew keyboard layout data for UCKeyTranslate.
/// Never switches the active input source.
public enum LayoutDataProvider {
    public struct Pair: Sendable {
        public let english: Data?
        public let hebrew: Data?
        public let activeIsHebrew: Bool

        public init(english: Data?, hebrew: Data?, activeIsHebrew: Bool) {
            self.english = english
            self.hebrew = hebrew
            self.activeIsHebrew = activeIsHebrew
        }
    }

    public static func currentPair() -> Pair {
        #if canImport(Carbon)
        let sources = installedKeyboardSources()
        let currentID = currentSourceID()
        let currentLang = currentSourceLanguage()

        let english = pickEnglish(from: sources)
        let hebrew = pickHebrew(from: sources, preferringID: currentID)
        let activeIsHebrew = isHebrewLanguage(currentLang) || isHebrewSourceID(currentID)
        return Pair(english: english, hebrew: hebrew, activeIsHebrew: activeIsHebrew)
        #else
        return Pair(english: nil, hebrew: nil, activeIsHebrew: false)
        #endif
    }

    #if canImport(Carbon)
    private static func installedKeyboardSources() -> [TISInputSource] {
        let filter = [kTISPropertyInputSourceType: kTISTypeKeyboardLayout] as CFDictionary
        guard let list = TISCreateInputSourceList(filter, false)?.takeRetainedValue() as? [TISInputSource] else {
            return []
        }
        return list
    }

    private static func currentSourceID() -> String {
        guard let source = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue() else { return "" }
        return sourceID(source)
    }

    private static func currentSourceLanguage() -> String {
        guard let source = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue() else { return "" }
        return sourceLanguage(source)
    }

    private static func pickEnglish(from sources: [TISInputSource]) -> Data? {
        let preferredIDs = [
            "com.apple.keylayout.ABC",
            "com.apple.keylayout.US",
            "com.apple.keylayout.British",
        ]
        for id in preferredIDs {
            if let source = sources.first(where: { sourceID($0) == id }),
               let data = layoutData(source) {
                return data
            }
        }
        // Any Latin / English-ish layout.
        for source in sources {
            let lang = sourceLanguage(source)
            if lang.hasPrefix("en"), let data = layoutData(source) {
                return data
            }
        }
        return nil
    }

    private static func pickHebrew(from sources: [TISInputSource], preferringID: String) -> Data? {
        // Prefer the currently selected Hebrew source if one is active.
        if isHebrewSourceID(preferringID),
           let current = sources.first(where: { sourceID($0) == preferringID }),
           let data = layoutData(current) {
            return data
        }
        // Prefer Hebrew-PC when present.
        let preferredIDs = [
            "com.apple.keylayout.Hebrew-PC",
            "com.apple.keylayout.Hebrew",
        ]
        for id in preferredIDs {
            if let source = sources.first(where: { sourceID($0) == id }),
               let data = layoutData(source) {
                return data
            }
        }
        for source in sources where isHebrewLanguage(sourceLanguage(source)) {
            if let data = layoutData(source) { return data }
        }
        return nil
    }

    private static func layoutData(_ source: TISInputSource) -> Data? {
        guard let ptr = TISGetInputSourceProperty(source, kTISPropertyUnicodeKeyLayoutData) else {
            return nil
        }
        let cfData = Unmanaged<CFData>.fromOpaque(ptr).takeUnretainedValue()
        return cfData as Data
    }

    private static func sourceID(_ source: TISInputSource) -> String {
        guard let ptr = TISGetInputSourceProperty(source, kTISPropertyInputSourceID) else { return "" }
        return Unmanaged<CFString>.fromOpaque(ptr).takeUnretainedValue() as String
    }

    private static func sourceLanguage(_ source: TISInputSource) -> String {
        guard let ptr = TISGetInputSourceProperty(source, kTISPropertyInputSourceLanguages) else { return "" }
        let langs = Unmanaged<CFArray>.fromOpaque(ptr).takeUnretainedValue() as? [String]
        return langs?.first ?? ""
    }

    private static func isHebrewLanguage(_ lang: String) -> Bool {
        lang == "he" || lang.hasPrefix("he-") || lang == "iw"
    }

    private static func isHebrewSourceID(_ id: String) -> Bool {
        id.lowercased().contains("hebrew")
    }
    #endif
}
