import XCTest

@testable import StudyCore

final class WordListTests: XCTestCase {
  func testCatalogue() {
    XCTAssertEqual(WordList.allCases.count, 10)
    XCTAssertEqual(Set(WordList.allCases.map { $0.url.lastPathComponent }).count, 10)
    XCTAssertEqual(
      WordList.a21.url.lastPathComponent, "Einfach_gut_A2.1_Wortschatzliste_Englisch.pdf")
    XCTAssertEqual(
      WordList.b1.url.lastPathComponent, "Einfach_gut_B1_Wortschatzliste_alphabetisch.pdf")
    XCTAssertEqual(
      WordList.b500.url.lastPathComponent, "Einfach_besser_500_Wortschatzliste_Tuerkisch.pdf")
    XCTAssertEqual(WordList.b400.level, .B2)
    XCTAssertEqual(WordList.dtz.url.host, "www.goethe.de")
    XCTAssertEqual(WordList.vhs.url.host, "www.vhs-lernportal.de")
  }

  func testPositionAndHeaderFiltering() {
    let cells: [WordTable.Cell] = [
      .init(x: 0.1, y: 0.01, text: "Kopf"),
      .init(x: 0.1, y: 0.08, text: "Lektion 3"),
      .init(x: 0.1, y: 0.2, text: "Abend, der, -e"),
      .init(x: 0.6, y: 0.201, text: "ab|holen"),
      .init(x: 0.9, y: 0.2, text: "13"),
      .init(x: 0.2, y: 0.97, text: "Fuß"),
    ]
    for source in [WordList.a1, .b1] {
      let rows = WordTable.parse(cells, source: source, page: 3)
      XCTAssertEqual(rows.map(\.word), ["der Abend", "abholen"])
      XCTAssertEqual(rows.first?.forms, "-e")
      XCTAssertEqual(rows.first?.page, 3)
    }
    XCTAssertEqual(WordTable.parse(cells, source: .dtz, page: 3).count, 1)
  }

  func testTranslationsAndDeck() throws {
    let cells: [WordTable.Cell] = [
      .init(x: 0.6, y: 0.302, text: "gökkuşağı"),
      .init(x: 0.08, y: 0.3, text: "1a"),
      .init(x: 0.2, y: 0.3, text: "der Regenbogen"),
      .init(x: 0.2, y: 0.5, text: "das Pflaumenmus\t erik marmelatı"),
    ]
    let rows = WordTable.parse(cells, source: .a22, page: 4)
    XCTAssertEqual(rows.map(\.gloss), ["gökkuşağı", "erik marmelatı"])
    let pool = WordCollection([.a22: rows, .b11: rows])
    XCTAssertTrue(pool.pool(for: .A1, excluding: []).isEmpty)
    XCTAssertEqual(pool.pool(for: .B2, excluding: []).count, 2)
    let card = try XCTUnwrap(CardLookup("Regenbogen", vocabulary: pool).ready)
    XCTAssertEqual(card.tr, "gökkuşağı")
    XCTAssertEqual(card.word, "der Regenbogen")
    XCTAssertEqual(pool.pool(for: .A2, excluding: [card]).count, 1)
    let en = WordEntry(word: "das Pflaumenmus", forms: "", gloss: "plum jam", page: 1)
    XCTAssertEqual(en.card(.a21)?.meaning("EN"), "plum jam")
    XCTAssertNil(WordEntry(word: "das Pflaumenmus", forms: "", gloss: "", page: 1).card(.b400))
    XCTAssertTrue(WordCollection([.dtz: rows]).pool(for: .B2, excluding: []).isEmpty)
  }

  func testMergeAndForms() throws {
    let a = try XCTUnwrap(WordTable.entry("Regenbogen, -bögen, der 3", gloss: "rainbow", page: 1))
    let b = try XCTUnwrap(WordTable.entry("der Regenbogen", gloss: "gökkuşağı", page: 4))
    XCTAssertEqual(a.word, b.word)
    XCTAssertEqual(a.forms, "-bögen")
    let merged = WordCollection([.a21: [a], .b12: [b]])
    let card = try XCTUnwrap(merged.lookup("Regenbogen"))
    XCTAssertEqual(card.meaning("EN"), "rainbow")
    XCTAssertEqual(card.meaning("TR"), "gökkuşağı")
    XCTAssertEqual(card.assignedLevel, .A2)
    XCTAssertEqual(card.forms, "-bögen")
  }

  func testCacheRefresh() throws {
    let files = WordListFiles(
      folder: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString))
    defer { try? FileManager.default.removeItem(at: files.folder) }
    let existing = try XCTUnwrap(Lexicon.all.first(where: { !$0.usages.isEmpty }))
    let rows = [WordEntry(word: existing.word, forms: "", gloss: "", page: 2)]
    try files.save(rows, source: .b1)
    try files.save(rows, source: .b1)
    XCTAssertThrowsError(try files.save([], source: .b1))
    let stages = (1...(WordList.allCases.count + 1)).map { expectation(description: "Step \($0)") }
    let snapshot = files.read { step in
      guard stages.indices.contains(step - 1) else { return XCTFail("Invalid step") }
      stages[step - 1].fulfill()
    }
    wait(for: stages, timeout: 1, enforceOrder: true)
    XCTAssertEqual(snapshot.rows[.b1], rows)
    XCTAssertEqual(snapshot.lookup(existing.word)?.usages.count, existing.usages.count)
  }
}

