import XCTest

@testable import StudyCore

final class MitKarteTests: XCTestCase {
  let now = Date(timeIntervalSince1970: 1_741_788_000)
  func testCatalogueAndLessons() throws {
    XCTAssertEqual(Set(Lexicon.all.map(\.id)).count, Lexicon.all.count)
    XCTAssertGreaterThanOrEqual(Lexicon.all.count, 96)
    for card in Lexicon.all {
      XCTAssertFalse(card.level.isEmpty)
      XCTAssertEqual(card.usages.count, 2, card.word)
      XCTAssertEqual(card.usages.first?.de, card.example)
      XCTAssertNotEqual(card.usages.first?.de, card.usages.last?.de)
      for language in ["TR", "EN", "DE"] {
        XCTAssertFalse(card.meaning(language).isEmpty)
        for sample in card.usages {
          XCTAssertFalse(sample.translation(language).isEmpty, card.word)
        }
      }
      if card.article != nil { XCTAssertNotNil(card.pluralLabel) }
      XCTAssertEqual(Lexicon.canonical(card.word)?.word, card.word)
    }
    for level in Level.allCases {
      for exam in level.exams {
        let pool = Lexicon.pool(Track(level: level, exam: exam), personal: [])
        XCTAssertGreaterThanOrEqual(pool.filter(\.isVerb).count, 20)
        XCTAssertGreaterThanOrEqual(Lexicon.poolForSearch(pool).count, 50)
      }
    }
  }

