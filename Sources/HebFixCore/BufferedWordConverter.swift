import Foundation

public struct BufferedConversion: Equatable, Sendable {
    public let original: String
    public let converted: String

    public init(original: String, converted: String) {
        self.original = original
        self.converted = converted
    }
}

/// Converts a buffered word by re-rendering the same keyCodes on English vs Hebrew layouts.
public enum BufferedWordConverter {
    private static let hebrewLetters: ClosedRange<Unicode.Scalar> = "א"..."ת"

    public static func convert(
        keys: [BufferedKey],
        englishLayoutData: Data?,
        hebrewLayoutData: Data?,
        activeIsHebrew: Bool
    ) -> BufferedConversion? {
        guard !keys.isEmpty else { return nil }

        let english = KeyCodeTranslator.render(keys, layoutData: englishLayoutData)
        let hebrew: String
        if hebrewLayoutData != nil {
            hebrew = KeyCodeTranslator.render(keys, layoutData: hebrewLayoutData)
        } else {
            // No Hebrew layout data: map English fallback through the static table.
            hebrew = KeyCodeTranslator.staticEnglishToHebrew(english)
        }

        guard containsLetter(english) || containsLetter(hebrew) else { return nil }

        let original = activeIsHebrew ? hebrew : english
        let converted = activeIsHebrew ? english : hebrew
        if original == converted { return nil }
        return BufferedConversion(original: original, converted: converted)
    }

    /// Testable path with pure callbacks instead of layout data.
    public static func convert(
        keys: [BufferedKey],
        english: KeyCodeTranslator.TranslateCallback,
        hebrew: KeyCodeTranslator.TranslateCallback,
        activeIsHebrew: Bool
    ) -> BufferedConversion? {
        guard !keys.isEmpty else { return nil }
        let en = KeyCodeTranslator.render(keys, using: english)
        let he = KeyCodeTranslator.render(keys, using: hebrew)
        guard containsLetter(en) || containsLetter(he) else { return nil }
        let original = activeIsHebrew ? he : en
        let converted = activeIsHebrew ? en : he
        if original == converted { return nil }
        return BufferedConversion(original: original, converted: converted)
    }

    private static func containsLetter(_ text: String) -> Bool {
        for character in text {
            if character.isASCII, character.isLetter { return true }
            if let scalar = character.unicodeScalars.first, hebrewLetters.contains(scalar) {
                return true
            }
        }
        return false
    }
}
