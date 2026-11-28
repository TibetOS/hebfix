import HebFixCore
import XCTest

final class LayoutConverterTests: XCTestCase {
    private func toHebrew(_ text: String) -> String {
        LayoutConverter.convert(text, direction: .englishToHebrew)
    }

    private func toEnglish(_ text: String) -> String {
        LayoutConverter.convert(text, direction: .hebrewToEnglish)
    }

    func testEnglishLetterRowsMapToHebrew() {
        XCTAssertEqual(toHebrew("qwertyuiop"), "/'קראטוןםפ")
        XCTAssertEqual(toHebrew("asdfghjkl"), "שדגכעיחלך")
        XCTAssertEqual(toHebrew("zxcvbnm"), "זסבהנמצ")
    }

    func testEveryHebrewLetterMapsToItsKey() {
        XCTAssertEqual(toEnglish("אבגדהוזחטיכךלמםנןסעפףצץקרשת"), "tcdsvuzjyhflknobixgp;m.era,")
    }

    func testWordsInBothDirections() {
        XCTAssertEqual(toHebrew("akuo"), "שלום")
        XCTAssertEqual(toEnglish("יקךךם"), "hello")
    }

    func testPunctuationKeys() {
        XCTAssertEqual(toHebrew("`[];',./"), ";][ף,תץ.")
        XCTAssertEqual(toEnglish(";][ף,תץ."), "`[];',./")
    }

    func testShiftedBracketsAreMirrored() {
        XCTAssertEqual(toHebrew("(){}<>"), ")(}{><")
        XCTAssertEqual(LayoutConverter.convert(")יקךךם(")?.text, "(hello)")
    }

    func testFinalLettersUseTheirOwnKeys() {
        XCTAssertEqual(toHebrew("nobim.p;fl"), "מםנןצץפףכך")
        XCTAssertEqual(toEnglish("מםנןצץפףכך"), "nobim.p;fl")
        XCTAssertEqual(toHebrew("tr. fx; srl di"), "ארץ כסף דרך גן")
    }

    func testRoundTripRestoresOriginalText() {
        let englishKeys = "`qwertyuiop[]asdfghjkl;'zxcvbnm,./(){}<>"
        XCTAssertEqual(toEnglish(toHebrew(englishKeys)), englishKeys)
        let hebrew = "שלום, מה שלומך?"
        XCTAssertEqual(toHebrew(toEnglish(hebrew)), hebrew)
    }

    func testSentencesTypedInTheWrongLayout() {
        XCTAssertEqual(LayoutConverter.convert("akuo' nv akunl?")?.text, "שלום, מה שלומך?")
        XCTAssertEqual(LayoutConverter.convert("Hןת איקרקץ")?.text, "Hi, there.")
    }

    func testMixedTextKeepsOtherScriptDigitsAndWhitespace() {
        XCTAssertEqual(LayoutConverter.convert("akuo 123!")?.text, "שלום 123!")
        XCTAssertEqual(LayoutConverter.convert("Hקךךם Wםרךג")?.text, "Hello World")
        XCTAssertEqual(LayoutConverter.convert("hello שלום")?.text, "יקךךם שלום")
        XCTAssertEqual(toHebrew("abc 123\n\t456"), "שנב 123\n\t456")
    }

    func testUppercaseLatinMapsToHebrew() {
        XCTAssertEqual(LayoutConverter.convert("AKUO")?.text, "שלום")
    }

    func testAppleHebrewLayoutVariants() {
        XCTAssertEqual(toEnglish("׳ישא"), "what")
        XCTAssertEqual(toEnglish("״₪"), "\"&")
    }

    func testDirectionDetection() {
        XCTAssertEqual(LayoutConverter.detectDirection(of: "hello"), .englishToHebrew)
        XCTAssertEqual(LayoutConverter.detectDirection(of: "שלום"), .hebrewToEnglish)
        XCTAssertEqual(LayoutConverter.detectDirection(of: "hello שלום עולם"), .hebrewToEnglish)
        XCTAssertEqual(LayoutConverter.convert("akuo")?.direction.target, .hebrew)
        XCTAssertEqual(LayoutConverter.convert("יקךךם")?.direction.target, .english)
    }

    func testTieIsDecidedByTheLastLetter() {
        XCTAssertEqual(LayoutConverter.detectDirection(of: "Hן"), .hebrewToEnglish)
        XCTAssertEqual(LayoutConverter.detectDirection(of: "שלום akuo"), .englishToHebrew)
    }

    func testEmptyAndLetterlessTextIsLeftAlone() {
        XCTAssertNil(LayoutConverter.detectDirection(of: ""))
        XCTAssertNil(LayoutConverter.convert(""))
        XCTAssertNil(LayoutConverter.convert("123 ,./\n"))
        XCTAssertEqual(toHebrew(""), "")
    }
}
