import XCTest

@testable import StudyCore

final class StudyTests: XCTestCase {
  let general = Track(level: .B2, exam: "telc Deutsch")
  let job = Track(level: .B2, exam: Track.beruf)
  func testEmail() {
    let good = "test+mail@domain.de"
    XCTAssertTrue(Validation.email(good, confirm: good))
    XCTAssertFalse(Validation.email(good, confirm: "b@domain.de"))
    for bad in [
      "a@b", ".a@example.com", "a@-example.com", "a..b@test.com", "a@@b.de", "a. @x.de", "a@x.de\n",
    ] {
      XCTAssertFalse(Validation.email(bad, confirm: bad), bad)
    }
  }
  func testCode() {
    XCTAssertTrue(Validation.code("012345"))
    for length in 6...10 { XCTAssertTrue(Validation.code(String(repeating: "0", count: length))) }
    for value in ["1234", "12345", "12345678901", "１２３４５６", "abcdef", "12345 "] {
      XCTAssertFalse(Validation.code(value))
    }
    XCTAssertFalse(Validation.nickname("foo&bar"))
  }
  func testForms() {
    XCTAssertEqual(Lexicon.suggest("„ging!“")?.word, "gehen")
    XCTAssertEqual(Lexicon.suggest("verschiebt")?.word, "verschieben")
    XCTAssertEqual(Lexicon.suggest("den Auftrag")?.word, "der Auftrag")
    XCTAssertEqual(Lexicon.suggest("Lieferng")?.word, "die Lieferung")
    XCTAssertNil(Lexicon.suggest("???"))
    XCTAssertNil(Lexicon.suggest("ist"))
  }
  func testWheel() {
    for slice in 0..<8 {
      for delta in [-22.4, 0, 22.4] {
        XCTAssertEqual(Wheel.selected(1080 - Double(slice) * 45 + delta), slice)
      }
    }
    XCTAssertEqual(Wheel.selected(-22.5), 1)
  }
  func testRandomRound() {
    var round = Round()
    round.restart(Lexicon.all)
    XCTAssertEqual(Set(round.queue).count, 20)
    let first = round.queue.first
    round.advance(repeatLater: true)
    XCTAssertEqual(round.queue.last, first)
    round.advance(repeatLater: false)
    XCTAssertEqual(round.queue.count, 19)
    round.restart([])
    round.advance(repeatLater: true)
    XCTAssertTrue(round.queue.isEmpty)
  }
  func testDailyReview() throws {
    var book = ProgressBook()
    // Keep the ten-minute retry before the next day's reviews, even for late-night runs.
    let date = Calendar.current.startOfDay(for: Date()).addingTimeInterval(12 * 3600)
    let cards = Lexicon.pool(job, personal: [])
    XCTAssertTrue(book.refresh(cards, now: date))
    XCTAssertEqual(book.drop.count, 5)
    for card in cards.prefix(5) { book.answer(card, correct: true, now: date) }
    let mistake = cards[7]
    book.answer(mistake, correct: false, now: date)
    XCTAssertFalse(book.refresh(cards, now: date))
    XCTAssertTrue(book.refresh(cards, now: date.addingTimeInterval(90000)))
    XCTAssertEqual(book.drop.first, mistake.id)
    let data = try JSONEncoder().encode(book)
    XCTAssertEqual(try JSONDecoder().decode(ProgressBook.self, from: data).drop, book.drop)
  }
  func testContent() {
    XCTAssertGreaterThanOrEqual(Lexicon.all.count, 77)
    XCTAssertNotEqual(Lesson.forTrack(job).question, Lesson.forTrack(general).question)
    XCTAssertNotEqual(job.key, general.key)
    for level in Level.allCases {
      for exam in level.exams {
        let t = Track(level: level, exam: exam)
        let cards = Lexicon.pool(t, personal: [])
        XCTAssertGreaterThanOrEqual(Set(cards).count, 20)
        XCTAssertGreaterThanOrEqual(Lexicon.groups[t.topic]?.count ?? 0, 5)
        XCTAssertFalse(Lesson.forTrack(t).text.isEmpty)
      }
    }
    for card in Lexicon.all {
      XCTAssertEqual(card.chunks.replacingOccurrences(of: "-", with: ""), card.bare)
    }
  }
  func testGaps() {
    XCTAssertEqual(Gap.topics.count, 10)
    for gap in Gap.topics {
      for (i, key) in gap.answers.enumerated() {
        XCTAssertTrue(Gap.pills.contains(key))
        XCTAssertTrue(gap.matches(" " + key.uppercased(), at: i))
        XCTAssertFalse(gap.matches("", at: i))
      }
    }
  }

  func testVerificationRequiresServerConfirmation() throws {
    func data(_ confirmed: String) -> Data {
      Data(
        #"{"access_token":"sample","user":{"id":"00000000-0000-0000-0000-000000000001","email_confirmed_at":\#(confirmed)}}"#
          .utf8)
    }
    XCTAssertThrowsError(try Cloud.confirmedSession(data("null")))
    XCTAssertThrowsError(try Cloud.confirmedSession(Data()))
    XCTAssertNoThrow(try Cloud.confirmedSession(data(#""2026-03-01T10:00:00Z""#)))
  }
  func testB2Scenarios() {
    let all = Lesson.course(job) + Lesson.course(general)
    XCTAssertGreaterThanOrEqual(Set(all.map(\.title)).count, 20)
    for lesson in all {
      XCTAssertNotEqual(lesson.right, lesson.wrong)
      XCTAssertNotEqual(lesson.heard, lesson.distractor)
    }
  }
  func testMistakesAndIntervals() {
    var book = ProgressBook()
    let card = Card(word: "die Daumen drücken", tr: "şans dilemek")
    let now = Date()
    book.answer(card, correct: false, now: now)
    XCTAssertEqual(book.missed[card.id], card)
    book.answer(card, correct: true, now: now)
    XCTAssertTrue(book.missed.isEmpty)
    let expected = Calendar.current.date(
      byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: now))
    XCTAssertEqual(book.reviews[card.id]?.due, expected)
  }
}
