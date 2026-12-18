import Foundation
import XCTest

@testable import StudyCore

final class LearningLibraryTests: XCTestCase {
  private var tracks: [Track] {
    Level.allCases.flatMap { level in level.exams.map { Track(level: level, exam: $0) } }
  }

  func testDailyPublicationAndIndependentArchiveSurviveRestart() throws {
    let now = Date()
    let later = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: 8, to: now))
    var book = ProgressBook()
    book.lastDay = now  // installation already used today before this update
    XCTAssertFalse(book.refresh([], now: now))
    XCTAssertEqual(book.publication, 0)
    book.archive(.reading, "Kurs", learned: true)
    book.practiced(.writing, "Kurs")
    book.drafts["Kurs"] = "Liebe Anna"
    book.archive(.shortAudio, "Kurs", learned: true)
    var copy = try JSONDecoder().decode(ProgressBook.self, from: JSONEncoder().encode(book))
    XCTAssertTrue(copy.refresh([], now: later))
    XCTAssertEqual(copy.publication, 8)
    XCTAssertFalse(copy.refresh([], now: later))
    XCTAssertTrue(copy.archived(.reading, "Kurs"))
    XCTAssertFalse(copy.archived(.writing, "Kurs"))
    XCTAssertFalse(copy.archived(.dialogue, "Kurs"))
    copy.archive(.reading, "Kurs", learned: false)
    XCTAssertFalse(copy.archived(.reading, "Kurs"))
    XCTAssertTrue(copy.archived(.shortAudio, "Kurs"))
    XCTAssertTrue(copy.triedExercises?.contains(ExerciseArea.writing.key("Kurs")) == true)
    XCTAssertEqual(copy.drafts["Kurs"], "Liebe Anna")
  }

  func testNewExercisesHaveScorableEvidenceAndStableContent() throws {
    for track in tracks {
      let expected = try XCTUnwrap(ListeningDialogue.course(track).first).questions.map(\.kind)
      let initial = Lesson.course(track)
      var names = Set(initial.map(\.title))
      var texts = Set(initial.map(\.text))
      var audio = Set(initial.map(\.audio))
      var prompts = Set(initial.map(\.write))
      var calls = Set(ListeningDialogue.course(track).map(\.turns))
      for day in 0..<35 {
        let task = DailyCourse(track: track, number: day)
        let lesson = task.lesson
        XCTAssertTrue(names.insert(lesson.title).inserted)
        XCTAssertTrue(texts.insert(lesson.text).inserted)
        XCTAssertTrue(audio.insert(lesson.audio).inserted)
        XCTAssertTrue(prompts.insert(lesson.write).inserted)
        XCTAssertTrue(lesson.text.contains(lesson.clue))
        XCTAssertNotEqual(lesson.right, lesson.wrong)
        XCTAssertNotEqual(lesson.heard, lesson.distractor)
        let dialogue = task.dialogue
        XCTAssertTrue(calls.insert(dialogue.turns).inserted, track.name + dialogue.title)
        XCTAssertEqual(expected, dialogue.questions.map(\.kind), track.name)
        XCTAssertEqual(dialogue.turns, DailyCourse(track: track, number: day).dialogue.turns)
        var round = ListeningRound(dialogue, format: ListeningFormat(track: track), examPace: true)
        for (i, q) in dialogue.questions.enumerated() {
          XCTAssertFalse(dialogue.evidence(for: q).isEmpty)
          XCTAssertEqual(Set(q.options).count, q.options.count)
          round.choose(q.answer, for: i)
        }
        round.finishedPlayback()
        XCTAssertTrue(round.submit(usingText: false))
        XCTAssertEqual(round.score, dialogue.questions.count)
      }
    }
  }

  func testPhrasesHaveTranslationsAndDifferentDailyPairs() throws {
    for track in tracks {
      let items = try XCTUnwrap(Phrase.starter[track.level])
      XCTAssertEqual(items.count, 15)
      XCTAssertTrue(Phrase.newPair(track, day: 0).isEmpty)
      var seen = Set(items.map(\.german))
      for day in 1...30 {
        let pair = Phrase.newPair(track, day: day)
        XCTAssertEqual(pair.count, 2)
        for item in pair {
          XCTAssertTrue(seen.insert(item.german).inserted, item.german)
          for text in [item.german, item.turkish, item.english] {
            XCTAssertFalse(text.isEmpty)
            XCTAssertFalse(text.contains { "#$%*".contains($0) })
          }
        }
      }
    }
    let examples = Phrase.starter.values.flatMap { $0 }.map(\.german)
    for phrase in [
      "Wie heißt du?", "Es freut mich, Sie kennenzulernen.", "Was denken Sie über Berlin?",
    ] {
      XCTAssertTrue(examples.contains(phrase))
    }
  }

  func testLevelsAndDailyFive() throws {
    for track in tracks {
      let upper = Card(word: "Zusatz", tr: "ek", assignedLevel: .C2)
      let pool = Lexicon.pool(track, personal: [upper])
      XCTAssertTrue(pool.contains(upper))
      XCTAssertTrue(pool.contains(where: { $0.word == "das Wasser" }))
      var book = ProgressBook()
      let now = Date()
      var ids = Set<String>()
      for offset in 0..<4 {
        let day = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: offset, to: now))
        XCTAssertTrue(book.refresh(pool, now: day, level: track.level))
        XCTAssertEqual(book.drop.count, 5)
        for id in book.drop {
          let word = try XCTUnwrap(pool.first(where: { $0.id == id }))
          XCTAssertTrue(track.level.includes(word.level))
          XCTAssertTrue(ids.insert(id).inserted)
        }
      }
      book.answer(upper, correct: false, now: now)
      XCTAssertEqual(book.reviewQueue(pool, now: now.addingTimeInterval(3600)).first, upper)
    }
  }

  func testGameBankSizeAndDayChoice() {
    for (topics, count) in [(Gap.topics, 120), (Gap.letters, 36)] {
      let prompts = topics.flatMap { topic in topic.draw().flatMap { $0.rule.variants } }
      XCTAssertEqual(Set(prompts).count, count)
      XCTAssertTrue(prompts.allSatisfy { $0.components(separatedBy: "___").count == 2 })
    }

    var book = ProgressBook()
    let now = Date()
    _ = book.refresh([], now: now)
    XCTAssertFalse(book.recommendsNewExercise)
    _ = book.refresh([], now: now.addingTimeInterval(90000))
    XCTAssertTrue(book.recommendsNewExercise)
    book.manualScenario = true
    XCTAssertFalse(book.recommendsNewExercise)
    _ = book.refresh([], now: now.addingTimeInterval(180000))
    XCTAssertTrue(book.recommendsNewExercise)
  }

  func testGapSessionsChangeEverySentence() {
    for topic in Gap.topics + Gap.letters {
      var last: [GapExercise] = []
      for _ in 0..<20 {
        let current = topic.draw(avoiding: last)
        XCTAssertEqual(current.count, 4)
        XCTAssertEqual(Set(current.map(\.id)).count, 4)
        XCTAssertTrue(Set(current.map(\.prompt)).isDisjoint(with: last.map(\.prompt)))
        for question in current {
          XCTAssertNotNil(GrammarRule.find(question.id))
          XCTAssertTrue(question.matches(question.answer))
          XCTAssertTrue(question.matches(question.alternative))
          XCTAssertFalse(question.matches(""))
          if Gap.topics.contains(where: { $0.title == topic.title }) {
            XCTAssertTrue(Gap.pills.contains(question.answer))
          }
        }
        last = current
      }
    }
  }

  func testExpressionArtwork() throws {
    let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("App/Assets.xcassets")
    let plain = Set([
      "Kein Problem!", "Das macht nichts.", "Gute Besserung!", "Mach's gut!", "Bis gleich!",
    ])
    let cards = ExpressionDeck.allExpressions
    XCTAssertEqual(Set(cards.filter { IllustratedIdiom.find($0) == nil }.map(\.word)), plain)
    let scenes = cards.compactMap(IllustratedIdiom.find)
    XCTAssertEqual(scenes.count, 121)
    XCTAssertEqual(Set(scenes.map { "\($0.asset):\($0.panel)" }).count, scenes.count)
    let sheets = Dictionary(
      grouping: scenes.filter { $0.asset.hasPrefix("LumiIdioms") }, by: \.asset)
    XCTAssertEqual(sheets.count, 7)
    for (name, items) in sheets {
      XCTAssertEqual(Set(items.map(\.panel)), Set(0..<9))
      let folder = root.appendingPathComponent(name + ".imageset")
      let data = try Data(contentsOf: folder.appendingPathComponent("Contents.json"))
      let catalog = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
      let images = try XCTUnwrap(catalog["images"] as? [[String: String]])
      let file = try XCTUnwrap(images.first?["filename"])
      XCTAssertTrue(
        FileManager.default.fileExists(atPath: folder.appendingPathComponent(file).path))
    }
    let cat = try XCTUnwrap(cards.first { $0.word == "die Katze im Sack kaufen" })
    XCTAssertEqual(IllustratedIdiom.find(cat)?.asset, "LumiIdioms6")
    XCTAssertEqual(IllustratedIdiom.find(cat)?.panel, 3)
  }

  func testWeatherAndIllustrations() throws {
    XCTAssertEqual(LumiOutfit(nil), .sweater)
    XCTAssertEqual(LumiOutfit(WeatherReading(temperature_2m: 1, weather_code: 71)), .scarf)
    XCTAssertEqual(LumiOutfit(WeatherReading(temperature_2m: 25, weather_code: 61)), .umbrella)
    XCTAssertEqual(LumiOutfit(WeatherReading(temperature_2m: 28, weather_code: 0)), .shirt)
    XCTAssertEqual(LumiOutfit(WeatherReading(temperature_2m: 14, weather_code: 3)), .sweater)
    let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent()
      .appendingPathComponent("App/Assets.xcassets")
    let items = IllustratedIdiom.all
    XCTAssertEqual(items.count, 58)
    XCTAssertEqual(Set(items.map(\.card.id)).count, 58)
    XCTAssertEqual(Set(items.map { $0.asset + String($0.panel) }).count, 58)
    for item in items {
      XCTAssertTrue(
        FileManager.default.fileExists(
          atPath: root.appendingPathComponent("\(item.asset).imageset/\(item.asset).png").path))
      XCTAssertTrue((0..<(item.asset == "IdiomScenes" ? 4 : 9)).contains(item.panel))
      XCTAssertFalse(item.card.example.isEmpty)
    }
    for level in Level.allCases {
      let cards = IllustratedIdiom.cards(for: level)
      XCTAssertGreaterThanOrEqual(cards.count, 9)
      XCTAssertEqual(Set(cards.map(\.de)).count, cards.count)
    }
  }

  func testRepeatWritingPreservesPreviousTextAndOtherExercises() {
    var book = ProgressBook()
    book.drafts = [
      "Kurs": "Guten Tag!", "Kurs|Grammatik": "1", "Kurs 2": "Hallo!", "Kurs 2|Form": "1",
    ]
    book.newDraft("Kurs")
    book.newDraft("Kurs")
    XCTAssertEqual(
      book.drafts, ["Kurs|previous": "Guten Tag!", "Kurs 2": "Hallo!", "Kurs 2|Form": "1"])
  }

  func testRestartChangesFirstCard() {
    var round = Round()
    let cards = Array(Lexicon.all.prefix(10))
    for _ in 0..<20 {
      let last = round.queue.first
      round.restart(cards)
      XCTAssertNotEqual(round.queue.first, last)
      XCTAssertEqual(Set(round.queue), Set(cards))
    }
  }

  func testScannerUsesOriginalRangesForPhotoAndList() {
    let line = "„Bäume“,Tisch/Buch\nE-Mail   ‘grüßen’\tHäuser 1234 abc12"
    let expected = ["Bäume", "Tisch", "Buch", "E-Mail", "grüßen", "Häuser"]
    XCTAssertEqual(ScanBatch.tokens(in: line), expected)
    let pieces = ScanBatch.fragments(in: line)
    XCTAssertEqual(pieces.map { String(line[$0.startIndex..<$0.endIndex]) }, expected)
    XCTAssertTrue(ScanReview.acceptsPage(faceCount: 0, personCount: 0, text: "Buch,Tisch"))
  }

  func testScannerRejectsPeopleAndRequiresFinalSpelling() {
    for (f, p, t, allowed) in [
      (0, 0, "Buch", true), (1, 0, "Buch", false), (0, 1, "Buch", false), (0, 0, "0125", false),
    ] {
      XCTAssertEqual(ScanReview.acceptsPage(faceCount: f, personCount: p, text: t), allowed)
    }
    var review = ScanReview(original: "Tish")
    XCTAssertNil(review.confirmed)
    review.confirm("1234")
    XCTAssertNil(review.confirmed)
    review.confirm("der Tisch")
    XCTAssertEqual(review.confirmed, "der Tisch")
    review.reset()
    XCTAssertNil(review.confirmed)
  }

  func testMultiSelectReviewAndCommit() throws {
    let tokens = ScanBatch.tokens(in: "Buch, Tisch   Tisch\nHäuser\ngehen ging\n???? 333")
    XCTAssertEqual(tokens, ["Buch", "Tisch", "Häuser", "gehen", "ging"])
    var batch = ScanBatch()
    batch.select(tokens)
    batch.select(["Häuser"])
    XCTAssertFalse(batch.contains("Häuser"))
    batch.select(["Buch", "Häuser"])
    XCTAssertEqual(batch.entries.count, 5)
    var book = ProgressBook()
    var original = try XCTUnwrap(Lexicon.canonical("Tisch"))
    original.tr = "özel anlam"
    book.personal = [original]
    XCTAssertTrue(batch.ready(excluding: book.personal).isEmpty)
    batch.approve(Card(word: "?", tr: ""), for: "Häuser")
    for term in ["Tisch", "Buch", "ging", "gehen"] {
      batch.approve(try XCTUnwrap(Lexicon.canonical(term)), for: term)
    }
    XCTAssertEqual(batch.ready(excluding: book.personal).count, 2)
    XCTAssertEqual(batch.commit(into: &book, level: .B2), 2)
    XCTAssertEqual(book.personal.count, 3)
    XCTAssertTrue(book.personal.contains(original))
    XCTAssertEqual(batch.entries.map(\.source), ["Häuser"])
    XCTAssertEqual(batch.commit(into: &book, level: .B2), 0)
  }
}
