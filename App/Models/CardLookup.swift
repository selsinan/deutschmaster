import Foundation

/// A correction can be previewed, but only becomes the saved word after acceptance.
struct CardLookup {
  let input: String
  let ready: Card?
  private let generated: Card?

  // The expressions library has its own level and glosses. Index only saveable entries.
  private static let expressions: [String: Card] = {
    var index = [String: Card]()
    for var card in ExpressionDeck.synonyms + ExpressionDeck.allExpressions {
      card.word = Lexicon.clean(card.word)
      guard card.canSavePersonal else { continue }
      index[card.id] = card
      if card.article != nil, index[card.bare.lowercased()] == nil {
        index[card.bare.lowercased()] = card
      }
    }
    return index
  }()

  private static let examples: [String: [Usage]] = {
    var index = [String: [Usage]]()
    let phrases = Level.allCases.flatMap { Phrase.starter[$0] ?? [] }.map {
      Usage(de: $0.german, tr: $0.turkish, en: $0.english, easy: "")
    }
    let tracks =
      Level.allCases.map { Track(level: $0, exam: "Goethe") } + [
        Track(level: .B2, exam: Track.beruf)
      ]
    let passages = tracks.flatMap { track in
      Lesson.course(track).flatMap { [$0.text, $0.audio] }
        + ListeningDialogue.course(track).flatMap(\.turns)
    }
    let sentences = passages.flatMap { passage in
      passage.components(separatedBy: ". ").map { line in
        line.last?.isPunctuation == true ? line : line + "."
      }
    }.filter { (14...160).contains($0.count) }.map { Usage(de: $0, tr: "", en: "", easy: "") }
    for usage in Lexicon.all.flatMap({ $0.usages }) + phrases + sentences {
      for token in Set(ScanBatch.tokens(in: usage.de.lowercased())) {
        if (index[token]?.count ?? 0) < 2, index[token]?.contains(usage) != true {
          index[token, default: []].append(usage)
        }
      }
    }
    return index
  }()

  static func firstExample(_ word: String) -> String? {
    examples[word.lowercased()]?.first?.de
  }

  private static func supplement(_ card: Card, with generated: Card?) -> Card {
    var result = card
    if let generated, generated.id == card.id {
      if result.en.isEmpty { result.en = generated.en }
      if result.de.isEmpty { result.de = generated.de }
      if result.tr == card.en || result.tr == card.de { result.tr = generated.tr }
      if result.forms.isEmpty { result.forms = generated.forms }
      if result.level.isEmpty { result.assignedLevel = generated.assignedLevel }
      if result.usages.isEmpty && result.example.isEmpty {
        result.sentences = generated.sentences
        result.example = generated.example
      }
    }
    if result.usages.isEmpty && result.example.isEmpty,
      let matches = examples[result.bare.lowercased()]
    {
      result.sentences = matches
      result.example = matches[0].de
    }
    return result
  }

  init(
    _ word: String, approved: Card? = nil, generated: Card? = nil, vocabulary: WordCollection? = nil
  ) {
    input = Lexicon.clean(word)
    self.generated = generated
    let canonical =
      Lexicon.canonical(input) ?? vocabulary?.lookup(input) ?? Self.expressions[input.lowercased()]
    if let approved, approved.word == input || approved.id == canonical?.id {
      ready = Self.supplement(approved, with: generated)
    } else {
      ready =
        canonical.map { Self.supplement($0, with: generated) }
        ?? (generated?.word == input ? generated : nil)
    }
  }

  var suggestion: Card? {
    guard ready == nil else { return nil }
    return generated ?? Lexicon.suggest(input)
  }

  func reviewedCard(_ review: ScanReview, meaning: String, example: String) -> Card? {
    guard let card = cardToSave(meaning: meaning, example: example),
      review.confirmed == card.word
    else { return nil }
    return card
  }

  func cardToSave(meaning: String, example: String) -> Card? {
    let card = ready ?? Card.personal(input, meaning: meaning, example: example)
    return card?.canSavePersonal == true ? card : nil
  }
}
