import XCTest

@testable import StudyCore

final class ReleaseFlowTests: XCTestCase {
  func testGoalOrder() {
    var book = ProgressBook()
    for key in ["daily", "Lesen", "Hören", "Schreiben", "Sprechen"] {
      XCTAssertEqual(book.nextGoal, key)
      book.tasks.insert(key)
    }
    XCTAssertNil(book.nextGoal)
    book.tasks.remove("Hören")
    XCTAssertEqual(book.nextGoal, "Hören")
  }
  func testCorrections() throws {
    for (input, word, meaning) in [
      ("stüxk", "das Stück", "parça"), ("ünerraschung", "die Überraschung", "sürpriz"),
    ] {
      let card = try XCTUnwrap(CardLookup(input).suggestion)
      XCTAssertEqual(card.word, word)
      XCTAssertTrue(card.tr.contains(meaning))
      XCTAssertEqual(CardLookup(card.word).ready?.usages.count, 2)
    }
    XCTAssertNotNil(CardLookup.firstExample("Brötchen"))
  }
  func testEditions() {
    for level in Level.allCases {
      for exam in level.exams {
        let track = Track(level: level, exam: exam)
        let sets = (31...35).map { DailyCourse(track: track, number: $0) }
        XCTAssertEqual(Set(sets.map(\.examTitle)).count, 5)
        for set in sets {
          XCTAssertEqual(set.examReading.count, 3)
          XCTAssertFalse(set.examAudio.questions.isEmpty)
          XCTAssertFalse(set.examWriting.isEmpty)
          for q in set.examReading + set.examAudio.questions {
            XCTAssertTrue(q.options.indices.contains(q.answer))
            XCTAssertEqual(Set(q.options).count, q.options.count, "\(exam) \(q.prompt)")
          }
          for line in set.examEvidence { XCTAssertTrue(set.lesson.text.contains(line)) }
        }
        XCTAssertGreaterThanOrEqual(Lesson.course(track).count + DailyCourse.starterCount, 10)
        XCTAssertGreaterThanOrEqual(
          ListeningDialogue.course(track).count + DailyCourse.starterCount, 10)
        XCTAssertEqual(
          Set((0..<12).map { DailyCourse(track: track, number: $0).speaking.id }).count, 12)
      }
    }
  }
}
