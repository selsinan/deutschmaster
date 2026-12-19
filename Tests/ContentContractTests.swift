import XCTest
@testable import StudyCore

final class ContentContractTests: XCTestCase {
  func testRetiredDailyCardsDoNotResetProgress() {
    var book = ProgressBook()
    let now = Date()
    book.lastDay = now
    book.drop = ["ine", "das wasser", "retired"]
    book.learned = ["retired", "die tasche"]
    book.tasks = ["reading"]
    book.lessonIndex = 3
    let cards = Lexicon.groups["A1"] ?? []
    XCTAssertFalse(book.refresh(cards, now: now, lessonCount: 6, level: .A1))
    XCTAssertEqual(Array(book.drop.prefix(3)), ["der apfel", "das wasser", "retired"])
    XCTAssertEqual(book.tasks, ["reading"])
    XCTAssertEqual(book.lessonIndex, 3)
    XCTAssertEqual(book.learned, ["retired", "die tasche"])
  }

  func testDailyLimitChangesWithoutResettingTheDay() throws {
    let now = Date()
    let pool = Lexicon.pool(Track(level: .A1, exam: Level.A1.exams[0]), personal: [])
    var book = ProgressBook()
    XCTAssertTrue(book.refresh(pool, now: now, level: .A1))
    let original = book.drop
    XCTAssertEqual(original.count, 5)
    book.tasks = ["reading"]
    for limit in [DailyCardLimit.ten, .fifteen, .five] {
      XCTAssertFalse(book.refresh(pool, now: now, level: .A1, limit: limit))
      XCTAssertEqual(Set(book.drop).count, limit.rawValue)
      XCTAssertEqual(Array(book.drop.prefix(5)), original)
      XCTAssertEqual(book.tasks, ["reading"])
    }
    let next = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: 1, to: now))
    XCTAssertTrue(book.refresh(pool, now: next, level: .A1, limit: .fifteen))
    XCTAssertEqual(book.drop.count, 15)
    var small = ProgressBook()
    XCTAssertTrue(small.refresh(Array(pool.prefix(3)), now: now, level: .A1, limit: .ten))
    XCTAssertEqual(small.drop.count, 3)
  }

  func testCardLimitIsScopedToTheOwner() throws {
    let suite = UUID().uuidString
    let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    DailyCardLimit.ten.save(owner: "guest", defaults: defaults)
    XCTAssertEqual(DailyCardLimit.read(owner: "guest", defaults: defaults), .ten)
    XCTAssertEqual(DailyCardLimit.read(owner: "another", defaults: defaults), .five)
  }

  func testCatalogueContract() {
    var count = 0
    for row in Lexicon.source.split(separator: "\n") {
      let fields = row.components(separatedBy: "|")
      if fields.count == 1 {
        XCTAssertTrue(Level(rawValue: fields[0]) != nil || ["Common", "Job"].contains(fields[0]), fields[0])
        continue
      }
      count += 1
      XCTAssertEqual(fields.count, 14, fields[0])
      XCTAssertTrue(fields.allSatisfy { !$0.trimmingCharacters(in: .whitespaces).isEmpty }, fields[0])
      XCTAssertFalse(row.contains("___") || row.contains(" · S. "), fields[0])
    }
    XCTAssertEqual(count, Lexicon.all.count)
    for fragment in ["2 L1", "abe", "ut", "Absende", "re", "Achtun", "ine"] {
      XCTAssertNil(CardLookup(fragment).ready, fragment)
    }
  }

  func testChaptersCoverEveryLevelRuleOnce() throws {
    let ids = GrammarChapter.all.flatMap(\.ids)
    XCTAssertEqual(ids.count, Set(ids).count)
    XCTAssertEqual(Set(ids), Set(Level.allCases.flatMap { GrammarRule.cards(for: $0).map(\.id) }))
    for level in Level.allCases {
      var seen = Set<String>()
      var previous: String?
      for topic in AcademyTopic.course(level) {
        let chapter = try XCTUnwrap(topic.rule.chapter, topic.id)
        if chapter.id != previous { XCTAssertTrue(seen.insert(chapter.id).inserted) }
        previous = chapter.id
        for language in ["TR", "EN", "DE"] {
          XCTAssertFalse(chapter.title(language).isEmpty)
          XCTAssertFalse(topic.rule.overview(language).contains("___"))
        }
      }
    }
  }

  func testLocalExamplesWithoutPDF() throws {
    for word in ["Unfall", "der Unfall", "Unfälle", "abnehmen"] {
      let card = try XCTUnwrap(CardLookup(word).ready, word)
      XCTAssertEqual(card.usages.count, 2)
      XCTAssertNil(card.context)
      XCTAssertEqual(CardLookup.firstExample(word), card.example)
      XCTAssertFalse(card.example.contains("Verschweigen"))
    }
    let old = Card(word: "der Unfall", tr: "kendi anlamım", sentences: [], context: "Einfach gut! B1.2 · S. 16")
    XCTAssertTrue(WordList.isPageReference(try XCTUnwrap(old.context)))
    XCTAssertFalse(WordList.isPageReference("Einfach gut! Das war ein schöner Tag."))
    let updated = CardLookup.fillingBlanks(old)
    XCTAssertEqual(updated.tr, old.tr)
    XCTAssertTrue(updated.example.contains("Unfall"))
    XCTAssertTrue(old.example.isEmpty)
    var book = ProgressBook()
    book.missed = [old.id: old, "ine": Card(word: "ine", tr: "beklemek", context: old.context)]
    XCTAssertEqual(book.reviewMistakes.map(\.id), [old.id])
    XCTAssertEqual(book.missed.count, 2)
    book.personal = [old]
    XCTAssertEqual(book.reviewMistakes.first?.tr, old.tr)
  }

  func testOnlyKnownCacheFilesAreRetired() throws {
    let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let files = WordListFiles(folder: folder)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) }
    let other = folder.appendingPathComponent("notes.pdf")
    let stale = [files.pdf(.a1), files.records(.b12), files.records(.b12).appendingPathExtension("v3")]
    for url in stale + [other] { try Data([1]).write(to: url) }
    try files.retirePublisherCache()
    try files.retirePublisherCache()
    for url in stale { XCTAssertFalse(FileManager.default.fileExists(atPath: url.path)) }
    XCTAssertEqual(try Data(contentsOf: other), Data([1]))
  }
}

