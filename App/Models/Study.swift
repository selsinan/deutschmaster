import Foundation

enum Level: String, CaseIterable, Codable {
  case A1, A2, B1, B2, C1, C2
  var exams: [String] {
    var names = ["Goethe", "ÖSD"]
    if self != .C2 { names.insert("telc Deutsch", at: 0) }
    switch self {
    case .A2, .B1: names.append("DTZ A2–B1")
    case .B2:
      names.insert(Track.beruf, at: 1)
      names.insert(Track.plus, at: 2)
      names += ["TestDaF", "DSH"]
    case .C1: names += ["TestDaF", "DSH"]
    default: break
    }
    return names
  }
}

struct Track: Codable, Hashable {
  static let plus = "telc Deutsch B2+ Beruf"
  static let beruf = "Deutsch-Test für den Beruf B2"
  let level: Level
  let exam: String
  var job: Bool { exam == Self.beruf || exam == Self.plus }
  var name: String {
    exam == Self.plus
      ? Self.plus : exam == Self.beruf ? "DTB B2 · Beruf" : "\(level.rawValue) · \(exam)"
  }
  var key: String { level.rawValue + ":" + exam }
  var topic: String { job ? "Job" : level.rawValue }
}

enum Validation {
  static func email(_ value: String, confirm: String) -> Bool {
    guard value == confirm, value.utf8.count <= 254,
      let local = value.split(separator: "@").first, local.count <= 64,
      !value.contains(".."), !local.hasPrefix("."), !local.hasSuffix(".")
    else { return false }
    return value.range(
      of:
        #"^[a-zA-Z0-9._%+\-]+@(?:[a-zA-Z0-9](?:[a-zA-Z0-9\-]{0,61}[a-zA-Z0-9])?\.)+[a-zA-Z]{2,63}\z"#,
      options: .regularExpression) != nil
  }
  static func code(_ value: String) -> Bool {
    value.utf8.count == 6 && value.utf8.allSatisfy { (48...57).contains($0) }
  }
  static func nickname(_ value: String) -> Bool {
    value.range(of: #"^[a-z0-9_]{3,24}\z"#, options: .regularExpression) != nil
  }
}

struct Card: Codable, Identifiable, Hashable {
  var word: String
  var tr: String
  var en = ""
  var de = ""
  var example = ""
  var forms = ""
  var chunks = ""
  var id: String { word.lowercased() }
  var article: String? {
    let first = word.components(separatedBy: " ").first ?? ""
    return ["der", "die", "das"].contains(first) ? first : nil
  }
  var bare: String { article == nil ? word : String(word.dropFirst(4)) }
  func meaning(_ lang: String) -> String {
    switch lang {
    case "EN" where !en.isEmpty: return en
    case "DE" where !de.isEmpty: return de
    default: return tr
    }
  }
}

enum Lexicon {
  static func clean(_ s: String) -> String {
    s.trimmingCharacters(in: .punctuationCharacters.union(.whitespacesAndNewlines).union(.symbols))
  }
  static func distance(_ a: String, _ b: String) -> Int {
    var row = Array(0...b.count)
    for (i, c) in a.enumerated() {
      var next = [i + 1]
      for (j, d) in b.enumerated() {
        next.append(min(next[j] + 1, row[j + 1] + 1, row[j] + (c == d ? 0 : 1)))
      }
      row = next
    }
    return row[b.count]
  }
  static func suggest(_ input: String) -> Card? {
    let key = clean(input).lowercased()
    guard !key.isEmpty, key.count <= 50 else { return nil }
    let base =
      ["der ", "die ", "das ", "den ", "dem ", "des "].contains(where: key.hasPrefix)
      ? String(key.dropFirst(4)) : key
    let aliases = [
      "gehe": "gehen", "gehst": "gehen", "gingen": "gehen", "schreibe": "schreiben",
      "schreibst": "schreiben", "verschieben": "verschieben", "verschiebe": "verschieben",
      "lese": "lesen", "liest": "lesen", "vertrittst": "vertreten", "sprecht": "sprechen",
      "sprichst": "sprechen", "umgezogen": "umziehen",
    ]
    guard
      ![
        "hat", "ist", "am", "der", "die", "das", "des", "um", "meist", "kein", "plural", "singular",
      ].contains(base)
    else { return nil }
    if let match = all.first(where: { card in
      if card.bare.lowercased() == (aliases[base] ?? base) { return true }
      return card.forms.lowercased().components(separatedBy: " · ").contains { form in
        let tokens = form.split(separator: " ")
        return form == key || (tokens.count == 2 && tokens.last == Substring(base)) || form == base
      }
    }) {
      return match
    }
    guard base.count >= 4 else { return nil }
    return all.first { distance(base, $0.bare.lowercased()) <= 1 }
  }
}

struct Review: Codable {
  var stage = 0
  var due = Date.distantPast
  mutating func mark(_ correct: Bool, now: Date) {
    stage = correct ? min(5, stage + 1) : 0
    let days = [0, 1, 3, 7, 14, 30][stage]
    due =
      correct
      ? Calendar.current.date(
        byAdding: .day, value: days, to: Calendar.current.startOfDay(for: now)) ?? now
      : now.addingTimeInterval(600)
  }
}

struct ProgressBook: Codable {
  var personal: [Card] = []
  var missed: [String: Card] = [:]
  var reviews: [String: Review] = [:]
  var learned: Set<String> = []
  var drop: [String] = []
  var lastDay: Date?
  var attempts = 0
  var hits = 0
  var drafts: [String: String] = [:]
  var lessonIndex = 0
  var tasks: Set<String> = []
  mutating func refresh(_ pool: [Card], now: Date) -> Bool {
    if let lastDay, Calendar.current.isDate(now, inSameDayAs: lastDay) { return false }
    let eligible = pool.filter { !learned.contains($0.id) }
    let due = eligible.filter { (reviews[$0.id]?.due ?? .distantFuture) <= now }
      .sorted { (reviews[$0.id]?.due ?? now) < (reviews[$1.id]?.due ?? now) }
    let fresh = eligible.filter { reviews[$0.id] == nil }
    let later = eligible.filter { (reviews[$0.id]?.due ?? .distantPast) > now }
      .sorted { (reviews[$0.id]?.due ?? now) < (reviews[$1.id]?.due ?? now) }
    drop = (due + fresh + later).prefix(5).map(\.id)
    lastDay = now
    tasks = []
    return true
  }
  mutating func answer(_ card: Card, correct: Bool, now: Date = Date()) {
    reviews[card.id, default: Review()].mark(correct, now: now)
    if !correct {
      learned.remove(card.id)
      missed[card.id] = card
    } else {
      missed.removeValue(forKey: card.id)
    }
    attempts += 1
    if correct { hits += 1 }
  }
}

struct Round {
  var queue: [Card] = []
  mutating func restart(_ cards: [Card]) { queue = Array(cards.shuffled().prefix(20)) }
  mutating func advance(repeatLater: Bool) {
    guard !queue.isEmpty else { return }
    let first = queue.removeFirst()
    if repeatLater { queue.append(first) }
  }
}

enum Wheel {
  // At rest slice zero is centered on twelve o'clock.
  static func selected(_ angle: Double) -> Int {
    let offset = (-angle).truncatingRemainder(dividingBy: 360)
    return Int(floor((offset + 382.5) / 45)) % 8
  }
}
