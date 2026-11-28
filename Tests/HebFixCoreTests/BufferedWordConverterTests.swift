import HebFixCore
import XCTest

final class BufferedWordConverterTests: XCTestCase {
    /// Pure callback path: keyCode 0 → "a"/"ש", 1 → "s"/"ד" (SI-1452).
    private func english(_ key: BufferedKey) -> String {
        switch key.keyCode {
        case 0: return key.shift ? "A" : "a"
        case 1: return key.shift ? "S" : "s"
        case 37: return "l" // l → ך
        case 31: return "o" // o → ם
        case 32: return "u" // u → ו
        case 40: return "k" // k → ל
        default: return ""
        }
    }

    private func hebrew(_ key: BufferedKey) -> String {
        switch key.keyCode {
        case 0: return "ש"
        case 1: return "ד"
        case 37: return "ך"
        case 31: return "ם"
        case 32: return "ו"
        case 40: return "ל"
        default: return ""
        }
    }

    func testFlipEnglishActiveToHebrew() {
        let keys = [
            BufferedKey(keyCode: 0),
            BufferedKey(keyCode: 40),
            BufferedKey(keyCode: 32),
            BufferedKey(keyCode: 31),
        ] // a k u o → שלום
        let result = BufferedWordConverter.convert(
            keys: keys,
            english: english,
            hebrew: hebrew,
            activeIsHebrew: false
        )
        XCTAssertEqual(result?.original, "akuo")
        XCTAssertEqual(result?.converted, "שלום")
    }

    func testFlipHebrewActiveToEnglish() {
        let keys = [
            BufferedKey(keyCode: 0),
            BufferedKey(keyCode: 40),
            BufferedKey(keyCode: 32),
            BufferedKey(keyCode: 31),
        ]
        let result = BufferedWordConverter.convert(
            keys: keys,
            english: english,
            hebrew: hebrew,
            activeIsHebrew: true
        )
        XCTAssertEqual(result?.original, "שלום")
        XCTAssertEqual(result?.converted, "akuo")
    }

    func testLetterlessKeysAreNoOp() {
        let keys = [BufferedKey(keyCode: 99)] // unmapped in our callbacks → ""
        XCTAssertNil(
            BufferedWordConverter.convert(
                keys: keys,
                english: english,
                hebrew: hebrew,
                activeIsHebrew: false
            )
        )
    }

    func testRenderWithInjectedCallback() {
        let keys = [BufferedKey(keyCode: 0), BufferedKey(keyCode: 1)]
        XCTAssertEqual(KeyCodeTranslator.render(keys, using: english), "as")
        XCTAssertEqual(KeyCodeTranslator.render(keys, using: hebrew), "שד")
    }

    func testUCKeyTranslateAgainstInstalledLayoutsIfAvailable() throws {
        let pair = LayoutDataProvider.currentPair()
        // This Mac should have US/ABC and Hebrew; if not, skip rather than fail CI-less laptops.
        guard pair.english != nil, pair.hebrew != nil else {
            throw XCTSkip("English/Hebrew layouts not installed")
        }
        // Physical keys for "akuo" / "שלום" on QWERTY / Hebrew-PC.
        let keys = [
            BufferedKey(keyCode: 0),  // a / ש
            BufferedKey(keyCode: 40), // k / ל
            BufferedKey(keyCode: 32), // u / ו
            BufferedKey(keyCode: 31), // o / ם
        ]
        let en = KeyCodeTranslator.render(keys, layoutData: pair.english, fallbackToStaticTable: false)
        let he = KeyCodeTranslator.render(keys, layoutData: pair.hebrew, fallbackToStaticTable: false)
        XCTAssertEqual(en.lowercased(), "akuo")
        XCTAssertEqual(he, "שלום")

        let conversion = BufferedWordConverter.convert(
            keys: keys,
            englishLayoutData: pair.english,
            hebrewLayoutData: pair.hebrew,
            activeIsHebrew: false
        )
        XCTAssertEqual(conversion?.converted, "שלום")
    }
}
