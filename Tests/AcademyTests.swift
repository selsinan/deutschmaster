import XCTest

@testable import StudyCore

final class AcademyTests: XCTestCase {
  func testCurriculum() {
    var identifiers = Set<String>()
    for level in [Level.A1, .A2, .B1, .B2] {
      let topics = AcademyTopic.course(level)
      XCTAssertEqual(topics.count, 15)
      for topic in topics {
        XCTAssertEqual(Set(topic.prompts).count, 5, topic.id)
        XCTAssertEqual(topic.rule.options.count, 3)
        for exercise in topic.exercises {
          XCTAssertTrue(identifiers.insert(exercise.id).inserted)
          XCTAssertEqual(exercise.prompt.components(separatedBy: "___").count, 2)
          XCTAssertTrue(
            exercise.matches(
              exercise.kind == .choose
                ? topic.rule.answer : exercise.kind == .fill ? exercise.answer : exercise.sentence))
          XCTAssertFalse(exercise.matches(""))
        }
      }
    }
    XCTAssertEqual(identifiers.count, 1200)
  }
}

extension AcademyTests {
  func testFourRoundsCoverEachTopicAndScheduleOnce() {
    let now = Date()
    for topic in AcademyTopic.all {
      var book = ProgressBook()
      for _ in 0..<4 {
        let block = topic.next(book.academy?[topic.id] ?? AcademyRecord(), count: 5)
        XCTAssertEqual(Set(block.map(\.prompt)).count, 5)
        XCTAssertEqual(Set(block.map { $0.kind.rawValue }).count, 4)
        for task in block { book.recordAcademy(task, correct: true, now: now) }
      }
      XCTAssertEqual(book.academy?[topic.id]?.solved.count, 20)
      XCTAssertEqual(book.academy?[topic.id]?.memory.stage, 1)
      XCTAssertTrue(book.rules?.isEmpty == true)
    }
  }

  func testReviewAndArchive() throws {
    let date = Date()
    var local = ProgressBook()
    let item = try XCTUnwrap(AcademyTopic.course(.A2).first?.exercises.first)
    local.recordAcademy(item, correct: false, now: date)
    let daily = AcademyTopic.daily(.A2, book: local, now: date)
    XCTAssertEqual(daily.first?.topic.id, item.topic.id)
    XCTAssertEqual(Set(daily.map(\.topic.id)).count, 5)
    XCTAssertNotNil(local.rules?[item.topic.id])
    XCTAssertEqual(local.academy?[item.topic.id]?.mistakes, 1)
    var remote = ProgressBook()
    let second = daily[1]
    remote.recordAcademy(second, correct: true, now: date)
    let merged = try Reconcile(policy: .ask).book(ProgressBook(), local, remote)
    XCTAssertEqual(merged.academy?.count, 2)
    let restored = try JSONDecoder().decode(ProgressBook.self, from: JSONEncoder().encode(merged))
    XCTAssertEqual(restored.academy, merged.academy)
    XCTAssertNil(
      try JSONDecoder().decode(ProgressBook.self, from: JSONEncoder().encode(ProgressBook()))
        .academy)
  }

  func testLimitedSignalsDoNotRetainText() throws {
    var book = ProgressBook()
    book.noteGrammar(in: "Gestern kam ich mit den Bus. Ich habe gegangen. Privatnotiz")
    XCTAssertEqual(Set(book.rules?.keys.map { $0 } ?? []), ["A2_DAT", "A2_PERFEKT"])
    XCTAssertFalse(
      String(decoding: try JSONEncoder().encode(book), as: UTF8.self).contains("Privatnotiz"))
    XCTAssertTrue(GrammarSignal.detect("Ich fahre mit den Bussen.").isEmpty)
    XCTAssertTrue(GrammarSignal.detect("Ich bin gegangen.").isEmpty)
    for signal in GrammarSignal.detect("Ich hat Zeit. Ich bin müde.") {
      XCTAssertNotNil(GrammarRule.find(signal.rule))
    }
  }

  func testCaseAndDictation() throws {
    let nominal = try XCTUnwrap(AcademyTopic.all.first { $0.id == "B2_NOM" })
    XCTAssertTrue(nominal.exercises[2].matches("Lesen"))
    XCTAssertFalse(nominal.exercises[2].matches("lesen"))
    let location = try XCTUnwrap(AcademyTopic.all.first { $0.id == "A2_ORT" })
    XCTAssertFalse(location.exercises[2].matches("den"))
    let task = location.exercises[3]
    XCTAssertTrue(task.matches(String(task.sentence.lowercased().dropLast())))
    XCTAssertFalse(task.matches(task.sentence.replacingOccurrences(of: "dem", with: "den")))
  }
}
