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

  private static let readingWords: [String: Card] = [
    "keks": Card(word: "der Keks", tr: "kurabiye, bisküvi", en: "cookie, biscuit",
      de: "ein kleines süßes Gebäck", example: "Ich bringe ein paar Kekse mit.",
      forms: "des Kekses · die Kekse", assignedLevel: .A1),
    "übung": Card(word: "die Übung", tr: "alıştırma, uygulama", en: "exercise, practice",
      de: "eine Aufgabe zum Üben", example: "Für die praktische Übung müssen Sie aber persönlich da sein.",
      forms: "der Übung · die Übungen", assignedLevel: .A1),
    "wirken": Card(word: "wirken", tr: "bir izlenim bırakmak, görünmek", en: "to seem, to come across",
      de: "einen Eindruck machen", example: "Ich übe, damit ich sicherer wirke.",
      forms: "wirkt · wirkte · hat gewirkt", assignedLevel: .B1),
    "verspätet": Card(word: "verspätet", tr: "gecikmiş", en: "delayed", de: "später als geplant",
      example: "Wegen einer verspäteten Lieferung verschiebt sich die Übergabe."),
    "prüfen": Card(word: "prüfen", tr: "kontrol etmek, incelemek", en: "to check, to examine",
      de: "genau kontrollieren", example: "Die Frühschicht prüft noch den Auftrag.", forms: "prüft · prüfte · hat geprüft"),
    "prüfbericht": Card(word: "der Prüfbericht", tr: "kontrol raporu", en: "inspection report",
      de: "Bericht über eine Prüfung", example: "Den Prüfbericht senden Sie bitte per E-Mail."),
    "teilnehmen": Card(word: "teilnehmen", tr: "katılmak", en: "to participate", de: "bei etwas mitmachen",
      example: "Morgen nehme ich an einem Gespräch teil.", forms: "nimmt teil · nahm teil · hat teilgenommen"),
    "betreuung": Card(word: "die Betreuung", tr: "bakım, ilgilenme", en: "care, supervision",
      de: "Hilfe und Begleitung", example: "Die Betreuung der Kinder beginnt um acht Uhr."),
    "hälfte": Card(word: "die Hälfte", tr: "yarısı", en: "half", de: "einer von zwei gleich großen Teilen",
      example: "Die Hälfte der Plätze ist schon belegt."),
    "sich krankmelden": Card(word: "sich krankmelden", tr: "hasta olduğunu iş yerine bildirmek",
      en: "to call in sick", de: "melden, dass man krank ist", example: "Ich muss mich heute krankmelden."),
    "wegen": Card(word: "wegen", tr: "nedeniyle, yüzünden", en: "because of", de: "aufgrund",
      example: "Der Zug fährt wegen der Baustelle nicht."),
    "trotz": Card(word: "trotz", tr: "rağmen", en: "despite", de: "ungeachtet",
      example: "Trotz des Regens gehen wir spazieren."),
    "während": Card(word: "während", tr: "sırasında, -iken", en: "during, while", de: "in der Zeit",
      example: "Während der Pause essen wir zusammen."),
    "deshalb": Card(word: "deshalb", tr: "bu yüzden", en: "therefore", de: "aus diesem Grund",
      example: "Ich bin krank. Deshalb bleibe ich zu Hause."),
    "obwohl": Card(word: "obwohl", tr: "-mesine rağmen", en: "although", de: "auch wenn",
      example: "Er kommt, obwohl er müde ist."),
    "sobald": Card(word: "sobald", tr: "-ir -mez", en: "as soon as", de: "gleich wenn",
      example: "Ich rufe an, sobald ich da bin."),
    "lieferung": Card(word: "die Lieferung", tr: "teslimat", en: "delivery", de: "die Zustellung",
      example: "Die Lieferung kommt morgen."),
    "übergabe": Card(word: "die Übergabe", tr: "devir, teslim", en: "handover", de: "die Übergabe an die nächste Schicht",
      example: "Die Übergabe beginnt um 14 Uhr."),
    "frühschicht": Card(word: "die Frühschicht", tr: "sabah vardiyası", en: "early shift", de: "die Schicht am Morgen",
      example: "Heute habe ich Frühschicht."),
    "auftrag": Card(word: "der Auftrag", tr: "iş emri, sipariş", en: "assignment, order", de: "die erteilte Aufgabe",
      example: "Wir prüfen den Auftrag."),
  ]

  private static let aliases = [
    "kekse": "keks", "die kekse": "keks", "keksen": "keks", "kekses": "keks",
    "übungen": "übung", "die übungen": "übung", "wirke": "wirken", "wirkst": "wirken",
    "wirkt": "wirken", "wirkte": "wirken", "gewirkt": "wirken", "verspäteten": "verspätet",
    "verspätete": "verspätet", "prüft": "prüfen", "geprüft": "prüfen", "teilgenommen": "teilnehmen"
  ]

  static func readingCard(_ input: String) -> Card? {
    let key = Lexicon.clean(input).lowercased()
    return readingWords[aliases[key] ?? key] ?? readingWords.values.first { $0.id == key }
  }

  private static let localWords = Dictionary(
    Lexicon.all.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })

  // Enrich a display copy only. Never rewrite a personal word, its identity or a user gloss.
  static func fillingBlanks(_ card: Card) -> Card {
    guard card.en.isEmpty || card.de.isEmpty || card.tr.isEmpty || card.example.isEmpty,
      let match = readingCard(card.word) ?? localWords[card.id] else { return card }
    var copy = card
    if copy.tr.isEmpty { copy.tr = match.tr }
    if copy.en.isEmpty { copy.en = match.en }
    if copy.de.isEmpty { copy.de = match.de }
    if copy.example.isEmpty && !match.example.isEmpty && (copy.sentences ?? []).isEmpty { copy.example = match.example }
    return copy
  }

  static func sourceExample(_ text: String?, word: String) -> String? {
    guard let text, !word.isEmpty else { return nil }
    let pattern = #"(?i)(?<!\p{L})"# + NSRegularExpression.escapedPattern(for: word) + #"(?!\p{L})"#
    for line in text.split(whereSeparator: { ".!?\n".contains($0) }) {
      let sentence = line.trimmingCharacters(in: .whitespacesAndNewlines)
      if sentence.count > word.count + 3, sentence.count < 300,
        !sentence.contains("___"), !sentence.contains("["), !sentence.contains("· S."),
        sentence.range(of: pattern, options: .regularExpression) != nil {
        let mark = line.endIndex < text.endIndex ? text[line.endIndex] : "."
        return sentence + (mark == "\n" ? "." : String(mark))
      }
    }
    return nil
  }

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
    let grammar = GrammarRule.rules.flatMap { rule in
      rule.examplePrompts.map { prompt in
        let answer = prompt.hasPrefix("___") ? rule.answer.prefix(1).uppercased() + rule.answer.dropFirst() : rule.answer
        return Usage(de: prompt.replacingOccurrences(of: "___", with: answer), tr: "", en: "", easy: "")
      }
    }
    for usage in Lexicon.all.flatMap({ $0.usages }) + phrases + sentences + grammar {
      for token in Set(ScanBatch.tokens(in: usage.de.lowercased())) {
        if (index[token]?.count ?? 0) < 2, index[token]?.contains(usage) != true {
          index[token, default: []].append(usage)
        }
      }
    }
    return index
  }()

  static func firstExample(_ word: String) -> String? {
    Lexicon.canonical(word)?.example ?? readingCard(word)?.example ?? examples[word.lowercased()]?.first?.de
  }

  private static func supplement(_ card: Card, with generated: Card?) -> Card {
    var result = fillingBlanks(card)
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
    _ word: String, approved: Card? = nil, generated: Card? = nil, vocabulary: WordCollection? = nil,
    sourceExample: String? = nil
  ) {
    input = Lexicon.clean(word)
    self.generated = generated
    let key = input.lowercased()
    let reading = Self.readingCard(input)
    let canonical =
      Lexicon.canonical(input) ?? reading ?? vocabulary?.lookup(input) ?? Self.expressions[key]
    if let approved, approved.word == input || approved.id == canonical?.id {
      ready = Self.supplement(approved, with: generated)
    } else {
      var candidate = canonical ?? (generated?.word == input ? generated : nil)
      if let sourceExample, candidate?.example.isEmpty == true, candidate?.usages.isEmpty == true {
        candidate?.example = sourceExample
      }
      ready = candidate.map { Self.supplement($0, with: generated) }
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
