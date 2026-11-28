enum HebrewLayout {
    static let keyPairs: [(english: Character, hebrew: Character)] = [
        ("`", ";"),
        ("q", "/"), ("w", "'"), ("e", "ק"), ("r", "ר"), ("t", "א"), ("y", "ט"),
        ("u", "ו"), ("i", "ן"), ("o", "ם"), ("p", "פ"), ("[", "]"), ("]", "["),
        ("a", "ש"), ("s", "ד"), ("d", "ג"), ("f", "כ"), ("g", "ע"), ("h", "י"),
        ("j", "ח"), ("k", "ל"), ("l", "ך"), (";", "ף"), ("'", ","),
        ("z", "ז"), ("x", "ס"), ("c", "ב"), ("v", "ה"), ("b", "נ"), ("n", "מ"),
        ("m", "צ"), (",", "ת"), (".", "ץ"), ("/", "."),
        // SI-1452 mirrors bracket pairs: the key that types "(" in English types ")" in Hebrew.
        ("(", ")"), (")", "("), ("{", "}"), ("}", "{"), ("<", ">"), (">", "<"),
    ]

    // Apple's default "Hebrew" layout types these where SI-1452 has ', " and &.
    static let appleHebrewVariants: [Character: Character] = ["׳": "w", "״": "\"", "₪": "&"]

    static let englishToHebrew: [Character: Character] = {
        var table = Dictionary(uniqueKeysWithValues: keyPairs.map { ($0.english, $0.hebrew) })
        // Hebrew has no case, so Caps Lock or Shift on the English layout still means the same letter.
        for (english, hebrew) in keyPairs where english.isLetter {
            table[Character(english.uppercased())] = hebrew
        }
        return table
    }()

    static let hebrewToEnglish: [Character: Character] = Dictionary(
        uniqueKeysWithValues: keyPairs.map { ($0.hebrew, $0.english) }
    ).merging(appleHebrewVariants) { standard, _ in standard }
}
