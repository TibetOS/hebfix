public enum KeyboardLanguage: Sendable {
    case english
    case hebrew
}

public enum ConversionDirection: Sendable {
    case englishToHebrew
    case hebrewToEnglish

    public var target: KeyboardLanguage {
        switch self {
        case .englishToHebrew: return .hebrew
        case .hebrewToEnglish: return .english
        }
    }
}

public struct Conversion: Sendable {
    public let text: String
    public let direction: ConversionDirection
}

public enum LayoutConverter {
    private static let hebrewLetters: ClosedRange<Unicode.Scalar> = "א"..."ת"

    public static func convert(_ text: String) -> Conversion? {
        guard let direction = detectDirection(of: text) else { return nil }
        return Conversion(text: convert(text, direction: direction), direction: direction)
    }

    public static func convert(_ text: String, direction: ConversionDirection) -> String {
        let table = direction == .englishToHebrew ? HebrewLayout.englishToHebrew : HebrewLayout.hebrewToEnglish
        return String(text.map { table[$0] ?? $0 })
    }

    public static func detectDirection(of text: String) -> ConversionDirection? {
        var latinCount = 0
        var hebrewCount = 0
        var lastLetterDirection: ConversionDirection?
        for character in text {
            if character.isASCII, character.isLetter {
                latinCount += 1
                lastLetterDirection = .englishToHebrew
            } else if let scalar = character.unicodeScalars.first, hebrewLetters.contains(scalar) {
                hebrewCount += 1
                lastLetterDirection = .hebrewToEnglish
            }
        }
        if latinCount > hebrewCount { return .englishToHebrew }
        if hebrewCount > latinCount { return .hebrewToEnglish }
        // Tie: the most recently typed letters are the likeliest to be in the wrong layout.
        return lastLetterDirection
    }
}
