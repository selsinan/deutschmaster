import Foundation
import XCTest

@testable import StudyCore

final class SpeakingTests: XCTestCase {
  let track = Track(level: .B2, exam: "telc Deutsch")
  let pair = FollowUps(
    first: "Wohin sind Sie gereist?", second: "Was hat Ihnen gefallen?", generated: true)
  func testEveryExamHasDistinctTasksAndTwoBackupQuestions() {
    for level in Level.allCases {
      for exam in level.exams {
        let topics = SpeakingTopic.list(for: Track(level: level, exam: exam))
        XCTAssertGreaterThanOrEqual(Set(topics.map(\.part)).count, 2, exam)
        XCTAssertEqual(Set(topics.map(\.id)).count, topics.count)
        for topic in topics {
          XCTAssertFalse(topic.prompt.isEmpty)
          XCTAssertTrue((15...300).contains(topic.seconds))
          let q = SpeakingCoach.practiceQuestions("Ich bin in Hamburg.", topic: topic, level: level)
          XCTAssertTrue(q.first.contains("Hamburg"))
          XCTAssertTrue(q.first.hasSuffix("?") && q.second.hasSuffix("?"))
          XCTAssertNotEqual(q.first, q.second)
          XCTAssertFalse(q.generated)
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

  func testRoundRequiresTwoAnswersAndOnlyCountsRecordedTime() throws {
    let topic = try XCTUnwrap(SpeakingTopic.list(for: track).first)
    var round = SpeakingRound(topic: topic)
    XCTAssertNil(SpokenAnswer(" … ", seconds: 5))
    let first = try XCTUnwrap(SpokenAnswer(" Ich war in Köln. ", seconds: 83))
    XCTAssertEqual(round.prompt, topic.prompt)
    round.submit(first)
    XCTAssertTrue(round.answers.isEmpty)
    round.submit(first, followUps: pair)
    XCTAssertEqual(round.prompt, pair.first)
    round.submit(try XCTUnwrap(SpokenAnswer("Nach Köln.", seconds: nil)))
    XCTAssertEqual(round.prompt, pair.second)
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
      topic.prompt, pair.first, pair.second, "Ich war in Köln.", "Nach Köln.", "Der Dom.",
      "untimed",
    ] {
      XCTAssertTrue(source.contains(value))
    }
    XCTAssertNotNil(round.undo())
    XCTAssertEqual(round.prompt, pair.second)
    XCTAssertNotNil(round.undo())
    XCTAssertEqual(round.undo(), first)
    XCTAssertNil(round.questions)
    XCTAssertNil(round.total)
  }

  func testTimeAndFeedbackRequireEvidence() async throws {
    var round = SpeakingRound(topic: try XCTUnwrap(SpeakingTopic.list(for: track).first))
    for duration in [Double.nan, -1, 0] {
      XCTAssertNil(SpokenAnswer("Hallo", seconds: duration)?.seconds)
    }
    round.submit(try XCTUnwrap(SpokenAnswer("Ich war in Bremen.", seconds: 100)), followUps: pair)
    XCTAssertTrue(round.timing.contains("aştı"))
    let early = await SpeakingCoach.report(round, track: track, language: "TR")
    XCTAssertNil(early)
    round.submit(try XCTUnwrap(SpokenAnswer("Ich bin mit den Bus gefahren.", seconds: nil)))
    round.submit(try XCTUnwrap(SpokenAnswer("Das Meer.", seconds: 5)))
    let report = SpeakingCoach.localReport(round)
    XCTAssertFalse(report.generated)
    XCTAssertTrue(report.grammar.contains("mit dem Bus"))
    XCTAssertTrue(report.format.contains("war"))
    XCTAssertTrue(report.next.contains("cümle"))
  }

  func testRejectsDuplicateIrrelevantAndMalformedModelOutput() throws {
    let source = "Ich habe in Hamburg ein Konzert besucht."
    let q = try XCTUnwrap(
      SpeakingCoach.parseQuestions(
        "1. Wo in Hamburg waren Sie?\n2. Wie war das Konzert?", source: source))
    XCTAssertEqual(q.first, "Wo in Hamburg waren Sie?")
    XCTAssertEqual(q.second, "Wie war das Konzert?")
    XCTAssertTrue(q.generated)
    for bad in [
      "Wo ist Hamburg?", "Warum Hamburg? Warum Hamburg?", "Warum Hamburg? Was noch? Wo genau?",
      "Wie heißen Sie? Wo wohnen Sie?", "Hamburg? Wieso? Nachtrag",
    ] {
      XCTAssertNil(SpeakingCoach.parseQuestions(bad, source: source), bad)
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
        followUps: pair)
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
      first, followUps: SpeakingCoach.practiceQuestions(first.text, topic: round.topic, level: .A1))
    XCTAssertTrue(round.prompt?.contains("Berlin") == true)
    let response = RecordedTurn(duration: 6.5, text: "B E R L I N", incomplete: false)
    round.submit(try XCTUnwrap(response.automaticAnswer))
    round.submit(try XCTUnwrap(SpokenAnswer("Ich gehe gern spazieren.", seconds: nil)))
    XCTAssertTrue(round.complete)
    XCTAssertEqual(round.total, 32.9)
  }
}
