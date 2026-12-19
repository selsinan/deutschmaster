import XCTest
@testable import StudyCore

final class WorkplaceClozeTests: XCTestCase {
  func testWorkplaceTexts() throws {
    var titles = Set<String>()
    var sentences = Set<String>()
    for level in Level.allCases {
      let texts = ClozeText.workplace(level)
      XCTAssertEqual(texts.count, [.C1, .C2].contains(level) ? 0 : 4)
      for text in texts {
        XCTAssertTrue(titles.insert(text.title).inserted)
        XCTAssertEqual(text.lines.count, 5)
        XCTAssertEqual(text.ids.count, 4)
        XCTAssertTrue(text.ids.contains { $0.hasPrefix(level.rawValue) })
        for (line, id) in zip(text.lines.dropFirst(), text.ids) {
          XCTAssertEqual(line.components(separatedBy: "___").count, 2)
          XCTAssertTrue(level.includes(String(id.prefix(2))))
          let rule = try XCTUnwrap(GrammarRule.find(id))
          XCTAssertEqual(rule.options.filter { $0 == rule.answer }.count, 1)
          XCTAssertTrue(sentences.insert(line.replacingOccurrences(of: "___", with: rule.answer)).inserted)
        }
      }
    }
    XCTAssertEqual(sentences.count, 64)
  }
}