final class ExpressionDeckTests: XCTestCase {
  func testDecks() {
    XCTAssertEqual(ExpressionDeck.allExpressions.count, 126)
    XCTAssertEqual(ExpressionDeck.synonyms.count, 250)
    for idioms in [true, false] {
      var ids = Set<String>()
      for level in Level.allCases {
        let cards = ExpressionDeck.cards(for: level, idioms: idioms)
        XCTAssertGreaterThanOrEqual(cards.count, 10)
        XCTAssertEqual(Set(cards.map(\.de)).count, cards.count)
        for card in cards {
          XCTAssertTrue(ids.insert(card.id).inserted, card.word)
          XCTAssertEqual(card.assignedLevel, level)
          XCTAssertFalse([card.word, card.tr, card.en, card.de].contains(""))
          XCTAssertNotEqual(card.word, card.de)
          if idioms { XCTAssertFalse(card.example.isEmpty) }
        }
      }
    }
  }

  func testSelectedExpressions() {
    let prompts: [Level: [String]] = [
      .A2: ["Daumen drücken", "Hals- und Beinbruch", "regnet in Strömen"],
      .B1: [
        "Bahnhof", "mir Wurst", "Katzensprung", "Nase voll", "Schwein haben", "Tomaten", "Schlauch",
      ],
      .B2: [
        "Nagel", "zwei Fliegen", "Katze im Sack", "Bären aufbinden", "Hund begraben", "beim Namen",
        "Gras beißen",
      ],
      .C1: [
        "Tropfen", "lange Bank", "Zahn fühlen", "Tisch ziehen", "Blaue vom Himmel", "Dorn im Auge",
        "Wind aus den Segeln",
      ],
      .C2: [
        "Kuhhaut", "mit dem Bade", "Flinte", "Narren", "Made im Speck", "Zeitliche",
        "Stange halten",
      ],
    ]
    for (level, words) in prompts {
      let cards = ExpressionDeck.cards(for: level, idioms: true)
      for word in words { XCTAssertEqual(cards.filter { $0.word.contains(word) }.count, 1, word) }
    }
  }
}

#if canImport(PDFKit)
  extension WordListTests {
    /// Optional integration run against publisher files without checking their content into Git.
    func testPublisherFiles() throws {
      guard let directory = ProcessInfo.processInfo.environment["MITKARTE_PDFS"] else {
        throw XCTSkip("Set MITKARTE_PDFS to a directory with the ten original PDFs.")
      }
      let files = WordListFiles(
        folder: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString))
      defer { try? FileManager.default.removeItem(at: files.folder) }
      for source in WordList.allCases {
        let file = URL(fileURLWithPath: directory).appendingPathComponent(
          source.url.lastPathComponent)
        try files.ingest(file, source: source)
        let entries = try XCTUnwrap(files.read().rows[source])
        XCTAssertGreaterThan(entries.count, 50, source.title)
        let translated = entries.filter { !$0.gloss.isEmpty }.count
        if source.language != "DE" {
          XCTAssertGreaterThan(translated, entries.count / 2, source.title)
        } else {
          XCTAssertEqual(translated, 0, source.title)
        }
        if source == .b500 {
          XCTAssertTrue(entries.contains { $0.word == "die Betreuung" && $0.gloss == "gözetim" })
          XCTAssertTrue(entries.contains { $0.word == "die Hälfte" && $0.gloss == "yarısı" })
          XCTAssertTrue(entries.contains { $0.word == "sich krankmelden" && $0.gloss.hasSuffix("bildirmek") })
          XCTAssertFalse(entries.contains { $0.word.hasPrefix("Bsp. -") })
          XCTAssertFalse(entries.contains { $0.word == "ine" || $0.gloss == "die Betreuun" })
        }
        print(source.title, entries.count, translated)
      }
    }
  }
#endif

extension WordListTests {
  func testLessonCodesAndBrokenTableRows() {
    for word in ["L1", "L12", "L 4", "ra", "Arbei", "(am best", "n) bestimm", "Arbeitsta"] {
      XCTAssertNil(WordTable.entry(word, gloss: "", page: 1), word)
    }
    for word in ["am besten", "die Arbeit", "der Arbeitstag", "an", "Öl", "zu"] {
      XCTAssertEqual(WordTable.entry(word + " L12", gloss: "", page: 1)?.word, word)
    }
  }

  func testReadingLookup() throws {
    let card = try XCTUnwrap(CardLookup("Wegen").ready)
    XCTAssertEqual(card.word, "wegen")
    XCTAssertTrue(card.tr.contains("nedeniyle"))
    XCTAssertFalse(card.example.isEmpty)
    XCTAssertEqual(CardLookup("wegen").ready?.id, card.id)
  }

  func testCurrentPeriodsAndDistinctCards() throws {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
    calendar.firstWeekday = 2
    func date(_ day: Int) -> Date {
      calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: 12))!
    }
    var book = ProgressBook()
    book.openCard("a", now: date(1))
    book.reviewCard("b", now: date(15))
    book.completeCard("c", now: date(18))
    book.completeCard("c", now: date(18))
    book.queueCard("c")
    let today = book.counts(.day, now: date(18), calendar: calendar)
    XCTAssertEqual(today.opened, 1)
    XCTAssertEqual(today.reviewed, 0)
    XCTAssertEqual(today.completed, 1)
    let week = book.counts(.weekOfYear, now: date(18), calendar: calendar)
    XCTAssertEqual(week.opened, 2)
    XCTAssertEqual(week.reviewed, 1)
    XCTAssertEqual(book.counts(.month, now: date(18), calendar: calendar).opened, 3)
    XCTAssertEqual(try JSONDecoder().decode(ProgressBook.self,
      from: JSONEncoder().encode(book)), book)
  }
}
