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
      let ids = exam == .dtb ? Array(1...20) + Array(22...41) + Array(46...57) : Array(1...60)
      XCTAssertEqual(exam.stages.flatMap(\.numbers), ids)
      XCTAssertEqual(exam.numbers, ids)
      var answers: [Int: String] = [:]
      for group in exam.groups {
        for n in group.range {
          let correct = exam.solution(n)
          XCTAssertTrue(group.options(n).contains(correct))
          answers[n] = correct
        }
      }
      XCTAssertEqual(exam.score([:]), 0)
      XCTAssertEqual(exam.score(answers), exam.maximum)
      XCTAssertEqual(exam.maximum, exam == .dtb ? 126 : exam == .general ? 180 : 50)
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

final class DTBTests: XCTestCase {
  func testEditionAndSections() {
    let exam = MockExam.dtb
    XCTAssertEqual(
      MockExam.identify(
        pdfSHA256: "f4c07dfbf70bff1ad0a97b2917027b1b32ef3997042a55b194ca3e674c8701cf"), exam)
    XCTAssertEqual(exam.stages.map(\.minutes), [65, 25, 35, 16])
    XCTAssertEqual(exam.stages.dropLast().reduce(0) { $0 + $1.minutes }, 125)
    XCTAssertEqual(exam.stages.filter(\.listening).count, 1)
    XCTAssertEqual(exam.stages.flatMap(\.prompts).count, 6)
    XCTAssertEqual(exam.numbers.count, 52)
    XCTAssertEqual(exam.answerPage, 54)
    XCTAssertEqual(
      exam.score([1: "f", 6: "-", 8: "+", 13: "x", 21: "a", 41: "a", 46: "h", 57: "b"]), 16)
  }

  func testSectionLimitsAndSpeakingDraw() {
    var a = MockAttempt()
    let now = Date()
    a.begin(.dtb, at: now)
    for (number, answer) in [(6, "a"), (7, "-"), (21, "c"), (22, "-")] {
      a.answer(answer, number: number, exam: .dtb, at: now)
    }
    XCTAssertTrue(a.answers.isEmpty)
    a.answer("-", number: 6, exam: .dtb, at: now)
    a.submit()
    a.begin(.dtb, at: now)
    a.answer("-", number: 22, exam: .dtb, at: now)
    a.answer("+", number: 6, exam: .dtb, at: now)
    XCTAssertEqual(a.answers, [6: "-", 22: "-"])
    a.submit()
    a.begin(.dtb, at: now)
    a.submit()
    XCTAssertNil(a.speakingTopics)
    a.begin(.dtb, at: now)
    let draw = Set(a.speakingTopics ?? [])
    XCTAssertEqual(draw.count, 4)
    XCTAssertTrue(draw.isSubset(of: Set(1...8)))
  }

  func testManualEvaluationAndPersistence() throws {
    var a = MockAttempt()
    for n in MockExam.dtb.numbers { a.answers[n] = MockExam.dtb.solution(n) }
    XCTAssertNil(DTBResult(a).total)
    XCTAssertNil(DTBResult(a).meetsTarget)
    a.ratings = [:]
    for row in DTBResult.writing + DTBResult.speaking { a.ratings?[row.id] = row.points.first }
    let saved = try JSONDecoder().decode(MockAttempt.self, from: JSONEncoder().encode(a))
    let result = DTBResult(saved)
    XCTAssertEqual(result.total, 240)
    XCTAssertEqual(result.meetsTarget, true)
    XCTAssertEqual(result.written, 60)
    XCTAssertEqual(result.oral, 60)
    a.ratings?["21 · E-posta"] = 99
    XCTAssertNil(DTBResult(a).total)
  }

  func testCompensationRule() {
    var a = MockAttempt()
    a.ratings = [:]
    for row in DTBResult.writing + DTBResult.speaking { a.ratings?[row.id] = row.points.first }
    for n in Array(1...8) + Array(22...33) { a.answers[n] = MockExam.dtb.solution(n) }
    XCTAssertEqual(DTBResult(a).meetsTarget, true)
    a.answers[8] = nil
    XCTAssertEqual(DTBResult(a).meetsTarget, false)
    a.answers[8] = "+"
    a.answers[33] = nil
    XCTAssertEqual(DTBResult(a).meetsTarget, false)
  }
}
