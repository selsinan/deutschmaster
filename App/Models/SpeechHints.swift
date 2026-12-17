import Foundation

/// A few terms from the exercise, never an expected answer or the learner's transcript.
struct SpeechHints: Equatable {
  let words: [String]
  static let none = SpeechHints(words: [])

  private init(words: [String]) { self.words = words }

  init(topic: SpeakingTopic, question: String? = nil) {
    let extra: [String]
    switch topic.title {
    case "Ein Glas Wasser": extra = ["Glas", "Wasser", "Eis", "Sprudel", "Kohlensäure"]
    case "Eine Reise": extra = ["Reise", "Zug", "Bahn", "Urlaub", "Bahnhof"]
    case "Arbeitsumfeld": extra = ["Arbeitsumfeld", "Homeoffice", "Team", "Kollegen"]
    case "Schichttausch": extra = ["Schichttausch", "Schicht", "Teamleitung"]
    case "Stellensuche": extra = ["Stellensuche", "Bewerbung", "Lebenslauf"]
    case "Beschädigte Ware": extra = ["Ware", "Versand", "Paket", "Ersatz", "Kunden"]
    default: extra = []
    }
    let ignore: Set<String> = [
      "Eine", "Einen", "Mein", "Beim", "Ihre", "Ihnen", "Ihren", "Ihrem", "Was", "Wer", "Wie",
      "Welche", "Wann", "Würden", "Möchten", "Könnten", "Haben", "Warum", "Thema", "Wort",
    ]
    func nouns(_ text: String) -> [String] {
      text.split(whereSeparator: { !$0.isLetter }).map(String.init).filter {
        (4...26).contains($0.count) && $0.first?.isUppercase == true && !ignore.contains($0)
      }
    }
    func content(_ text: String) -> [String] {
      let body = text.components(separatedBy: CharacterSet(charactersIn: ".!?:"))
      return body.flatMap { phrase in
        let words = phrase.split(whereSeparator: { !$0.isLetter })
        return nouns(words.dropFirst().joined(separator: " "))
      }
    }
    var candidates = Array(content(question ?? "").prefix(2))
    candidates.append(contentsOf: extra)
    candidates.append(contentsOf: nouns(topic.title))
    candidates.append(contentsOf: content(topic.prompt))
    var selected: [String] = []
    for word in candidates {
      if !selected.contains(word) { selected.append(word) }
      if selected.count == 6 { break }
    }
    words = selected
  }

  /// A short, close-sounding noun can warrant confirmation. Never rewrite a learner's grammar.
  func suggestion(for text: String) -> SpeechSuggestion? {
    guard !words.isEmpty, text.count <= 160 else { return nil }
    let parts = text.split(whereSeparator: { !$0.isLetter })
    guard parts.count <= 14 else { return nil }
    func key(_ word: String) -> String {
      word.lowercased().replacingOccurrences(of: "ß", with: "ss")
        .replacingOccurrences(of: "ss", with: "s")
    }
    let terms = words.filter { $0.count >= 4 }
    for part in parts where part.count >= 4 && part.first?.isUppercase == true {
      let heard = key(String(part))
      if terms.contains(where: { key($0) == heard }) { continue }
      let candidates = terms.filter { term in
        let expected = key(term)
        guard expected.count == heard.count, expected.prefix(2) == heard.prefix(2) else {
          return false
        }
        let differences = zip(expected, heard).filter { $0 != $1 }
        let vowels = "aeiouäöü"
        return differences.count == 1
          && differences.allSatisfy {
            vowels.contains($0) && vowels.contains($1)
          }
      }
      if let term = candidates.first, candidates.count == 1 {
        return SpeechSuggestion(
          heard: String(part), alternative: term,
          revised: text.replacingCharacters(in: part.startIndex..<part.endIndex, with: term))
      }
    }
    return nil
  }

  func isPromptEcho(_ text: String) -> Bool {
    guard words.count >= 3 else { return false }
    let result = text.lowercased().split(whereSeparator: { !$0.isLetter }).map(String.init)
    return result == words.map { $0.lowercased() }
  }
}

struct SpeechSuggestion: Equatable {
  let heard, alternative, revised: String
}
