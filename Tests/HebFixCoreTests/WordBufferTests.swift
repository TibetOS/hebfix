import HebFixCore
import XCTest

final class WordBufferTests: XCTestCase {
    func testSpaceCommitsCurrentToLast() {
        var buffer = WordBuffer()
        buffer.append(BufferedKey(keyCode: 0)) // a
        buffer.append(BufferedKey(keyCode: 1)) // s
        XCTAssertEqual(buffer.current.count, 2)
        XCTAssertTrue(buffer.last.isEmpty)

        buffer.commitWord()
        XCTAssertTrue(buffer.current.isEmpty)
        XCTAssertEqual(buffer.last.map(\.keyCode), [0, 1])
    }

    func testWordForConversionPrefersCurrent() {
        var buffer = WordBuffer()
        buffer.append(BufferedKey(keyCode: 12))
        buffer.commitWord()
        buffer.append(BufferedKey(keyCode: 13))
        XCTAssertEqual(buffer.wordForConversion.map(\.keyCode), [13])
    }

    func testWordForConversionFallsBackToLast() {
        var buffer = WordBuffer()
        buffer.append(BufferedKey(keyCode: 12))
        buffer.commitWord()
        XCTAssertEqual(buffer.wordForConversion.map(\.keyCode), [12])
    }

    func testBackspaceOnlyTouchesCurrent() {
        var buffer = WordBuffer()
        buffer.append(BufferedKey(keyCode: 0))
        buffer.commitWord()
        buffer.append(BufferedKey(keyCode: 1))
        buffer.append(BufferedKey(keyCode: 2))
        buffer.backspace()
        XCTAssertEqual(buffer.current.map(\.keyCode), [1])
        XCTAssertEqual(buffer.last.map(\.keyCode), [0])

        buffer.backspace()
        XCTAssertTrue(buffer.current.isEmpty)
        buffer.backspace() // must not steal from last
        XCTAssertEqual(buffer.last.map(\.keyCode), [0])
    }

    func testClearAll() {
        var buffer = WordBuffer()
        buffer.append(BufferedKey(keyCode: 0))
        buffer.commitWord()
        buffer.append(BufferedKey(keyCode: 1))
        buffer.clearAll()
        XCTAssertTrue(buffer.current.isEmpty)
        XCTAssertTrue(buffer.last.isEmpty)
        XCTAssertFalse(buffer.hasWordForConversion)
    }

    func testBoundaryClassification() {
        XCTAssertEqual(WordBoundaryKey.classify(keyCode: 49), .spaceOrTab)
        XCTAssertEqual(WordBoundaryKey.classify(keyCode: 48), .spaceOrTab)
        XCTAssertEqual(WordBoundaryKey.classify(keyCode: 36), .clearAll)
        XCTAssertEqual(WordBoundaryKey.classify(keyCode: 76), .clearAll)
        XCTAssertEqual(WordBoundaryKey.classify(keyCode: 53), .clearAll)
        XCTAssertEqual(WordBoundaryKey.classify(keyCode: 51), .backspace)
        XCTAssertEqual(WordBoundaryKey.classify(keyCode: 56), .ignore) // shift
        XCTAssertEqual(WordBoundaryKey.classify(keyCode: 0), .letterLike) // a
    }

    func testDoubleTapShiftWithinWindow() {
        var detector = DoubleTapShiftDetector(window: 0.4)
        let t0 = Date(timeIntervalSince1970: 1000)
        XCTAssertFalse(detector.registerShiftUp(at: t0))
        XCTAssertTrue(detector.registerShiftUp(at: t0.addingTimeInterval(0.3)))
    }

    func testDoubleTapShiftOutsideWindow() {
        var detector = DoubleTapShiftDetector(window: 0.4)
        let t0 = Date(timeIntervalSince1970: 1000)
        XCTAssertFalse(detector.registerShiftUp(at: t0))
        XCTAssertFalse(detector.registerShiftUp(at: t0.addingTimeInterval(0.6)))
    }
}
