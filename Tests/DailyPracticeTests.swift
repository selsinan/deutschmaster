import Foundation
import XCTest

@testable import StudyCore

final class DailyPracticeTests: XCTestCase {
  func testWelcomeNameUsesTheAppLanguage() {
    XCTAssertEqual(welcomeName("burcu", language: "TR"), "Burcu")
    XCTAssertEqual(welcomeName("ipek", language: "TR"), "İpek")
    XCTAssertEqual(welcomeName("ışıl", language: "TR"), "Işıl")
    XCTAssertEqual(welcomeName("iris", language: "DE"), "Iris")
    XCTAssertEqual(welcomeName("burcu_ABC", language: "EN"), "Burcu_ABC")
  }

  func testConversationKeepsContextAndValidGerman() {
    let tired = DailyChat.local("Ich fühle mich müde.")
    XCTAssertEqual(tired.original, tired.correction)
    XCTAssertEqual(tired.pace, .light)
    XCTAssertTrue(tired.reply.contains("geschlafen"))
    let question = DailyChat.local("Hast du einen Plan", previous: tired.pace)
    XCTAssertEqual(question.correction, "Hast du einen Plan?")
    XCTAssertTrue(question.reply.contains("fünf Minuten"))
    XCTAssertTrue(
      DailyChat.local("ich fühle mich müde. Hast du einen Plan?").reply.contains("müde"))
    XCTAssertNotEqual(
      question.reply, DailyChat.local("Hast du einen Plan?", previous: .strong).reply)
    XCTAssertEqual(DailyChat.local("Ich bin nicht müde.").pace, .normal)
    XCTAssertNotEqual(DailyChat.local("Ich bin krank").reply, tired.reply)
  }

  func testGermanSpeechKeepsSpellingOutOfTheSpokenExample() {
    XCTAssertEqual(SpeechText.german("z. B. um 14:30 Uhr bzw. 15:00 Uhr"), "zum Beispiel um 14 Uhr 30 beziehungsweise 15 Uhr")
    XCTAssertEqual(SpeechText.german("Fährt der ICE nach Köln?"), "Fährt der ICE nach Köln?")
    XCTAssertGreaterThan(SpeechText.pause(after: "Wann?"), SpeechText.pause(after: "Jetzt."))
  }

  func testSpeechFlowsAcrossLineBreaks() {
    XCTAssertEqual(
      SpeechText.prose("Mit­arbei-\ntern  helfen. \nDanke!"), "Mitarbeitern helfen. Danke!")
    XCTAssertEqual(SpeechText.prose("E-Mail · B2-Kurs"), "E-Mail, B2-Kurs")
    XCTAssertEqual(SpeechText.prose("Ist das so? Ja!"), "Ist das so? Ja!")
  }

  func testCorrectionAndTokenDiff() {
    let cases = [
      "Ich habe müde Augen.": "Ich habe müde Augen.",
      "Ich fühle mir müde": "Ich fühle mich müde.",
      "ich habe müde": "Ich bin müde.", "Ich fühle müde.": "Ich fühle mich müde.",
      "Hast du ein plan": "Hast du einen Plan?", "Mir geht gut": "Mir geht es gut.",
      "ich fühle mich müde": "Ich fühle mich müde.", "Ich fühle mich gut!": "Ich fühle mich gut!",
    ]
    for (input, expected) in cases {
      let turn = DailyChat.local(input)
      XCTAssertEqual(turn.correction, expected)
      var source = ""
      var target = ""
      for change in turn.edits {
        switch change {
        case .same(let w):
          source += w
          target += w
        case .remove(let w): source += w
        case .insert(let w): target += w
        }
      }
      XCTAssertEqual(source, input)
      XCTAssertEqual(target, expected)
    }
    let edits = DailyChat.local("Ich habe müde.").edits
    XCTAssertTrue(edits.contains(.remove("habe")))
    XCTAssertTrue(edits.contains(.insert("bin")))
  }

