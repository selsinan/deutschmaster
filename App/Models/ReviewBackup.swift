import Foundation

/// Deliberately excludes account credentials, exam media, drafts and chat history.
struct ReviewBackup: Codable {
  let version: Int
  let track: Track
  let rules: [String: RuleReview]
  let missed: [String: Card]
  let reviews: [String: Review]

  init(track: Track, book: ProgressBook) {
    version = 1
    self.track = track
    rules = book.rules ?? [:]
    missed = book.missed
    reviews = book.reviews.filter { book.missed[$0.key] != nil }
  }

  func merged(into current: ProgressBook, for destination: Track) throws -> ProgressBook {
    guard version == 1, track == destination,
      rules.values.allSatisfy({ (0..<4).contains($0.index) && (0...10000).contains($0.variant) }),
      missed.allSatisfy({ $0.key == $0.value.id && !$0.key.isEmpty }),
      reviews.values.allSatisfy({
        (0...5).contains($0.stage) && ($0.stability ?? 1) > 0
          && (1...10).contains($0.difficulty ?? 1)
      })
    else { throw Notice("Yedek geçersiz veya seçilen sınava ait değil.") }
    var book = current
    book.rules = (book.rules ?? [:]).merging(rules) { local, _ in local }
    for (id, card) in missed
    where book.missed[id] == nil && !book.learned.contains(id) && book.reviews[id] == nil {
      book.missed[id] = card
      book.reviews[id] = reviews[id]
      if !Lexicon.all.contains(where: { $0.id == id })
        && !book.personal.contains(where: { $0.id == id })
      {
        book.personal.append(card)
      }
    }
    return book
  }
}
