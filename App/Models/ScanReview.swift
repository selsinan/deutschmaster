import Foundation

/// A scan provides an untrusted suggestion. Only a reviewed word can leave
/// the scanner, and a change of spelling invalidates that review.
struct ScanReview {
  let original: String
  private(set) var confirmed: String?
  mutating func confirm(_ candidate: String) {
    confirmed = Self.valid(candidate) ? candidate : nil
  }
  mutating func reset() { confirmed = nil }
  static func valid(_ candidate: String) -> Bool {
    !candidate.isEmpty && candidate.count <= 70 && candidate.contains(where: \.isLetter)
      && candidate.allSatisfy { $0.isLetter || " -'’".contains($0) }
  }
  static func acceptsPage(faceCount: Int, personCount: Int, text: String) -> Bool {
    faceCount == 0 && personCount == 0 && ScanBatch.fragments(in: text).contains { $0.count > 1 }
  }
}

struct ScanBatch {
  struct Entry: Identifiable {
    let source: String
    var confirmed: Card?
    var id: String { source }
  }
  private(set) var entries: [Entry] = []

  /// Keep the original indices so Vision, the text and the word list use
  /// identical boundaries, including when a comma separates two columns.
  static func fragments(in text: String) -> [Substring] {
    text.split { !$0.isLetter && !$0.isNumber && !"-'’".contains($0) }.compactMap { part in
      guard let first = part.firstIndex(where: \.isLetter),
        let last = part.lastIndex(where: \.isLetter),
        !part.contains(where: \.isNumber)
      else { return nil }
      let word = part[first...last]
      return ScanReview.valid(String(word)) ? word : nil
    }
  }

  static func tokens(in text: String) -> [String] {
    var seen = Set<String>()
    return fragments(in: text).map { String($0) }.filter { seen.insert($0).inserted }
  }

  func contains(_ word: String) -> Bool { entries.contains { $0.id == word } }

  /// A tap toggles one item. Dragging over multiple words always extends the
  /// selection, so overlapping ranges never discard a previously checked word.
  mutating func select(_ words: [String], toggle: Bool = true) {
    var ids = Set(entries.map(\.id))
    for word in words where ScanReview.valid(word) {
      if ids.insert(word).inserted {
        entries.append(Entry(source: word))
      } else if toggle && words.count == 1 {
        entries.removeAll { $0.id == word }
      }
    }
  }

  mutating func approve(_ card: Card, for source: String) {
    guard card.canSavePersonal,
      let i = entries.firstIndex(where: { $0.id == source })
    else { return }
    entries[i].confirmed = card
  }

  func ready(excluding personal: [Card]) -> [Card] {
    var seen = Set(personal.map(\.id))
    return entries.compactMap(\.confirmed).filter { seen.insert($0.id).inserted }
  }

  /// Keep corrections and existing notes on duplicates. Unchecked words stay
  /// selected for the next pass.
  mutating func commit(into book: inout ProgressBook, level: Level) -> Int {
    let additions = ready(excluding: book.personal).map { item in
      var card = item
      card.assignedLevel = Level(rawValue: item.level) ?? level
      return card
    }
    book.personal.insert(contentsOf: additions, at: 0)
    entries.removeAll { $0.confirmed != nil }
    return additions.count
  }
}

extension Card {
  var canSavePersonal: Bool {
    ScanReview.valid(word) && !bare.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
      && !tr.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
  }

  /// The original card schema uses tr as its default gloss in every language.
  static func personal(_ input: String, meaning: String, example: String = "") -> Card? {
    let card = Card(
      word: Lexicon.clean(input),
      tr: meaning.trimmingCharacters(in: .whitespacesAndNewlines),
      example: example.trimmingCharacters(in: .whitespacesAndNewlines))
    return card.canSavePersonal ? card : nil
  }
}
