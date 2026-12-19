import Foundation

enum WordList: String, CaseIterable, Identifiable, Codable {
  case a1 = "A1"
  case a21 = "A2.1"
  case a22 = "A2.2"
  case b11 = "B1.1"
  case b12 = "B1.2"
  case b1 = "B1"
  case vhs = "VHS"
  case dtz = "DTZ"
  case b500 = "500"
  case b400 = "400"

  static func isPageReference(_ text: String) -> Bool {
    allCases.contains { source in
      let prefix = source.title + " · S. "
      return text.hasPrefix(prefix) && Int(text.dropFirst(prefix.count)) != nil
    }
  }

  var id: String { rawValue }
  var level: Level {
    switch self {
    case .a1: return .A1
    case .a21, .a22: return .A2
    case .b11, .b12, .b1, .vhs, .dtz: return .B1
    case .b500, .b400: return .B2
    }
  }
  var language: String {
    switch self {
    case .a1, .b400, .b1, .vhs, .dtz: return "DE"
    case .a21: return "EN"
    default: return "TR"
    }
  }
  var title: String {
    if self == .dtz { return "Goethe · DTZ A2–B1" }
    if self == .vhs { return "VHS-Lernportal B1" }
    return level == .B2 ? "B2 · Einfach besser " + rawValue : "Einfach gut! " + rawValue
  }
  var cacheName: String {
    if self == .dtz { return "dtz_wortliste.pdf" }
    if self == .vhs { return "4007498-4014834-3-dvv_wortschatzlisten_b1.pdf" }
    let series = level == .B2 ? "Einfach_besser" : "Einfach_gut"
    let suffix =
      (self == .a1 || self == .b1)
      ? "alphabetisch" : language == "EN" ? "Englisch" : language == "TR" ? "Tuerkisch" : "Deutsch"
    return series + "_" + rawValue + "_Wortschatzliste_" + suffix + ".pdf"
  }
}

struct WordEntry: Codable, Hashable {
  let word: String
  let forms: String
  let gloss: String
  let page: Int
}

struct WordCollection {
  let rows: [WordList: [WordEntry]]
  private(set) var index: [String: Card] = [:]
  private(set) var cards: [Level: [Card]] = [:]

  init(_ lists: [WordList: [WordEntry]] = [:]) {
    rows = lists
    var order = [String]()
    for source in WordList.allCases where source != .dtz {
      for entry in lists[source] ?? [] {
        guard var card = entry.card(source) else { continue }
        if let prior = index[card.id] {
          // The first level stays eligible. Merge the English fallback with later Turkish glosses.
          if prior.tr == prior.en, source.language == "TR" {
            card.en = prior.en
            if card.forms.isEmpty { card.forms = prior.forms }
            card.assignedLevel = prior.assignedLevel
            index[card.id] = card
          }
          continue
        }
        order.append(card.id)
        index[card.id] = card
      }
    }
    for id in order {
      guard let card = index[id], let level = card.assignedLevel else { continue }
      cards[level, default: []].append(card)
      let bare = card.bare.lowercased()
      if index[bare] == nil { index[bare] = card }
    }
    // Only index full plural forms after exact headwords have been indexed.
    for id in order {
      guard let card = index[id], card.article != nil else { continue }
      let form = card.plural ?? card.forms
      let plural = form.hasPrefix("die ") ? String(form.dropFirst(4)) : form
      guard plural.first?.isUppercase == true, plural.allSatisfy(\.isLetter) else { continue }
      let key = plural.lowercased()
      for alias in [key, "die " + key] where index[alias] == nil { index[alias] = card }
    }
  }

  func lookup(_ input: String) -> Card? { index[Lexicon.clean(input).lowercased()] }

  func pool(for level: Level, excluding existing: [Card]) -> [Card] {
    guard !cards.isEmpty else { return [] }
    let used = Set(existing.map(\.id))
    return Level.allCases.reversed().filter { level.includes($0.rawValue) }
      .flatMap { cards[$0] ?? [] }.filter { !used.contains($0.id) }
  }
}