  func testEveryCourseHasTenCompleteScenariosAndGrammar() {
    for level in Level.allCases {
      let rules = GrammarRule.cards(for: level)
      XCTAssertGreaterThanOrEqual(rules.count, 10)
      XCTAssertTrue(rules.allSatisfy { $0.id.hasPrefix(level.rawValue + "_") })
      for exam in level.exams {
        let course = Lesson.course(Track(level: level, exam: exam))
        XCTAssertGreaterThanOrEqual(Set(course.map(\.title)).count, 10)
        XCTAssertGreaterThanOrEqual(Set(course.map(\.text)).count, 10)
        XCTAssertGreaterThanOrEqual(Set(course.map(\.audio)).count, 10)
        XCTAssertGreaterThanOrEqual(Set(course.map(\.speak)).count, 10)
        XCTAssertGreaterThanOrEqual(Set(course.map(\.write)).count, 10)
        for lesson in course {
          XCTAssertNotEqual(lesson.right, lesson.wrong)
          XCTAssertNotEqual(lesson.heard, lesson.distractor)
          XCTAssertFalse(lesson.clue.isEmpty)
        }
      }
    }
  }

  func testDailyRotationAndSavedChoice() throws {
    var book = ProgressBook()
    let day = Calendar.current.startOfDay(for: Date())
    let tomorrow = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: 1, to: day))
    XCTAssertTrue(book.refresh([], now: day, lessonCount: 10))
    XCTAssertEqual(book.lessonIndex, 0)
    book.lessonIndex = 9
    XCTAssertFalse(book.refresh([], now: day, lessonCount: 10))
    XCTAssertEqual(book.lessonIndex, 9)
    XCTAssertTrue(book.refresh([], now: tomorrow, lessonCount: 10))
    XCTAssertEqual(book.lessonIndex, 0)
  }

  func testExistingCardAndCEFRPersistence() throws {
    let old = Card(word: "die Testkarte", tr: "deneme")
    var decoded = try JSONDecoder().decode(Card.self, from: JSONEncoder().encode(old))
    XCTAssertNil(decoded.assignedLevel)
    decoded.assignedLevel = .C1
    let restored = try JSONDecoder().decode(Card.self, from: JSONEncoder().encode(decoded))
    XCTAssertEqual(restored.level, "C1")
    XCTAssertEqual(restored.id, old.id)
  }

  func testSubmissionIsNotAnAutomaticPass() {
    for level in Level.allCases {
      for text in [
        "", "bok", "asdf", String(repeating: "hallo du ", count: 30),
        "one two three four five goodbye my good friend please just keep on reading the end and so on",
      ] {
        XCTAssertNotNil(WritingCheck.issue(text, level: level))
      }
    }
    XCTAssertNil(WritingCheck.issue("Hallo Ben, kommst du morgen um acht?", level: .A1))
    XCTAssertNil(
      WritingCheck.issue(
        "Sehr geehrte Frau Berger, ich kann morgen nicht kommen, weil mein Sohn krank ist. Könnten wir den Termin bitte verschieben?",
        level: .B2))
  }

  func testAccountFieldsAndRecoveryGuards() async {
    XCTAssertEqual(Validation.accountField("  Sinan_2 "), "sinan_2")
    XCTAssertEqual(Validation.accountField("Test@Example.Org\n"), "test@example.org")
    do {
      _ = try await Cloud().verifyRecovery("test@example.org", code: "123")
      XCTFail("Accepted invalid code")
    } catch { XCTAssertEqual(error.localizedDescription, L("E-postadaki 6–10 haneli kodu girin.")) }
    do {
      try await Cloud().changePassword("example-long")
      XCTFail("Missing recovery token")
    } catch {
      XCTAssertEqual(error.localizedDescription, L("Oturum geçersiz. Yeniden giriş yapın."))
    }
  }
}

extension DailyPracticeTests {
  func testOfflineLumi() {
    for language in ["TR", "EN", "DE"] {
      XCTAssertEqual(LumiSearch("Unfälle", level: .B2, language: language).card?.word, "der Unfall")
      XCTAssertEqual(LumiSearch("indem", level: .A1, language: language).topics.first?.id, "B2_INDEM")
      XCTAssertTrue(LumiSearch("Dativ", level: .B2, language: language).topics.contains { $0.id == "B2_AB" })
    }
    let unknown = LumiSearch("xyzzzyyy", level: .B2, language: "TR")
    XCTAssertNil(unknown.card)
    XCTAssertTrue(unknown.topics.isEmpty)
  }
}
