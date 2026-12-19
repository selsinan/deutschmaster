import Foundation

struct DuelBoard: Decodable {
  let letters: String
  let answers: [String]

  func word(using indices: [Int]) -> String? {
    let rack = Array(letters)
    guard Set(indices).count == indices.count, indices.allSatisfy(rack.indices.contains)
    else { return nil }
    return String(indices.map { rack[$0] })
  }

  var valid: Bool {
    guard letters.count == 10, answers.count >= 4, Set(answers).count == answers.count else {
      return false
    }
    return answers.allSatisfy { word in
      guard WordDuel.card(word) != nil else { return false }
      var remaining = Array(letters)
      for letter in word {
        guard let i = remaining.firstIndex(of: letter) else { return false }
        remaining.remove(at: i)
      }
      return true
    }
  }
}

struct WordDuel: Decodable, Identifiable {
  let id, host, guest: UUID
  let accepted: Bool
  let boards: [DuelBoard]
  let plays: [String]  // One validated word per turn, or an empty string for a pass.

  private static let cards = Dictionary(
    Lexicon.all.map { ($0.bare.lowercased(), $0) }, uniquingKeysWith: { first, _ in first })
  static func card(_ key: String) -> Card? { cards[key] }
  var finished: Bool { plays.count == 6 }
  var turn: UUID { plays.count.isMultiple(of: 2) ? host : guest }
  var round: Int { min(plays.count / 2 + 1, 3) }
  var board: DuelBoard? {
    let index = plays.count / 2
    return boards.indices.contains(index) ? boards[index] : nil
  }
  var choices: [String] {
    guard let board else { return [] }
    return board.answers.filter { plays.count.isMultiple(of: 2) || $0 != plays.last }
  }
  func opponent(of me: UUID) -> UUID { me == host ? guest : host }
  func needsAction(_ me: UUID) -> Bool { !finished && (accepted ? turn == me : guest == me) }
  func score(_ player: UUID) -> Int {
    plays.indices.filter { ($0.isMultiple(of: 2) ? host : guest) == player }
      .reduce(0) { $0 + plays[$1].count }
  }

  func valid(for me: UUID) -> Bool {
    guard host != guest, me == host || me == guest, boards.count == 3, plays.count <= 6,
      accepted || plays.isEmpty, boards.allSatisfy(\.valid) else { return false }
    return plays.indices.allSatisfy { i in
      plays[i].isEmpty || (boards[i / 2].answers.contains(plays[i])
        && (i.isMultiple(of: 2) || plays[i - 1] != plays[i]))
    }
  }
}

enum DuelAction {
  case list, invite(UUID), accept, cancel, resign, pass, play(String)
}
