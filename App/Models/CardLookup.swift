import Foundation

/// A correction can be previewed, but only becomes the saved word after acceptance.
struct CardLookup {
  let input: String
  let ready: Card?
  private let generated: Card?

  init(
    _ word: String, approved: Card? = nil, generated: Card? = nil, vocabulary: WordCollection? = nil
  ) {
    input = Lexicon.clean(word)
    self.generated = generated
    let canonical = Lexicon.canonical(input) ?? vocabulary?.lookup(input)
    if let approved, approved.word == input || approved.id == canonical?.id {
      ready = approved
    } else {
      ready = canonical ?? (generated?.word == input ? generated : nil)
    }
  }

  var suggestion: Card? {
    guard ready == nil else { return nil }
    return generated ?? Lexicon.suggest(input)
  }

  func cardToSave(meaning: String, example: String) -> Card? {
    let card = ready ?? Card.personal(input, meaning: meaning, example: example)
    return card?.canSavePersonal == true ? card : nil
  }
}
