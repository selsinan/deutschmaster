import XCTest

@testable import StudyCore

final class MockExamTests: XCTestCase {
  func testSeparateRoutes() {
    XCTAssertTrue(Level.B2.exams.contains(Track.plus))
    XCTAssertTrue(Level.B2.exams.contains(Track.beruf))
    XCTAssertNotEqual(
      Track(level: .B2, exam: Track.plus).key, Track(level: .B2, exam: Track.beruf).key)
    XCTAssertNil(MockExam.identify(pdfSHA256: "other-edition"))
  }

  func testEveryQuestionAndMaximum() {
    for exam in MockExam.allCases {
      XCTAssertEqual(exam.stages.flatMap(\.numbers), Array(1...60))
      XCTAssertEqual(exam.groups.flatMap { Array($0.range) }, Array(1...60))
      var answers: [Int: String] = [:]
      for group in exam.groups {
        for n in group.range {
          let correct = exam.solution(n)
          XCTAssertTrue(group.alphabet.contains(correct))
          answers[n] = correct
        }
      }
      XCTAssertEqual(exam.score([:]), 0)
      XCTAssertEqual(exam.score(answers), exam.maximum)
      XCTAssertEqual(exam.maximum, exam == .general ? 180 : 50)
      for stage in exam.stages {
        if let pages = stage.pages { XCTAssertLessThan(pages.upperBound, exam.rubric) }
      }
    }
  }

  func testWeightedPartial() {
    XCTAssertEqual(
      MockExam.general.score([1: "b", 14: "x", 21: "b", 41: "+", 46: "+", 60: "-"]), 16.5)
    XCTAssertEqual(MockExam.plus.score([1: "c", 21: "+", 41: "c", 60: "o"]), 3)
  }

  func testTimerAndPersistence() throws {
    let now = Date()
    var attempt = MockAttempt()
    attempt.begin(.general, at: now)
    attempt.begin(.general, at: now.addingTimeInterval(60))
    XCTAssertEqual(attempt.remaining(at: now), 5400)
    attempt.answer("x", number: 1, exam: .general, at: now)
    attempt.answer("+", number: 41, exam: .general, at: now)
    XCTAssertTrue(attempt.answers.isEmpty)
    attempt.answer("b", number: 1, exam: .general, at: now)
    attempt.answer("b", number: 1, exam: .general, at: now)
    XCTAssertNil(attempt.answers[1])
    attempt.answer("b", number: 1, exam: .general, at: now)
    attempt = try JSONDecoder().decode(MockAttempt.self, from: JSONEncoder().encode(attempt))
    let end = now.addingTimeInterval(5400)
    attempt.answer("c", number: 1, exam: .general, at: end)
    attempt.expire(at: end)
    attempt.submit()
    XCTAssertEqual(attempt.index, 1)
    XCTAssertEqual(attempt.answers, [1: "b"])
    XCTAssertNil(attempt.deadline)
    attempt.begin(.general, at: end)
    XCTAssertEqual(attempt.remaining(at: end), 1200)
    attempt.answer("a", number: 1, exam: .general, at: end)
    XCTAssertEqual(attempt.answers[1], "b")
  }
}
