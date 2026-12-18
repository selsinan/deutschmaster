import XCTest

@testable import StudyCore

final class PersonalCardTests: XCTestCase {
  func testOfflineEntryWithoutDictionaryOrAI() throws {
    for word in ["Wolkenkratzer", "durchatmen", "sich Zeit nehmen", "die Frühschicht", "E-Mail"] {
      let card = try XCTUnwrap(Card.personal(" " + word, meaning: "  my note  "))
      XCTAssertEqual(card.word, word)
      for language in ["TR", "DE", "EN"] { XCTAssertEqual(card.meaning(language), "my note") }
      XCTAssertTrue(card.usages.isEmpty)
    }
    XCTAssertNil(Card.personal("123", meaning: "a"))
    XCTAssertNil(Card.personal("Hallo", meaning: "  "))
    XCTAssertNil(Card.personal(String(repeating: "a", count: 71), meaning: "a"))
  }

  func testSuggestionDoesNotSilentlyChangeWord() throws {
    let hope = try XCTUnwrap(Lexicon.canonical("Hoffnung"))
    XCTAssertEqual(hope.word, "die Hoffnung")
    XCTAssertEqual(hope.tr, "umut")
    XCTAssertEqual(hope.usages.count, 2)
    XCTAssertNil(Lexicon.canonical("Hofnung"))
    XCTAssertEqual(Lexicon.suggest("Hofnung")?.id, hope.id)
    XCTAssertEqual(Card.personal("Hofnung", meaning: "my spelling")?.word, "Hofnung")
  }

  func testQuickCardScanAndCloudRoundTrip() throws {
    var batch = ScanBatch()
    batch.select(["Fahrplan"])
    var book = ProgressBook()
    XCTAssertEqual(batch.commit(into: &book, level: .B1), 0)
    let card = try XCTUnwrap(
      Card.personal("der Fahrplan", meaning: "tarife", example: "Der Fahrplan ist neu."))
    batch.approve(card, for: "Fahrplan")
    XCTAssertEqual(batch.commit(into: &book, level: .B1), 1)
    let key = try XCTUnwrap(StudyArchive.routes.first)
    let data = try JSONEncoder().encode(StudyArchive(books: [key: book]))
    let snapshot = CloudSnapshot(revision: UUID(), payload: data.base64EncodedString())
    let saved = try XCTUnwrap(snapshot.unpack().books[key]?.personal.first)
    XCTAssertEqual(saved.example, card.example)
    XCTAssertEqual(saved.assignedLevel, .B1)
    XCTAssertEqual(saved.tr, "tarife")
  }
}

extension PersonalCardTests {
  func testCorrectionPreviewAndSaveInAllThreeLanguages() throws {
    for input in ["Tish", "das Tisch"] {
      let lookup = CardLookup(input)
      XCTAssertNil(lookup.cardToSave(meaning: "", example: ""))
      let preview = try XCTUnwrap(lookup.suggestion)
      XCTAssertEqual(preview.word, "der Tisch")
      let accepted = CardLookup(preview.word, approved: preview)
      XCTAssertNil(accepted.suggestion)
      let saved = try XCTUnwrap(accepted.cardToSave(meaning: "", example: ""))
      XCTAssertEqual(saved, preview)
      XCTAssertEqual(saved.article, "der")
      XCTAssertEqual(saved.usages.map(\.de), ["Der Tisch ist groß.", "Wir sitzen am Tisch."])
      for (language, meaning, examples) in [
        ("TR", "masa", ["Masa büyük.", "Masada oturuyoruz."]),
        ("EN", "table", ["The table is big.", "We sit at the table."]),
        (
          "DE", "Möbel mit einer Platte",
          ["Am Tisch ist viel Platz.", "Wir haben uns an den Tisch gesetzt."]
        ),
      ] {
        XCTAssertEqual(saved.meaning(language), meaning)
        XCTAssertEqual(saved.usages.map { $0.translation(language) }, examples)
      }
    }
  }

  func testAutomaticArticleWinsOverManualFallback() throws {
    for (input, word) in [
      ("Hoffnung", "die Hoffnung"), ("tisch", "der Tisch"), ("Apfel", "der Apfel"),
      ("Wasser", "das Wasser"),
    ] {
      let lookup = CardLookup(input)
      XCTAssertNil(lookup.suggestion)
      let card = try XCTUnwrap(lookup.cardToSave(meaning: "stale note", example: "old example"))
      XCTAssertEqual(card.word, word)
      XCTAssertNotEqual(card.tr, "stale note")
      XCTAssertEqual(card.usages.count, 2)
    }
    let unknown = CardLookup("Wolkenkratzer", approved: Lexicon.canonical("Tisch"))
    XCTAssertNil(unknown.ready)
    XCTAssertEqual(unknown.cardToSave(meaning: "gökdelen", example: "")?.tr, "gökdelen")
  }
}