extension ContentContractTests {
  func testStrichAndIdiomHaveSeparateMeanings() throws {
    let source = "Der Sturm hat uns einen Strich durch die Rechnung gemacht."
    let context = try XCTUnwrap(CardLookup.sourceExample(source, word: "Strich"))
    let word = try XCTUnwrap(CardLookup("Strich", sourceExample: context).ready)
    XCTAssertEqual(word.word, "der Strich")
    XCTAssertEqual(CardLookup("Striche").ready?.id, word.id)
    XCTAssertEqual(word.usages.count, 2)
    let idiom = try XCTUnwrap(ExpressionDeck.sourceIdiom(context, for: word))
    XCTAssertTrue(word.tr.contains("çizgi"))
    XCTAssertTrue(idiom.tr.contains("bozmak"))
    for lang in ["TR", "EN", "DE"] {
      XCTAssertNotEqual(word.meaning(lang), idiom.meaning(lang))
    }
    XCTAssertNil(ExpressionDeck.sourceIdiom(context, for: idiom))
  }

  func testPasswordChangeValidation() async {
    XCTAssertThrowsError(try Cloud.validatePasswordChange(current: "", new: "abcdefgh", confirmation: "abcdefgh"))
    XCTAssertThrowsError(try Cloud.validatePasswordChange(current: "old", new: "short", confirmation: "short"))
    XCTAssertThrowsError(try Cloud.validatePasswordChange(current: "old", new: "abcdefgh", confirmation: "abcdefgi"))
    XCTAssertThrowsError(try Cloud.validatePasswordChange(current: "abcdefgh", new: "abcdefgh", confirmation: "abcdefgh"))
    XCTAssertNoThrow(try Cloud.validatePasswordChange(current: "old", new: "abcdefgh", confirmation: "abcdefgh"))
    do {
      try await Cloud().updatePassword(owner: UUID(), current: "old", new: "abcdefgh", confirmation: "abcdefgh")
      XCTFail("Guest must not change a password")
    } catch { XCTAssertTrue(error is Notice) }
  }
}
