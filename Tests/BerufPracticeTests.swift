import XCTest
@testable import StudyCore

final class BerufPracticeTests: XCTestCase {
  func testOriginalEditions() {
    XCTAssertEqual(Set(BerufPractice.sets.map(\.examTitle)).count, 2)
    for set in BerufPractice.sets {
      XCTAssertEqual(set.track.modules, [.read, .readWrite, .listen, .listenWrite, .languageWrite, .speak])
      XCTAssertNotEqual(set.passage(for: .read), set.passage(for: .readWrite))
      XCTAssertFalse(set.speaking.prompt.isEmpty)
      XCTAssertFalse(set.dialogue.turns.isEmpty)
      XCTAssertEqual(set.track.modules.compactMap(set.writing(for:)).count, 3)
      for language in ["TR", "EN", "DE"] {
        let items = set.track.modules.flatMap { set.questions(for: $0, language: language) }
        XCTAssertEqual(items.count, 7)
        for q in items {
          XCTAssertTrue(q.choices.indices.contains(q.correct))
          XCTAssertEqual(Set(q.choices).count, q.choices.count)
          XCTAssertFalse(q.explanation.isEmpty)
        }
      }
      for item in set.examAudio.questions {
        XCTAssertTrue(set.examAudio.turns.indices.contains(item.evidence - 1))
      }
    }
  }
}
