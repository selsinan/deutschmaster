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
  func testTodayCountsKnownTasksAcrossLanguageChanges() {
    var book = ProgressBook()
    book.tasks = ["daily", "Lesen", "old-task"]
    XCTAssertEqual(book.completedGoalCount, 2)
    XCTAssertEqual(book.nextGoal, "Hören")
    book.tasks.formUnion(ProgressBook.dailyGoals)
    XCTAssertEqual(book.completedGoalCount, 5)
    XCTAssertNil(book.nextGoal)
    XCTAssertTrue(book.tasks.contains("old-task"))
  }

  func testActiveRecallThreshold() {
    var book = ProgressBook()
    XCTAssertFalse(book.needsActiveRecall)
    book.attempts = 4
    book.hits = 3
    XCTAssertFalse(book.needsActiveRecall)
    book.hits = 2
    XCTAssertTrue(book.needsActiveRecall)
  }

  func testGamesAndDialoguesHaveDistinctHomes() throws {
    let games = PracticeMode.Category.allCases.flatMap(\.games)
    XCTAssertEqual(games.count, 8)
    XCTAssertEqual(Set(games), Set(PracticeMode.allCases).subtracting([.daily, .errors]))
    XCTAssertTrue(PracticeMode.Category.words.games.contains(.synonym))
    let plan = try XCTUnwrap(Mission.planning)
    XCTAssertEqual(plan.id, "Gemeinsam etwas planen")
    XCTAssertEqual(Mission.everyday.count, 12)
    XCTAssertEqual(Set(Mission.everyday.map(\.id) + [plan.id]), Set(Mission.all.map(\.id)))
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
