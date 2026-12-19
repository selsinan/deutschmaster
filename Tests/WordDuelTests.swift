import Foundation
import XCTest

@testable import StudyCore

final class WordDuelTests: XCTestCase {
  private let a = UUID(), b = UUID()
  private let rack = DuelBoard(letters: "srkhchctiü", answers: ["strich", "schicht", "tisch", "stück"])
  private func game(_ plays: [String], accepted: Bool = true) -> WordDuel {
    WordDuel(id: UUID(), host: a, guest: b, accepted: accepted,
      boards: Array(repeating: rack, count: 3), plays: plays)
  }

  func testEveryServerPackMatchesTheLocalCards() throws {
    let path = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent().appendingPathComponent("Backend/word_duels.sql")
    let sql = try String(contentsOf: path, encoding: .utf8)
    let rows = try XCTUnwrap(sql.components(separatedBy: "select * from (values").dropFirst().first)
      .components(separatedBy: ") as rack")[0].split(separator: "\n")
      .filter { $0.contains("'") }
    XCTAssertEqual(rows.count, 18)
    var seen = Set<String>()
    for row in rows {
      let fields = row.components(separatedBy: "'")
      guard fields.count == 5 else { return XCTFail("Malformed rack") }
      let board = DuelBoard(letters: fields[1], answers: fields[3].components(separatedBy: " "))
      XCTAssertTrue(board.valid, board.letters)
      XCTAssertTrue(seen.insert(String(board.letters.sorted())).inserted)
      for answer in board.answers {
        let card = try XCTUnwrap(WordDuel.card(answer))
        XCTAssertFalse(card.example.isEmpty)
        for language in ["TR", "EN", "DE"] { XCTAssertFalse(card.meaning(language).isEmpty) }
      }
    }
  }

  func testTileIdentityAndGermanSpelling() {
    XCTAssertEqual(rack.word(using: [0, 7, 9, 4, 2]), "stück")
    XCTAssertEqual(WordDuel.card("stück")?.word, "das Stück")
    XCTAssertNil(rack.word(using: [0, 0]))
    XCTAssertNil(rack.word(using: [-1]))
    XCTAssertNil(rack.word(using: [10]))
    XCTAssertFalse(DuelBoard(letters: "abcdefghij", answers: rack.answers).valid)
  }

  func testTurnOrderRepetitionAndScoring() {
    let invitation = game([], accepted: false)
    XCTAssertTrue(invitation.needsAction(b))
    XCTAssertFalse(invitation.needsAction(a))
    XCTAssertTrue(game([]).needsAction(a))
    XCTAssertTrue(game(["stück"]).needsAction(b))
    XCTAssertFalse(game(["stück"]).choices.contains("stück"))
    XCTAssertTrue(game(["stück", "tisch"]).choices.contains("stück"))
    XCTAssertFalse(game(["stück", "stück"]).valid(for: a))
    XCTAssertFalse(game(["unfall"]).valid(for: a))
    XCTAssertFalse(game(["tisch"], accepted: false).valid(for: a))
    XCTAssertFalse(game([]).valid(for: UUID()))
    let result = game(["stück", "tisch", "", "strich", "schicht", ""])
    XCTAssertTrue(result.valid(for: b))
    XCTAssertEqual(result.round, 3)
    XCTAssertTrue(result.finished)
    XCTAssertNil(result.board)
    XCTAssertFalse(result.needsAction(a))
    XCTAssertFalse(result.needsAction(b))
    XCTAssertEqual(result.score(a), 12)
    XCTAssertEqual(result.score(b), 11)
    XCTAssertFalse(game(result.plays + [""]).valid(for: a))
  }

  func testDecodesRPCEnvelope() throws {
    let board = #"{"letters":"srkhchctiü","answers":["strich","schicht","tisch","stück"]}"#
    let raw = """
      [{"id":"\(UUID())","host":"\(a)","guest":"\(b)","accepted":true,
        "boards":[\(board),\(board),\(board)],"plays":["stück",""]}]
      """
    let match = try XCTUnwrap(JSONDecoder().decode([WordDuel].self, from: Data(raw.utf8)).first)
    XCTAssertTrue(match.valid(for: a))
    XCTAssertEqual(match.turn, a)
    XCTAssertEqual(match.round, 2)
  }
}
