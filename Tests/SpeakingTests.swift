import Foundation
import XCTest

@testable import StudyCore

final class SpeakingTests: XCTestCase {
  let track = Track(level: .B2, exam: "telc Deutsch")
  let q1 = SpeakingReply(
    response: "Eine Reise also.", question: "Wohin sind Sie gereist?", generated: true)
  let q2 = SpeakingReply(
    response: "Sie waren in Köln.", question: "Was hat Ihnen gefallen?", generated: true)
  func testEveryExamHasDistinctTasksAndTwoBackupQuestions() {
    for level in Level.allCases {
      for exam in level.exams {
        let topics = SpeakingTopic.list(for: Track(level: level, exam: exam))
        XCTAssertGreaterThanOrEqual(Set(topics.map(\.part)).count, 2, exam)
        XCTAssertEqual(Set(topics.map(\.id)).count, topics.count)
        for topic in topics {
          XCTAssertFalse(topic.prompt.isEmpty)
          XCTAssertTrue((15...300).contains(topic.seconds))
          var round = SpeakingRound(topic: topic)
          for text in ["Ich bin in Hamburg.", "Ich mag die Stadt."] {
            let reply = SpeakingCoach.practiceReply(text, in: round, level: level)
            XCTAssertTrue(reply.question.hasSuffix("?"))
            XCTAssertFalse(reply.response.isEmpty)
            XCTAssertFalse(reply.generated)
            XCTAssertNotEqual(reply.question, round.replies.last?.question)
            if let answer = SpokenAnswer(text, seconds: 5) { round.submit(answer, reply: reply) }
          }
          XCTAssertEqual(round.replies.count, 2)
        }
      }
    }
  }

  func testGeneralAndProfessionalFormatsStaySeparate() throws {
    let a1 = SpeakingTopic.list(for: Track(level: .A1, exam: "telc Deutsch"))
    XCTAssertEqual(a1.map(\.move), [.introduce, .exchange, .request])
    let general = SpeakingTopic.list(for: track)
    let dtb = SpeakingTopic.list(for: Track(level: .B2, exam: Track.beruf))
    let plus = SpeakingTopic.list(for: Track(level: .B2, exam: Track.plus))
    XCTAssertEqual(general.filter { $0.move == .narrate && $0.seconds == 90 }.count, 7)
    XCTAssertEqual(dtb.filter { $0.move == .present && $0.seconds == 120 }.count, 8)
    XCTAssertEqual(dtb.suffix(3).map(\.move), [.clarify, .exchange, .negotiate])
    XCTAssertEqual(plus.map(\.move), [.present, .discuss, .negotiate])
    XCTAssertEqual(plus.first?.seconds, 180)
    XCTAssertTrue(Set(general.map(\.id)).isDisjoint(with: dtb.map(\.id)))
  }

  func testB2RepliesUseDetailsFromTheRightExam() throws {
    let travel = try XCTUnwrap(SpeakingTopic.list(for: track).first { $0.title == "Eine Reise" })
    let trip = SpeakingCoach.practiceReply(
      "Ich bin mit dem Zug nach Köln gefahren.", in: SpeakingRound(topic: travel), level: .B2)
    XCTAssertTrue(trip.question.contains("Zugfahrt"))
    let dtb = Track(level: .B2, exam: Track.beruf)
    let work = try XCTUnwrap(SpeakingTopic.list(for: dtb).first { $0.title == "Arbeitsumfeld" })
    let team = SpeakingCoach.practiceReply(
      "Ich arbeite oft im Homeoffice.", in: SpeakingRound(topic: work), level: .B2)
    XCTAssertTrue(team.question.contains("Homeoffice"))
    XCTAssertTrue(team.question.contains("Team"))
  }

