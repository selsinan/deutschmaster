import Foundation
import XCTest

@testable import StudyCore

final class StudyInsightsTests: XCTestCase {
  func testFirstReviewDoesNotCollapseTheChartToOneDay() throws {
    let calendar = Calendar.current
    let now = Date()
    var book = ProgressBook()
    book.reviewCard("one", now: now)
    for days in [7, 30] {
      let series = book.reviewWindow(days: days, now: now)
      XCTAssertEqual(series.count, days)
      XCTAssertTrue(series.dropLast().allSatisfy { $0.count == nil })
      XCTAssertEqual(series.last?.count, 1)
      let tomorrow = try XCTUnwrap(calendar.date(byAdding: .day, value: 1, to: now))
      XCTAssertEqual(book.reviewWindow(days: days, now: tomorrow).suffix(2).map(\.count), [1, 0])
    }
  }

  func testHistoryDeduplicatesAndPreservesEarlierDays() throws {
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())
    let yesterday = try XCTUnwrap(calendar.date(byAdding: .day, value: -1, to: today))
    var book = ProgressBook()
    XCTAssertTrue(book.history(days: 30).isEmpty)
    book.reviewCard("a", now: yesterday)
    book.reviewCard("a", now: yesterday)
    book.reviewCard("a", now: today)
    book.reviewCard("b", now: today)
    XCTAssertEqual(book.history(days: 7).map(\.count), [1, 2])
    XCTAssertEqual(book.counts(.day).reviewed, 2)
    let later = try XCTUnwrap(calendar.date(byAdding: .day, value: 30, to: today))
    book.reviewCard("c", now: later)
    XCTAssertEqual(book.reviewDays?.count, 1)
    XCTAssertEqual(book.history(days: 30, now: later).count, 30)
    XCTAssertEqual(book.history(days: 7, now: later).map(\.count), [0, 0, 0, 0, 0, 0, 1])
  }

  func testFavoritesAndHistoryMerge() throws {
    var base = ProgressBook()
    base.favorites = ["a"]
    var left = base
    var right = base
    left.favorites = ["b"]
    right.favorites = ["a", "c"]
    left.reviewCard("x")
    right.reviewCard("x")
    right.reviewCard("y")
    let merged = try Reconcile(policy: .ask).book(base, left, right)
    XCTAssertEqual(merged.favorites, ["b", "c"])
    XCTAssertEqual(merged.history(days: 7).last?.count, 2)
    XCTAssertEqual(
      try JSONDecoder().decode(ProgressBook.self, from: JSONEncoder().encode(merged)), merged)
  }

  func testPrivateNoteAndResumeAreExcludedFromArchive() throws {
    let suite = UUID().uuidString
    let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(suite)
    defer { try? FileManager.default.removeItem(at: folder) }
    let notes = LocalCardNotes(directory: folder)
    try notes.save("private", owner: "guest", key: "A1/der Bus")
    try notes.save("second", owner: "guest", key: "B2/der Bus")
    try notes.save("another", owner: suite, key: "A1/der Bus")
    XCTAssertEqual(try notes.read("guest")["A1/der Bus"], "private")
    try notes.save("", owner: "guest", key: "A1/der Bus")
    XCTAssertEqual(try notes.read("guest"), ["B2/der Bus": "second"])
    try notes.remove("guest")
    XCTAssertEqual(try notes.read(suite), ["A1/der Bus": "another"])
    defaults.set(["a"], forKey: "guest/recall/A1:telc Deutsch/daily")
    XCTAssertTrue(try StudyArchive.read("guest", defaults: defaults).empty)
  }

  func testExamPlanAndPriorities() {
    var book = ProgressBook()
    XCTAssertTrue(book.examPlan(remaining: -1).isEmpty)
    XCTAssertEqual(book.examPlan(remaining: 2).map(\.focus), [.mock, .light, .light])
    book.tasks = [Skill.read.rawValue]
    XCTAssertEqual(book.examPlan(remaining: 6).first?.focus, .skill(.listen))
    book.missed["x"] = Card(word: "x", tr: "y")
    XCTAssertEqual(book.examPlan(remaining: 30).count, 7)
    XCTAssertEqual(book.examPlan(remaining: 30).first?.focus, .mistakes)
    XCTAssertEqual(book.examPlan(remaining: 0).first?.focus, .light)
  }

  func testCategoriesAndExamples() {
    XCTAssertEqual(Card(word: "der Bus", tr: "otobüs").libraryKind, "İsim")
    XCTAssertEqual(
      Card(word: "lernen", tr: "öğrenmek", forms: "lernt · hat gelernt").libraryKind, "Fiil")
    XCTAssertEqual(Card(word: "heute", tr: "bugün").libraryKind, "Diğer")
    XCTAssertEqual(Set(ExpressionDeck.synonyms.map(\.example)).count, 250)
    for card in ExpressionDeck.synonyms {
      XCTAssertFalse(ExpressionDeck.contrast(card)?.isEmpty ?? true, card.word)
      XCTAssertGreaterThanOrEqual(card.example.filter { ".!?".contains($0) }.count, 2, card.word)
    }
  }
}