  func testCorrectionAndSuggestionAreDistinct() {
    for (input, expected) in [
      "Mitarbeitern": "der Mitarbeiter", "„ging!“": "gehen", "Häuser": "das Haus",
      "Tisch": "der Tisch", "fährst": "fahren", "abgesagt": "absagen", "hat gelesen": "lesen",
      "die Mitarbeiterinnen": "die Mitarbeiterin",
    ] {
      XCTAssertEqual(Lexicon.canonical(input)?.word, expected, input)
    }
    for input in ["das Tisch", "Tish", "Tischh", "Tishc"] {
      XCTAssertNil(Lexicon.canonical(input))
      XCTAssertEqual(Lexicon.suggest(input)?.word, "der Tisch")
    }
    XCTAssertNil(Lexicon.canonical("etwas gehen"))
    XCTAssertNil(Lexicon.suggest("um"))
    XCTAssertEqual(Lexicon.canonical("Tisch")?.pluralLabel, "die Tische (-e)")
  }
  func testPreMigrationBookPreservesProgressAndAddsExamples() throws {
    let source = """
      {"personal":[{"word":"der Tisch","tr":"masa","en":"table","de":"Möbel","example":"Mein Tisch.","forms":"des Tisches · die Tische","chunks":"Tisch"}],
      "missed":{},"reviews":{"der tisch":{"stage":2,"due":100}},"learned":["lesen"],"drop":["der tisch"],
      "attempts":12,"hits":9,"drafts":{"Text":"Hallo!"},"lessonIndex":1,"tasks":["Lesen"]}
      """
    var book = try JSONDecoder().decode(ProgressBook.self, from: Data(source.utf8))
    XCTAssertEqual(book.personal.first?.usages.count, 2)
    XCTAssertEqual(book.reviews["der tisch"]?.stage, 2)
    XCTAssertEqual(book.drafts["Text"], "Hallo!")
    XCTAssertTrue(book.learned.contains("lesen"))
    XCTAssertEqual(book.hits, 9)
    book.recordRule("A2_DAT", correct: false, variant: 0, now: now)
    book.dialogues = ["Test": "ich war müde"]
    let restored = try JSONDecoder().decode(ProgressBook.self, from: JSONEncoder().encode(book))
    XCTAssertEqual(restored.rules?["A2_DAT"]?.variant, 1)
    XCTAssertEqual(restored.dialogues, book.dialogues)
    XCTAssertEqual(restored.attempts, 12)
  }
  func testRecallAndLapses() throws {
    let dates = Recall.allCases.map { grade -> Date in
      var review = Review()
      review.rate(grade, now: now)
      return review.due
    }
    XCTAssertEqual(dates, dates.sorted())
    XCTAssertEqual(Set(dates).count, 4)
    var review = Review()
    review.rate(.good, now: now)
    let s = try XCTUnwrap(review.stability)
    review.rate(.easy, now: review.due)
    XCTAssertGreaterThan(try XCTUnwrap(review.stability), s)
    let improved = try XCTUnwrap(review.stability)
    let forgotten = review.due
    review.rate(.again, now: forgotten)
    XCTAssertLessThan(try XCTUnwrap(review.stability), improved)
    XCTAssertEqual(review.due, forgotten.addingTimeInterval(600))
  }
  func testDailyRotationWithoutAnswers() {
    var book = ProgressBook()
    XCTAssertTrue(book.refresh(Lexicon.all, now: now))
    let ids = Set(book.drop)
    XCTAssertFalse(book.refresh(Lexicon.all, now: now.addingTimeInterval(1)))
    XCTAssertTrue(book.refresh(Lexicon.all, now: now.addingTimeInterval(86400)))
    XCTAssertTrue(ids.isDisjoint(with: book.drop))
  }
  func testRuleInventory() throws {
    XCTAssertEqual(Set(GrammarRule.rules.map(\.id)).count, GrammarRule.rules.count)
    for rule in GrammarRule.rules {
      XCTAssertEqual(Set(rule.variants).count, 3)
      XCTAssertTrue(rule.options.contains(rule.answer), rule.id)
      for sentence in rule.variants {
        XCTAssertEqual(sentence.components(separatedBy: "___").count, 2)
      }
      for lang in ["TR", "DE", "EN"] { XCTAssertFalse(rule.explanation(lang).isEmpty) }
    }
    for item in ClozeText.texts {
      XCTAssertEqual(item.ids.count + 1, item.lines.count)
      for key in item.ids { XCTAssertNotNil(GrammarRule.find(key)) }
    }
    for gap in Gap.topics + Gap.letters {
      for i in gap.prompts.indices {
        XCTAssertEqual(gap.rule(at: i)?.answer, gap.answers[i])
        XCTAssertTrue(gap.matches(gap.alternatives[i], at: i))
        XCTAssertFalse(gap.matches("", at: i))
      }
    }
  }
  func testRuleSchedule() throws {
    var book = ProgressBook()
    var time = now
    let id = "B1_WEIL"
    book.recordRule(id, correct: false, variant: 0, now: now)
    book.recordRule(id, correct: true, variant: 0, now: now)
    for (i, days) in [1, 3, 7, 14].enumerated() {
      let review = try XCTUnwrap(book.rules?[id])
      XCTAssertEqual(review.variant, i + 1)
      XCTAssertEqual(Calendar.current.dateComponents([.day], from: time, to: review.due).day, days)
      time = review.due
      book.recordRule(id, correct: true, variant: review.variant, now: time)
    }
    XCTAssertNil(book.rules?[id])
  }
  func testRolePlayGuardrails() {
    XCTAssertEqual(Mission.all.count, 13)
    for m in Mission.all {
      XCTAssertEqual(m.phrases.count, 5)
      XCTAssertEqual(m.goals.count, 3)
      for q in m.questions { XCTAssertTrue(Mission.boundedReply(q, permitted: q)) }
    }
    XCTAssertFalse(Mission.boundedReply("Ja. Ja. Ja.", permitted: "ja"))
    XCTAssertFalse(Mission.boundedReply(String(repeating: "Ja ", count: 23), permitted: "ja"))
    XCTAssertFalse(Mission.boundedReply("Fremdwort", permitted: "ja"))
  }
  func testAssistantFallbacks() throws {
    XCTAssertEqual(Energy.suggest("Heute bin ich müde."), .light)
    XCTAssertEqual(Energy.suggest("Mir geht es sehr gut."), .strong)
    XCTAssertTrue(Energy.localCorrection("Ich habe müde.").contains("Ich bin müde."))
    XCTAssertEqual(SkyCondition(code: 0), .sun)
    XCTAssertEqual(SkyCondition(code: 71), .snow)
    XCTAssertEqual(SkyCondition(code: 63), .rain)
    XCTAssertThrowsError(try LumiAssistant.parseCard("INVALID"))
    XCTAssertThrowsError(
      try LumiAssistant.parseCard(
        "Uhr|saat|clock|Zeitmesser|der Uhr · die Uhren|Die Uhr geht.|Saat çalışıyor.|The clock works.|Sie läuft.|Die Uhr ist alt.|Saat eski.|The clock is old.|Sie ist nicht neu."
      ))
    let card = try LumiAssistant.parseCard(
      "die Uhr|saat|clock|Zeitmesser|der Uhr · die Uhren|Die Uhr geht.|Saat çalışıyor.|The clock works.|Sie läuft.|Die Uhr ist alt.|Saat eski.|The clock is old.|Sie ist nicht neu."
    )
    XCTAssertEqual(card.usages.count, 2)
    XCTAssertEqual(card.article, "die")
    let idiom = try LumiAssistant.parseCard(
      "Bescheid sagen|haber vermek|let someone know|jemanden informieren|sagt Bescheid · sagte Bescheid · hat Bescheid gesagt|Sag mir bitte Bescheid.|Bana lütfen haber ver.|Please let me know.|Informiere mich bitte.|Ich sage dir morgen Bescheid.|Sana yarın haber veririm.|I will let you know tomorrow.|Ich melde mich morgen bei dir."
    )
    XCTAssertEqual(idiom.word, "Bescheid sagen")
    XCTAssertNil(idiom.article)
  }

  func testBackupIsScopedAndMergePreservesCurrentProgress() throws {
    let course = Track(level: .B2, exam: Track.beruf)
    let term = try XCTUnwrap(Lexicon.canonical("Löffel"))
    XCTAssertTrue(ArticleLookup.description(term, language: "TR").contains("die Löffel"))
    var book = ProgressBook()
    book.drafts["private"] = "No upload"
    book.answer(term, correct: false, now: now)
    book.recordRule("A2_DAT", correct: false, variant: 0, now: now)
    let data = try JSONEncoder().encode(ReviewBackup(track: course, book: book))
    XCTAssertFalse(String(decoding: data, as: UTF8.self).contains("No upload"))
    let backup = try JSONDecoder().decode(ReviewBackup.self, from: data)
    var current = ProgressBook()
    current.recordRule("A2_DAT", correct: false, variant: 1, now: now)
    let restored = try backup.merged(into: current, for: course)
    XCTAssertEqual(restored.missed[term.id], term)
    XCTAssertEqual(restored.rules?["A2_DAT"]?.variant, 2)
    XCTAssertThrowsError(
      try backup.merged(into: current, for: Track(level: .B2, exam: "telc Deutsch")))
  }
}
