import Foundation
import XCTest

@testable import StudyCore

final class ListeningTests: XCTestCase {
  private let general = Track(level: .B2, exam: "telc Deutsch")
  private let beruf = Track(level: .B2, exam: Track.beruf)
  private let plus = Track(level: .B2, exam: Track.plus)

  private func exercise(_ track: Track, exam: Bool = true) throws -> ListeningRound {
    let dialogue = try XCTUnwrap(ListeningDialogue.course(track).first)
    return ListeningRound(dialogue, format: ListeningFormat(track: track), examPace: exam)
  }

  func testEveryTrackHasCompleteAnswerKeysAndEvidence() {
    var titles = Set<String>()
    for level in Level.allCases {
      for exam in level.exams {
        let track = Track(level: level, exam: exam)
        let sets = ListeningDialogue.course(track)
        XCTAssertEqual(sets.count, Lesson.course(track).count, track.name)
        XCTAssertEqual(Set(sets.map(\.title)).count, 10, track.name)
        for set in sets {
          titles.insert(set.title)
          XCTAssertGreaterThanOrEqual(set.turns.count, 4)
          XCTAssertTrue(set.turns.allSatisfy { !SpeechText.prose($0).isEmpty })
          XCTAssertGreaterThanOrEqual(set.questions.count, 2, set.title)
          XCTAssertEqual(Set(set.questions.map(\.prompt)).count, set.questions.count)
          var round = ListeningRound(set, format: ListeningFormat(track: track), examPace: true)
          for (i, q) in set.questions.enumerated() {
            XCTAssertFalse(q.prompt.isEmpty)
            XCTAssertFalse(set.evidence(for: q).isEmpty, "\(set.title), question \(i+1)")
            XCTAssertEqual(q.options.count, Set(q.options).count)
            XCTAssertTrue(q.options.allSatisfy { !$0.isEmpty })
            XCTAssertTrue(q.options.indices.contains(q.answer))
            XCTAssertEqual(q.options.count, q.kind == .statement ? 2 : q.kind == .match ? 8 : 3)
            XCTAssertFalse(q.optionLabel(q.answer).isEmpty)
            round.choose(q.answer, for: i)
          }
          XCTAssertNil(round.score)
          XCTAssertFalse(round.submit(usingText: true))
          round.finishedPlayback()
          XCTAssertTrue(round.submit(usingText: false), set.title)
          XCTAssertEqual(round.score, set.questions.count)
        }
      }
    }
    XCTAssertEqual(titles.count, 70)
  }

  func testB2RoutesUseDifferentQuestionsAndSharedWorkplaceAudio() {
    let radio = ListeningDialogue.course(general)
    let dtb = ListeningDialogue.course(beruf)
    let business = ListeningDialogue.course(plus)
    for (i, set) in radio.enumerated() {
      XCTAssertEqual(set.questions.count, 10)
      XCTAssertTrue(set.questions.allSatisfy { $0.kind == .statement })
      XCTAssertEqual(Set(set.questions.map(\.answer)), [0, 1])
      XCTAssertNotEqual(set.title, dtb[i].title)
      XCTAssertEqual(dtb[i].questions.map(\.kind), [.statement, .choice])
      XCTAssertEqual(business[i].questions.map(\.kind), [.choice, .choice])
      XCTAssertEqual(dtb[i].turns, business[i].turns)
    }
    XCTAssertEqual(ListeningFormat(track: general).repetitions, 1)
    XCTAssertEqual(ListeningFormat(track: beruf).repetitions, 1)
  }

  func testFirstWorkplaceDialogueCanBeAnsweredFromItsEvidence() throws {
    let round = try exercise(beruf)
    let set = round.dialogue
    let first = try XCTUnwrap(set.questions.first)
    let second = try XCTUnwrap(set.questions.last)
    XCTAssertEqual(first.optionLabel(first.answer), "Falsch")
    XCTAssertTrue(set.evidence(for: first).contains("geht leider nicht"))
    XCTAssertTrue(second.optionLabel(second.answer).contains("außerhalb der Toleranz"))
    XCTAssertTrue(set.evidence(for: second).contains("außerhalb des erlaubten Bereichs"))
  }

  func testExamDoesNotExposeTranscriptOrSpendAttemptsAfterReview() throws {
    var round = try exercise(general)
    XCTAssertTrue(round.canPlay)
    XCTAssertFalse(round.canRead)
    round.finishedPlayback()
    XCTAssertFalse(round.canPlay)
    round.finishedPlayback()
    XCTAssertEqual(round.plays, 1)
    XCTAssertFalse(round.canSubmit(usingText: false))
    for (i, q) in round.dialogue.questions.enumerated() {
      round.choose(i == 0 ? 1 - q.answer : q.answer, for: i)
    }
    XCTAssertTrue(round.submit(usingText: false))
    XCTAssertEqual(round.score, 9)
    XCTAssertTrue(round.canPlay)
    XCTAssertTrue(round.canRead)
    round.finishedPlayback()
    XCTAssertEqual(round.plays, 1)
    round.choose(1, for: 0)
    XCTAssertEqual(round.score, 9)
    XCTAssertFalse(round.submit(usingText: true))
  }

  func testTwoListensAndMatchingBank() throws {
    var round = try exercise(Track(level: .A2, exam: "telc Deutsch"))
    let questions = round.dialogue.questions
    XCTAssertEqual(questions.count, 5)
    XCTAssertEqual(Set(questions.map(\.options)).count, 1)
    XCTAssertEqual(Set(questions.map(\.answer)).count, 5)
    round.finishedPlayback()
    XCTAssertTrue(round.canPlay)
    round.finishedPlayback()
    XCTAssertFalse(round.canPlay)
    round.choose(3, for: 1)
    round.choose(3, for: 2)
    XCTAssertNil(round.answers[1])
    XCTAssertEqual(round.answers[2], 3)
    XCTAssertFalse(round.submit(usingText: true))
  }

  func testPracticeAllowsTextAndDoesNotGradeAnIncompleteSet() throws {
    var round = try exercise(beruf, exam: false)
    XCTAssertTrue(round.canRead)
    round.choose(-1, for: 0)
    round.choose(2, for: 0)
    round.choose(1, for: 300)
    XCTAssertTrue(round.answers.isEmpty)
    round.choose(0, for: 0)
    XCTAssertFalse(round.submit(usingText: true))
    round.choose(0, for: 1)
    XCTAssertFalse(round.canSubmit(usingText: false))
    XCTAssertTrue(round.submit(usingText: true))
    var fresh = try exercise(beruf, exam: false)
    for _ in 0..<4 { fresh.finishedPlayback() }
    XCTAssertTrue(fresh.canPlay)
    XCTAssertTrue(fresh.answers.isEmpty)
    XCTAssertFalse(fresh.submitted)
  }

  func testDTZAndShortConversationFormats() {
    for level in [Level.A2, .B1] {
      let sets = ListeningDialogue.course(Track(level: level, exam: "DTZ A2–B1"))
      XCTAssertTrue(sets.allSatisfy { $0.questions.map(\.kind) == [.statement, .choice] })
    }
    for level in [Level.A1, .A2, .B1] {
      XCTAssertEqual(
        ListeningFormat(track: Track(level: level, exam: "telc Deutsch")).repetitions, 2)
    }
  }
}