  func testRoundRequiresTwoAnswersAndOnlyCountsRecordedTime() throws {
    let topic = try XCTUnwrap(SpeakingTopic.list(for: track).first)
    var round = SpeakingRound(topic: topic)
    XCTAssertNil(SpokenAnswer(" … ", seconds: 5))
    let first = try XCTUnwrap(SpokenAnswer(" Ich war in Köln. ", seconds: 83))
    XCTAssertEqual(round.prompt, topic.prompt)
    round.submit(first)
    XCTAssertTrue(round.answers.isEmpty)
    round.submit(first, reply: q1)
    XCTAssertEqual(round.prompt, q1.spoken)
    round.submit(try XCTUnwrap(SpokenAnswer("Nach Köln.", seconds: nil)), reply: q2)
    XCTAssertEqual(round.prompt, q2.spoken)
    XCTAssertFalse(round.complete)
    round.submit(try XCTUnwrap(SpokenAnswer("Der Dom.", seconds: 7)))
    round.submit(first)
    XCTAssertTrue(round.complete)
    XCTAssertNil(round.prompt)
    XCTAssertEqual(round.answers.count, 3)
    XCTAssertEqual(round.total, 90)
    XCTAssertEqual(SpeakingRound.clock(90), "01:30")
    XCTAssertEqual(round.timing, L("İlk yanıt hedef süre içinde."))
    let source = SpeakingCoach.transcript(round)
    for value in [
      topic.prompt, q1.spoken, q2.spoken, "Ich war in Köln.", "Nach Köln.", "Der Dom.",
      "untimed",
    ] {
      XCTAssertTrue(source.contains(value))
    }
    XCTAssertNotNil(round.undo())
    XCTAssertEqual(round.prompt, q2.spoken)
    XCTAssertNotNil(round.undo())
    XCTAssertEqual(round.undo(), first)
    XCTAssertTrue(round.replies.isEmpty)
    XCTAssertNil(round.total)
  }

  func testTimeAndFeedbackRequireEvidence() async throws {
    var round = SpeakingRound(topic: try XCTUnwrap(SpeakingTopic.list(for: track).first))
    for duration in [Double.nan, -1, 0] {
      XCTAssertNil(SpokenAnswer("Hallo", seconds: duration)?.seconds)
    }
    round.submit(try XCTUnwrap(SpokenAnswer("Ich war in Bremen.", seconds: 100)), reply: q1)
    XCTAssertTrue(round.timing.contains("aştı"))
    let early = await SpeakingCoach.report(round, track: track, language: "TR")
    XCTAssertNil(early)
    round.submit(
      try XCTUnwrap(SpokenAnswer("Ich bin mit den Bus gefahren.", seconds: nil)), reply: q2)
    round.submit(try XCTUnwrap(SpokenAnswer("Das Meer.", seconds: 5)))
    let report = SpeakingCoach.localReport(round)
    XCTAssertFalse(report.generated)
    XCTAssertTrue(report.grammar.contains("mit dem Bus"))
    XCTAssertTrue(report.format.hasPrefix(topicTitle(round.topic.move.focus) + " · "))
    XCTAssertTrue(report.format.contains("war"))
    XCTAssertTrue(report.next.contains("cümle"))
  }

  func testRejectsDuplicateIrrelevantAndMalformedModelOutput() throws {
    let source = "Ich habe in Hamburg ein Konzert besucht."
    let q = try XCTUnwrap(
      SpeakingCoach.parseReply(
        "Das Konzert klingt spannend. | Wo in Hamburg waren Sie?", source: source, previous: nil))
    XCTAssertEqual(q.response, "Das Konzert klingt spannend.")
    XCTAssertEqual(q.question, "Wo in Hamburg waren Sie?")
    XCTAssertTrue(q.generated)
    for bad in [
      "Wo ist Hamburg?", "Warum Hamburg? | Warum Hamburg?", "Hamburg. | Was noch? Wo genau?",
      "Interessant. | Wo wohnen Sie?", "Hamburg. | Wieso? Nachtrag",
      "Ein Konzert! | Wo in Hamburg waren Sie?", "Hamburg. | Können Sie das buchstabieren?",
    ] {
      XCTAssertNil(SpeakingCoach.parseReply(bad, source: source, previous: q.question), bad)
    }
    XCTAssertNil(SpeakingCoach.parseReport("richtig | | gut"))
    XCTAssertNotNil(SpeakingCoach.parseReport("Grammatik | Aufgabenbezug | Nächster Schritt"))
  }

  func testLongAnswerKeepsTheEndAndBothFollowUps() throws {
    var round = SpeakingRound(topic: try XCTUnwrap(SpeakingTopic.list(for: track).first))
    let answer = String(repeating: "Wort ", count: 1000)
    for i in 1...3 {
      round.submit(
        try XCTUnwrap(SpokenAnswer("Start\(i) " + answer + "Ende\(i)", seconds: 42)),
        reply: i == 1 ? q1 : q2)
    }
    let text = SpeakingCoach.transcript(round)
    XCTAssertLessThanOrEqual(text.count, 4200)
    for i in 1...3 {
      XCTAssertTrue(text.contains("Start\(i)"))
      XCTAssertTrue(text.contains("Ende\(i)"))
    }
  }

