import XCTest
@testable import StudyCore

final class BerufExamTests: XCTestCase {
  func testStructureAndKeys() {
    XCTAssertEqual(Set(BerufExam.all.map(\.id)).count, 2)
    XCTAssertEqual(BerufExam.minutes, [45, 20, 20, 5, 35, 16])
    for paper in BerufExam.all {
      XCTAssertEqual(paper.sections.map(\.count), [4, 1, 4, 1, 3, 3])
      XCTAssertEqual(paper.questions.map(\.id), Array(1...58))
      XCTAssertEqual(paper.questions.filter { $0.options.isEmpty }.map(\.id), [21,42,43,44,45,58])
      XCTAssertEqual(paper.sections[2].map { $0.clips.count }, [3,4,1,5])
      XCTAssertEqual(paper.sections[3][0].clips.count, 1)
      for part in paper.sections.flatMap({ $0 }) {
        XCTAssertEqual(part.items.compactMap { part.clipIndex(before: $0.id) }, Array(part.clips.indices))
        XCTAssertTrue(part.clips.allSatisfy { !$0.isEmpty && $0.allSatisfy { !$0.isEmpty } })
      }
      for q in paper.questions {
        XCTAssertEqual(Set(q.options).count, q.options.count)
        guard !q.options.isEmpty else { XCTAssertFalse(q.explanation.isEmpty); continue }
        XCTAssertEqual(q.letters.count, q.options.count)
        XCTAssertTrue(q.letters.contains(q.answer))
        let group = MockExam.dtb.groups.first { $0.range.contains(q.id) }
        XCTAssertEqual(group?.options(q.id), q.letters.joined())
      }
      for range in [1...5, 10...13, 28...31, 46...51] {
        let answers = paper.questions.filter { range.contains($0.id) }.map(\.answer)
        XCTAssertEqual(Set(answers).count, range.count)
      }
    }
  }

  func testIndependentScoring() {
    for paper in BerufExam.all {
      var attempt = MockAttempt()
      for q in paper.questions where !q.answer.isEmpty { attempt.answers[q.id] = q.answer }
      let result = DTBResult(attempt, paper: paper)
      XCTAssertEqual(result.reading, 60)
      XCTAssertEqual(result.listening, 60)
      XCTAssertEqual(result.language, 6)
      XCTAssertNil(result.total)
      attempt.ratings = Dictionary(uniqueKeysWithValues:
        (DTBResult.writing + DTBResult.speaking).map { ($0.id, $0.points[0]) })
      XCTAssertEqual(DTBResult(attempt, paper: paper).total, 240)
      XCTAssertNotEqual(DTBResult(attempt).total, 240)
      attempt.answers[1] = nil
      XCTAssertEqual(DTBResult(attempt, paper: paper).total, 237)
    }
  }

  func testTimedResume() throws {
    let paper = BerufExam.all[0]
    var state = BerufSession()
    let now = Date()
    for i in BerufExam.stages.indices {
      state.begin(at: now)
      state.begin(at: now.addingTimeInterval(10))
      XCTAssertEqual(state.attempt.remaining(at: now), BerufExam.minutes[i] * 60)
      state.part = paper.sections[i].count - 1
      state.heard.insert("2-0-0")
      state.attempt.drafts["21"] = "Entwurf"
      state = try JSONDecoder().decode(BerufSession.self, from: JSONEncoder().encode(state))
      XCTAssertTrue(state.valid(for: paper))
      state.expire(at: now.addingTimeInterval(10000))
      XCTAssertEqual(state.attempt.index, i+1)
      XCTAssertEqual(state.part, 0)
    }
    XCTAssertTrue(state.complete)
    XCTAssertEqual(state.attempt.drafts["21"], "Entwurf")
    XCTAssertTrue(state.heard.contains("2-0-0"))
    state.begin(at: now)
    XCTAssertNil(state.attempt.deadline)
  }
}
