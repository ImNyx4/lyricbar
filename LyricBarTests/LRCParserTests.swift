import XCTest
@testable import LyricBar

final class LRCParserTests: XCTestCase {
    func testBasicParsing() {
        let lrc = """
        [00:12.00] Hello world
        [00:17.50] Second line
        [01:05.30] Third line
        """
        let lines = LRCParser.parse(lrc)
        XCTAssertEqual(lines.count, 3)
        XCTAssertEqual(lines[0].timestamp, 12.0, accuracy: 0.01)
        XCTAssertEqual(lines[0].text, "Hello world")
        XCTAssertEqual(lines[1].timestamp, 17.5, accuracy: 0.01)
        XCTAssertEqual(lines[2].timestamp, 65.3, accuracy: 0.01)
    }

    func testEmptyLines() {
        let lrc = """
        [00:05.00]
        [00:10.00] Some text
        """
        let lines = LRCParser.parse(lrc)
        XCTAssertEqual(lines.count, 2)
        XCTAssertEqual(lines[0].text, "")
        XCTAssertEqual(lines[1].text, "Some text")
    }

    func testMultipleTimestamps() {
        let lrc = "[00:05.00][00:10.00] Repeated line"
        let lines = LRCParser.parse(lrc)
        XCTAssertEqual(lines.count, 2)
        XCTAssertEqual(lines[0].timestamp, 5.0, accuracy: 0.01)
        XCTAssertEqual(lines[1].timestamp, 10.0, accuracy: 0.01)
        XCTAssertEqual(lines[0].text, "Repeated line")
        XCTAssertEqual(lines[1].text, "Repeated line")
    }

    func testSortedByTimestamp() {
        let lrc = """
        [01:00.00] Later
        [00:30.00] Middle
        [00:01.00] First
        """
        let lines = LRCParser.parse(lrc)
        XCTAssertEqual(lines[0].text, "First")
        XCTAssertEqual(lines[1].text, "Middle")
        XCTAssertEqual(lines[2].text, "Later")
    }

    func testMetadataTagsIgnored() {
        let lrc = """
        [ti:Song Title]
        [ar:Artist Name]
        [00:05.00] Actual lyric
        """
        let lines = LRCParser.parse(lrc)
        XCTAssertEqual(lines.count, 1)
        XCTAssertEqual(lines[0].text, "Actual lyric")
    }

    func testEmptyInput() {
        let lines = LRCParser.parse("")
        XCTAssertTrue(lines.isEmpty)
    }
}