extension WordEntry {
  private static let local = Dictionary(
    (Lexicon.all + ExpressionDeck.synonyms).map { ($0.id, $0) },
    uniquingKeysWith: { first, _ in first })

  func card(_ source: WordList) -> Card? {
    guard ScanReview.valid(word), WordTable.isHeadword(word) else { return nil }
    if var reading = CardLookup.readingCard(word), reading.id == word.lowercased() || reading.bare.lowercased() == word.lowercased() {
      if source != .dtz { reading.assignedLevel = source.level }
      return reading
    }
    if var full = Self.local[word.lowercased()] {
      if source != .dtz { full.assignedLevel = source.level }
      if full.forms.isEmpty { full.forms = forms }
      return full
    }
    guard WordTable.cleanGloss(gloss, language: source.language), word.caseInsensitiveCompare(gloss) != .orderedSame else { return nil }
    return Card(
      word: word, tr: gloss, en: source.language == "EN" ? gloss : "",
      de: source.language == "DE" ? gloss : "", forms: forms, sentences: [],
      context: source.title + " · S. " + String(page), assignedLevel: source.level)
  }
}

struct WordTable {
  struct Cell {
    let x, y: Double
    let text: String
  }

  static func cleanGloss(_ text: String, language: String) -> Bool {
    let words = text.split(whereSeparator: \.isWhitespace)
    guard let first = words.first, text.contains(where: \.isLetter) else { return false }
    if language == "TR" || language == "EN" {
      if ["der", "die", "das", "sich"].contains(first.lowercased()), words.count > 1 { return false }
      if text.range(of: #"[ßäÄ]"#, options: .regularExpression) != nil { return false }
    }
    return true
  }

  static func isHeadword(_ word: String) -> Bool {
    guard word.count > 1, word.contains(where: \.isLetter),
      word.range(of: #"(?i)^(?:L\s*\.?\s*\d+[a-z]?|PDF|Lektion|Seite)$"#,
        options: .regularExpression) == nil,
      !["ra", "un", "aben", "arbei", "arbeitsta", "besten", "ine", "betreuun", "die betreuun"].contains(word.lowercased()),
      !word.contains("…")
    else { return false }
    var depth = 0
    for character in word {
      if character == "(" { depth += 1 }
      if character == ")" { depth -= 1 }
      if depth < 0 { return false }
    }
    return depth == 0 && !word.hasSuffix("-")
  }

  static func entry(_ raw: String, gloss: String, page: Int) -> WordEntry? {
    let text = raw.replacingOccurrences(of: "\u{00ad}", with: "").split(
      whereSeparator: \.isWhitespace
    ).joined(separator: " ")
    guard text.count > 1, text.count < 150, text.contains(where: \.isLetter),
      !text.hasPrefix("Bsp. -"), !text.contains("©"), !text.contains("www."), !text.contains("Wortschatzliste"),
      !text.contains("Einfach gut"), !text.contains("Einfach besser"),
      ![
        "deutsch", "englisch", "türkisch", "übersetzung", "wortschatz", "wort", "lektion", "seite",
        "beispiel",
      ].contains(text.lowercased()),
      text.range(
        of: #"^(Lektion|Kapitel|Modul|Seite|Teil|Übung)\s+\d"#, options: .regularExpression) == nil
    else { return nil }
    guard
      text.range(
        of:
          #"^(?:[A-C]\d(?:\.\d)?|\d+[a-z]?|[a-z]\)|telc gGmbH.*|Seite \d+.*|.*Lernportal.*|.*Wortliste.*)$"#,
        options: .regularExpression) == nil
    else { return nil }
    let cleaned = text.replacingOccurrences(
      of: #"(?i)(?:^L\s*\.?\s*\d+[a-z]?\s+|\s+L\s*\.?\s*\d+[a-z]?$)"#,
      with: "", options: .regularExpression)
    let parts = cleaned.replacingOccurrences(
      of: #"\s+\d+[a-z]?$"#, with: "", options: .regularExpression
    ).components(separatedBy: ", ")
    var head = parts[0]
    var rest = Array(parts.dropFirst())
    if let second = rest.first,
      ["der", "die", "das"].contains(second)
        || second.range(of: #"^(der|die|das) [-–(]"#, options: .regularExpression) != nil
    {
      head = String(second.prefix(3)) + " " + head
      rest[0] = String(second.dropFirst(3)).trimmingCharacters(in: .whitespaces)
    } else if let last = rest.last, ["der", "die", "das"].contains(last) {
      head = rest.removeLast() + " " + head
    }
    if let suffix = head.range(
      of: #"\s+\((?:Sg\.|Pl\.|Singular|Plural)\)$"#, options: .regularExpression)
    {
      rest.insert(String(head[suffix]).trimmingCharacters(in: .whitespaces), at: 0)
      head.removeSubrange(suffix)
    }
    head = head.replacingOccurrences(of: "|", with: "")
    guard isHeadword(head) else { return nil }
    return WordEntry(
      word: head, forms: rest.filter { !$0.isEmpty }.joined(separator: ", "), gloss: gloss,
      page: page)
  }

  // Positions are relative to the page width and height, with the origin at top left.
  static func parse(_ cells: [Cell], source: WordList, page: Int) -> [WordEntry] {
    var lines = [[Cell]]()
    for cell in cells.sorted(by: { $0.y < $1.y }) where cell.y > 0.045 && cell.y < 0.955 {
      if let y = lines.last?.first?.y, cell.y - y < 0.005 {
        lines[lines.count - 1].append(cell)
      } else {
        lines.append([cell])
      }
    }
    return lines.flatMap { line -> [WordEntry] in
      var columns = line.sorted(by: { $0.x < $1.x }).flatMap { cell in
        cell.text.replacingOccurrences(of: #"\t+| {3,}"#, with: "\t", options: .regularExpression)
          .split(separator: "\t").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
      }.filter {
        !$0.isEmpty
          && $0.range(of: #"^(?:L\s*\d+[a-z]?|\d+[a-z]?|[A-C]\d(?:\.\d)?|[a-z]\))$"#, options: .regularExpression)
            == nil
      }
      guard !columns.isEmpty else { return [] }
      if columns.count > 1, ["der", "die", "das"].contains(columns[0]) {
        let article = columns.removeFirst()
        columns[0] = article + " " + columns[0]
      }
      if source.language == "DE" {
        // Example sentences in the DTZ are not translations.
        if source == .dtz {
          guard let left = line.map(\.x).min(), left < 0.4 else { return [] }
          columns = Array(columns.prefix(1))
        }
        return columns.compactMap { entry($0, gloss: "", page: page) }
      }
      let gloss = columns.count == 2 && columns[1].contains(where: \.isLetter) ? columns[1] : ""
      return [entry(columns[0], gloss: gloss, page: page)].compactMap { $0 }
    }
  }
}

extension Card {
  func validForMeaningGame(_ language: String) -> Bool {
    let value = language == "EN" ? en : language == "DE" ? de : tr
    if language == "TR", tr == en, context?.hasPrefix(WordList.a21.title) == true { return false }
    return WordTable.isHeadword(word) && WordTable.cleanGloss(value, language: language)
      && value.caseInsensitiveCompare(word) != .orderedSame
  }
}

extension ProgressBook {
  // Retain historical results, but never drill a retired PDF row as a standalone card.
  var reviewMistakes: [Card] {
    missed.values.compactMap { card in
      guard let context = card.context, WordList.isPageReference(context) else { return card }
      return personal.first { $0.id == card.id } ?? Lexicon.all.first { $0.id == card.id }
    }
  }
}
