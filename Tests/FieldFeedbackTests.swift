import XCTest

@testable import StudyCore

final class FieldFeedbackTests: XCTestCase {
  func testSelectedWords() throws {
    for word in ["Wegen", "Übung", "die Übungen", "wirke"] {
      let card = try XCTUnwrap(CardLookup(word).ready, word)
      XCTAssertEqual(Set([card.tr, card.en, card.de]).count, 3, word)
      XCTAssertFalse([card.tr, card.en, card.de, card.example].contains(""), word)
    }
    let saved = Card(word: "die Übung", tr: "kendi anlamım", example: "Meine Übung.")
    let display = CardLookup.fillingBlanks(saved)
    XCTAssertEqual(display.tr, saved.tr)
    XCTAssertEqual(display.example, saved.example)
    XCTAssertFalse(display.en.isEmpty)
    XCTAssertFalse(display.de.isEmpty)
    XCTAssertEqual(CardLookup("wirke").ready?.word, "wirken")
    XCTAssertEqual(CardLookup("Übung").ready?.word, "die Übung")
    XCTAssertEqual(
      CardLookup.sourceExample("Sie kommt. Ich übe, damit ich sicherer wirke.", word: "wirke"),
      "Ich übe, damit ich sicherer wirke.")
    XCTAssertNil(CardLookup.sourceExample("Ich ___, damit ich sicherer wirke.", word: "wirke"))
  }

  func testBrokenRowsAndOptions() {
    for card in [
      Card(word: "ine", tr: "beklemek"), Card(word: "die Betreuun", tr: "bakım"),
      Card(word: "Test", tr: "sich krankmelden hastalık nedeniyle işe gelmey"),
      Card(word: "Test", tr: "die Hälfte yarısı"), Card(word: "Test", tr: "die Betreuun"),
    ] {
      XCTAssertFalse(card.validForMeaningGame("TR"))
      XCTAssertNil(WordEntry(word: card.word, forms: "", gloss: card.tr, page: 1).card(.b500))
    }
    XCTAssertTrue(Card(word: "warten", tr: "beklemek").validForMeaningGame("TR"))
    XCTAssertFalse(Card(word: "warten", tr: "beklemek").validForMeaningGame("EN"))
  }

  func testLearningPathAndTranslations() {
    for level in Level.allCases {
      let topics = AcademyTopic.course(level)
      XCTAssertEqual(topics.count, [.C1, .C2].contains(level) ? 10 : 15)
      XCTAssertEqual(
        topics.map(\.id),
        AcademyTopic.daily(level, book: ProgressBook()).map(\.topic.id)
          + topics.dropFirst(5).map(\.id))
      for rule in GrammarRule.cards(for: level) {
        XCTAssertTrue(rule.patternExample.contains("→"), rule.id)
        XCTAssertTrue(rule.options.contains(rule.answer), rule.id)
        for lang in ["TR", "DE", "EN"] { XCTAssertFalse(rule.plainExample(lang).isEmpty, rule.id) }
      }
    }
  }

  func testAllExamSets() {
    for level in Level.allCases {
      for exam in level.exams {
        let track = Track(level: level, exam: exam)
        for n in 31...35 {
          let edition = DailyCourse(track: track, number: n)
          XCTAssertTrue(track.modules.contains(.speak))
          XCTAssertTrue(track.modules.contains(.read))
          XCTAssertTrue(track.modules.contains(.listen))
          XCTAssertTrue(track.modules.contains { edition.writing(for: $0) != nil })
          for module in track.modules {
            if let prompt = edition.writing(for: module) {
              XCTAssertFalse(WritingAssessment.points(prompt).isEmpty, prompt)
            }
            let items = edition.questions(for: module, language: "TR")
            if module != .speak && edition.writing(for: module) == nil {
              XCTAssertFalse(items.isEmpty)
            }
            for item in items {
              XCTAssertTrue(item.choices.indices.contains(item.correct), item.text)
              XCTAssertFalse(item.explanation.isEmpty, item.text)
            }
          }
        }
      }
    }
  }

  func testWriting() {
    let prompt = "Ein Kollege hat keine Einladung erhalten."
    let bad = WritingAssessment(prompt: prompt, draft: "Hahah", level: .B2)
    XCTAssertNotNil(bad.issue)
    XCTAssertEqual(bad.missing.count, 3)
    let good = WritingAssessment(
      prompt: prompt,
      draft:
        "Guten Tag, es tut mir leid. Die Adresse war leider falsch. Ich sende Ihnen die Einladung heute noch einmal.",
      level: .B2)
    XCTAssertNil(good.issue)
    XCTAssertTrue(good.missing.isEmpty)
    XCTAssertEqual(
      WritingAssessment(prompt: prompt, draft: "ich hat", level: .B2).signals.first?.correction,
      "ich habe")
  }
}

extension FieldFeedbackTests {
  func testMissionChecks() throws {
    for mission in Mission.all {
      for (turn, model) in mission.models.enumerated() {
        XCTAssertNil(mission.issue(model, turn: turn), model)
        XCTAssertNotNil(mission.issue("Kglglgl", turn: turn))
        XCTAssertNotNil(mission.issue("Ich spiele Fußball.", turn: turn))
      }
    }
    let plan = try XCTUnwrap(Mission.all.first { $0.title == "Gemeinsam etwas planen" })
    for answer in ["Um drei Uhr.", "15:30", "Morgen um 17 Uhr.", "Wie wäre es um halb vier?"] {
      XCTAssertNil(plan.issue(answer, turn: 2), answer)
    }
    for answer in ["Wir trifft uns um drei Uhr", "Um 25:89", "Ein Buch.", "Wann treffen wir uns?"] {
      XCTAssertNotNil(plan.issue(answer, turn: 2), answer)
    }
  }

  func testSummariesAndPluralLookups() throws {
    for topic in AcademyTopic.all {
      for lang in ["TR", "EN", "DE"] {
        let summary = topic.rule.overview(lang)
        XCTAssertFalse(summary.isEmpty)
        XCTAssertNotEqual(summary, topic.rule.explanation(lang), topic.id)
      }
    }
    for term in ["Keks", "Kekse", "die Kekse", "Keksen"] {
      let card = try XCTUnwrap(CardLookup(term).ready)
      XCTAssertEqual(card.word, "der Keks")
      XCTAssertTrue(card.example.contains("Kekse"))
      XCTAssertTrue(card.tr.contains("kurabiye"))
    }
    let entry = WordEntry(word: "die Aubergine", forms: "Auberginen", gloss: "patlıcan", page: 1)
    let collection = WordCollection([.a22: [entry]])
    XCTAssertEqual(collection.lookup("Auberginen")?.word, entry.word)
  }
}
