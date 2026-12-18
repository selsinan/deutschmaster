import XCTest

@testable import StudyCore

final class CountdownDeckTests: XCTestCase {
  func testCountdownUsesCivilDays() throws {
    let berlin = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
    let ny = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
    var cal = Calendar(identifier: .gregorian)
    cal.timeZone = berlin
    let before = try XCTUnwrap(
      cal.date(from: DateComponents(year: 2026, month: 3, day: 28, hour: 23, minute: 59)))
    let target = try XCTUnwrap(
      cal.date(from: DateComponents(year: 2026, month: 3, day: 30, hour: 10)))
    let plan = ExamCountdown(target, zone: berlin)
    XCTAssertEqual(plan.remaining(at: before, zone: berlin), 2)
    XCTAssertEqual(plan.remaining(at: before.addingTimeInterval(60), zone: berlin), 1)
    XCTAssertEqual(plan.remaining(at: target, zone: berlin), 0)
    XCTAssertEqual(plan.remaining(at: target.addingTimeInterval(86400), zone: berlin), -1)
    cal.timeZone = ny
    XCTAssertEqual(cal.component(.day, from: try XCTUnwrap(plan.date(in: ny))), 30)
  }

  func testSyncAndLegacy() throws {
    let prior = """
      {"personal":[],"missed":{},"reviews":{},"learned":["lesen"],"drop":[],
      "attempts":12,"hits":9,"drafts":{},"lessonIndex":1,"tasks":["Lesen"]}
      """
    var base = try JSONDecoder().decode(ProgressBook.self, from: Data(prior.utf8))
    XCTAssertEqual(base.learned, ["lesen"])
    XCTAssertNil(base.repeatIDs)
    XCTAssertNil(base.countdown)
    base.countdown = ExamCountdown(Date())
    var hidden = base
    hidden.countdown?.visible = false
    var other = base
    other.queueCard("test")
    let merge = Reconcile(policy: .ask)
    let merged = try merge.book(base, hidden, other)
    XCTAssertEqual(merged.countdown?.visible, false)
    XCTAssertEqual(merged.repeatIDs, ["test"])
    var removed = merged
    removed.countdown = nil
    XCTAssertNil(try merge.book(merged, merged, removed).countdown)
    XCTAssertEqual(
      try JSONDecoder().decode(ProgressBook.self, from: JSONEncoder().encode(merged)), merged)
  }

  func testCompleteRestoreAndReview() throws {
    let card = try XCTUnwrap(Lexicon.all.last)
    var book = ProgressBook()
    book.answer(card, correct: false)
    let previous = book.reviews[card.id]
    book.completeCard(card.id)
    XCTAssertTrue(book.reviewQueue([card]).isEmpty)
    XCTAssertNil(book.missed[card.id])
    book.queueCard(card.id)
    book.queueCard(card.id)
    XCTAssertEqual(book.reviewQueue(Lexicon.all).first, card)
    XCTAssertEqual(book.repeatDeck(Lexicon.all), [card])
    XCTAssertEqual(book.reviews[card.id], previous)
    book.answer(card, correct: false)
    XCTAssertEqual(book.repeatDeck([card]), [card])
    book.answer(card, correct: true)
    XCTAssertTrue(book.repeatDeck([card]).isEmpty)
    book.queueCard(card.id)
    book.completeCard(card.id)
    XCTAssertFalse(book.repeatIDs?.contains(card.id) == true)
  }

  func testLevelRulesAndExamples() {
    for level in Level.allCases {
      let rules = GrammarRule.cards(for: level)
      XCTAssertFalse(rules.isEmpty)
      for rule in rules {
        XCTAssertTrue(rule.id.hasPrefix(level.rawValue + "_"))
        XCTAssertFalse(rule.focus.isEmpty)
        XCTAssertGreaterThanOrEqual(Set(rule.examplePrompts).count, 3, rule.id)
        for sentence in rule.examplePrompts {
          XCTAssertEqual(sentence.components(separatedBy: "___").count, 2, sentence)
        }
      }
    }
  }
}