  func testSpeechChunksEndDuringQuietWindow() {
    var samples = Array(repeating: Float(0.7), count: 4800)
    for i in 4420..<4430 { samples[i] = 0 }
    XCTAssertEqual(
      samples.withUnsafeBufferPointer { SpeechBoundary.split($0, sampleRate: 100) }, 4425)
    let short = Array(samples.prefix(400))
    XCTAssertEqual(short.withUnsafeBufferPointer { SpeechBoundary.split($0, sampleRate: 100) }, 400)
  }

  func testOfflineSpeechDoesNotUseAppleServiceWithoutPerClipConsent() {
    for authorized in [true, false] {
      for available in [true, false] {
        for supported in [true, false] {
          let normal = SpeechRoute.choose(
            authorized: authorized, available: available, localSupport: supported)
          XCTAssertEqual(normal, authorized && available && supported ? .local : .review)
          let consented = SpeechRoute.choose(
            authorized: authorized, available: available, localSupport: supported,
            approvedForThisClip: true)
          XCTAssertEqual(consented, authorized && available ? .apple : .review)
          XCTAssertNotEqual(
            SpeechRoute.choose(
              authorized: authorized, available: available, localSupport: supported), .apple)
        }
      }
    }
  }

  func testReviewedAudioKeepsTimeAndNeverSubmitsAnEmptyTurn() throws {
    let capture = RecordedTurn(duration: 26.4, text: "", incomplete: true)
    XCTAssertNil(capture.automaticAnswer)
    XCTAssertNil(RecordedTurn(duration: 9, text: "Ich komme […]", incomplete: true).automaticAnswer)
    let first = try XCTUnwrap(SpokenAnswer("Ich lebe in Berlin.", seconds: capture.duration))
    var round = SpeakingRound(
      topic: try XCTUnwrap(SpeakingTopic.list(for: Track(level: .A1, exam: "telc Deutsch")).first))
    round.submit(
      first, reply: SpeakingCoach.practiceReply(first.text, in: round, level: .A1))
    XCTAssertTrue(round.prompt?.contains("Berlin") == true)
    let response = RecordedTurn(duration: 6.5, text: "Ich spiele Fußball.", incomplete: false)
    round.submit(
      try XCTUnwrap(response.automaticAnswer),
      reply: SpeakingCoach.practiceReply(response.text, in: round, level: .A1))
    XCTAssertTrue(round.prompt?.contains("Fußball") == true)
    round.submit(try XCTUnwrap(SpokenAnswer("Ich gehe gern spazieren.", seconds: nil)))
    XCTAssertTrue(round.complete)
    XCTAssertEqual(round.total, 32.9)
  }

  func testWaterOrderReactsToIceAndToTheNextPreference() throws {
    let topics = SpeakingTopic.list(for: Track(level: .A1, exam: "telc Deutsch"))
    var round = SpeakingRound(topic: try XCTUnwrap(topics.first { $0.title == "Ein Glas Wasser" }))
    let first = try XCTUnwrap(SpokenAnswer("Ein Glas Wasser ohne Eis, bitte.", seconds: 7))
    let one = SpeakingCoach.practiceReply(first.text, in: round, level: .A1)
    XCTAssertTrue(one.response.contains("ohne Eis"))
    XCTAssertTrue(one.question.contains("Sprudel"))
    XCTAssertFalse(one.question.contains("Eis"))
    round.submit(first, reply: one)
    let second = try XCTUnwrap(SpokenAnswer("Mit Sprudel, bitte.", seconds: 2))
    let two = SpeakingCoach.practiceReply(second.text, in: round, level: .A1)
    XCTAssertTrue(two.response.contains("mit Sprudel"))
    XCTAssertTrue(two.question.contains("Glas"))
    round.submit(second, reply: two)
    XCTAssertEqual(round.undo(), second)
    XCTAssertEqual(round.replies, [one])
    let revision = SpeakingCoach.practiceReply("Stilles Wasser, bitte.", in: round, level: .A1)
    XCTAssertTrue(revision.response.contains("stilles Wasser"))
    XCTAssertFalse(revision.question.contains("Sprudel"))
  }

  func testWhisperNoiseIsNotSentAsAnAnswer() {
    XCTAssertNil(GermanTranscript.clean("[Musik] (Stille)"))
    XCTAssertNil(GermanTranscript.clean("Untertitel der Amara.org-Community"))
    XCTAssertEqual(
      GermanTranscript.clean("  [Geräusche] Ich möchte\n Wasser. "), "Ich möchte Wasser.")
  }
}
