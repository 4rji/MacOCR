import Carbon
import XCTest
@testable import MacOCR

final class KeyboardTyperTests: XCTestCase {
    func testLineBreaksIncludingCRLFTypeReturn() {
        // Iterating "a\r\nb" yields "\r\n" as one Character.
        XCTAssertEqual("a\r\nb".map { KeyboardTyper.controlKeyCode(for: $0) }, [nil, 36, nil])
        XCTAssertEqual(KeyboardTyper.controlKeyCode(for: "\n"), 36)
        XCTAssertEqual(KeyboardTyper.controlKeyCode(for: "\r"), 36)
        XCTAssertEqual(KeyboardTyper.controlKeyCode(for: "\t"), 48)
        XCTAssertNil(KeyboardTyper.controlKeyCode(for: " "))
    }

    @MainActor
    func testDeadKeysAreNotMappedAsPlainKeys() throws {
        let filter = [kTISPropertyInputSourceID as String: "com.apple.keylayout.Spanish-ISO"] as CFDictionary
        guard let spanish = (TISCreateInputSourceList(filter, true)?.takeRetainedValue() as? [TISInputSource])?.first else {
            throw XCTSkip("Spanish ISO layout is not installed.")
        }
        let map = KeyboardTyper.asciiKeyMap(inputSource: spanish)
        XCTAssertNil(map["`"])
        XCTAssertNil(map["^"])
        XCTAssertNotNil(map["a"])
        XCTAssertEqual(map["A"]?.shift, true)
    }
}
