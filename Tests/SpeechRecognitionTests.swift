import XCTest

@testable import StudyCore

final class SpeechRecognitionTests: XCTestCase {
  private func water() throws -> SpeakingTopic {
    let topics = SpeakingTopic.list(for: Track(level: .A1, exam: "telc Deutsch"))
    return try XCTUnwrap(topics.first { $0.title == "Ein Glas Wasser" })
  }

  func testHintsStayBoundedAcrossTracksAndReflectFollowUp() throws {
    for level in Level.allCases {
      for exam in level.exams {
        for topic in SpeakingTopic.list(for: Track(level: level, exam: exam)) {
          let words = SpeechHints(topic: topic).words
          XCTAssertFalse(words.isEmpty, topic.title)
          XCTAssertLessThanOrEqual(words.count, 6)
          XCTAssertEqual(Set(words).count, words.count)
          XCTAssertTrue(words.allSatisfy { $0.allSatisfy(\.isLetter) })
        }
      }
    }
    let hints = SpeechHints(topic: try water(), question: "Möchten Sie eine Scheibe Zitrone dazu?")
    XCTAssertTrue(hints.words.contains("Glas"))
    XCTAssertTrue(hints.words.contains("Zitrone"))
    XCTAssertFalse(hints.words.contains("Möchten"))
  }

  func testPossibleGlossMisrecognitionRequiresConfirmationButDoesNotRewriteGrammar() throws {
    let hints = SpeechHints(topic: try water())
    let original = "Ich bin ein grosses Gloss."
    let capture = RecordedTurn(duration: 3, text: original, incomplete: false, hints: hints)
    XCTAssertNil(capture.automaticAnswer)
    XCTAssertEqual(capture.text, original)
    let choice = try XCTUnwrap(hints.suggestion(for: original))
    XCTAssertEqual(choice.heard, "Gloss")
    XCTAssertEqual(choice.alternative, "Glas")
    XCTAssertEqual(choice.revised, "Ich bin ein grosses Glas.")
    XCTAssertNil(hints.suggestion(for: choice.revised))
    XCTAssertEqual(SpokenAnswer(choice.revised, seconds: capture.duration)?.seconds, 3)
    XCTAssertEqual(
      RecordedTurn(duration: 3, text: original, incomplete: false).automaticAnswer?.text, original)
    XCTAssertNil(hints.suggestion(for: "Ich möchte Tee, bitte."))
    let round = SpeakingRound(topic: try water())
    let reply = SpeakingCoach.practiceReply("Ein grosses Glas.", in: round, level: .A1)
    XCTAssertTrue(reply.response.contains("großes Glas"))
  }

  func testPromptEchoDoesNotAdvanceTheRound() throws {
    let hints = SpeechHints(topic: try water())
    let echoed = hints.words.joined(separator: ", ")
    XCTAssertNil(
      RecordedTurn(duration: 3, text: echoed, incomplete: false, hints: hints).automaticAnswer)
    let turn = RecordedTurn(duration: 3, text: "Wasser ohne Eis.", incomplete: false, hints: hints)
    XCTAssertEqual(turn.automaticAnswer?.text, turn.text)
  }

  #if DEBUG
    func testWordErrorRateCountsInsertionsSubstitutionsAndDeletions() {
      func measure(_ text: String) -> SpeechMeasurement {
        SpeechMeasurement(reference: "Ein großes Glas.", text: text, milliseconds: 300)
      }
      XCTAssertEqual(measure("EIN GROSSES GLAS!").errors, 0)
      XCTAssertEqual(measure("Ein großes Gloss").errors, 1)
      XCTAssertEqual(measure("Ein Glas").errors, 1)
      XCTAssertEqual(measure("Ein großes Glas bitte").errors, 1)
      XCTAssertEqual(measure("").errors, 3)
      XCTAssertEqual(measure("Ich bin ein grosses Gloss.").errors, 3)
      let short = SpeechMeasurement(reference: "Ja", text: "Nein", milliseconds: 100)
      XCTAssertEqual(
        SpeechMeasurement.summary([measure("Ein großes Glas."), short]), "WER 25.0% · 200 ms")
      XCTAssertEqual(SpeechMeasurement.summary([]), "—")
    }

    func testEvaluationUsesProductionHintsAndHasNegativeControls() {
      let samples = SpeechSample.samples
      XCTAssertEqual(samples.count, 12)
      XCTAssertEqual(Set(samples.map(\.reference)).count, samples.count)
      XCTAssertTrue(samples.allSatisfy { !$0.hints.words.isEmpty })
      XCTAssertTrue(samples.contains { $0.topic.title == "Arbeitsumfeld" })
      XCTAssertTrue(samples.contains { $0.topic.title == "Eine Reise" })
      XCTAssertTrue(
        samples.contains { $0.reference.contains("Tee") && !$0.hints.words.contains("Tee") })
    }
  #endif
}
