import Foundation

enum Level: String, CaseIterable, Codable {
  case A1, A2, B1, B2, C1, C2
  func includes(_ value: String) -> Bool {
    for level in Self.allCases {
      if level.rawValue == value { return true }
      if level == self { return false }
    }
    return false
  }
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
  static func accountField(_ value: String) -> String {
    value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
  }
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
    (6...10).contains(value.utf8.count) && value.utf8.allSatisfy { (48...57).contains($0) }
  }
  static func nickname(_ value: String) -> Bool {
    value.range(of: #"^[a-z0-9_]{3,24}\z"#, options: .regularExpression) != nil
  }
}

struct Usage: Codable, Hashable {
  let de, tr, en, easy: String
  func translation(_ language: String) -> String {
    language == "EN" ? en : language == "DE" ? easy : tr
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
  var sentences: [Usage]?
  var context: String?
  var assignedLevel: Level?
  var usages: [Usage] { sentences ?? Lexicon.all.first(where: { $0.id == id })?.sentences ?? [] }
  var isVerb: Bool {
    article == nil && (forms.contains(" · hat ") || forms.contains(" · ist "))
  }
  var plural: String? {
    article == nil ? nil : forms.components(separatedBy: " · ").dropFirst().first
  }
  var pluralLabel: String? {
    guard let plural else { return nil }
    guard plural.hasPrefix("die ") else { return plural }
    let stem = String(plural.dropFirst(4))
    if stem == bare { return plural + " (–)" }
    if stem.hasPrefix(bare) { return plural + " (-" + stem.dropFirst(bare.count) + ")" }
    return plural
  }
  var pattern: String? {
    [
      "warten": "auf + Akk.", "helfen": "+ Dat.", "fragen": "nach + Dat.", "sprechen": "mit + Dat.",
      "vertreten": "+ Akk.", "kündigen": "+ Akk.", "schreiben": "an + Akk.",
    ][word]
  }
  var level: String {
    if let assignedLevel { return assignedLevel.rawValue }
    let group = Lexicon.groups.first { $0.value.contains { $0.id == self.id } }?.key
    return group == "Job" ? "B2" : group == "Common" ? "A1" : group ?? ""
  }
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
  // Inflected forms and nouns without an article can be normalized automatically.
  // Never save a fuzzy suggestion or silently replace a wrong article.
  static func canonical(_ input: String) -> Card? {
    let key = clean(input).lowercased()
    guard let card = suggest(key, fuzzy: false) else { return nil }
    if ["der ", "die ", "das "].contains(where: key.hasPrefix),
      card.id != key && !card.forms.lowercased().components(separatedBy: " · ").contains(key)
    {
      return nil
    }
    return card
  }
  static func suggest(_ input: String, fuzzy: Bool = true) -> Card? {
    let key = clean(input).lowercased()
    guard !key.isEmpty, key.count <= 50 else { return nil }
    let base =
      ["der ", "die ", "das ", "den ", "dem ", "des "].contains(where: key.hasPrefix)
      ? String(key.dropFirst(4)) : key
    let aliases = [
      "mitarbeitern": "mitarbeiter", "büchern": "buch", "äpfeln": "apfel", "häusern": "haus",
      "zügen": "zug",
      "abgesagt": "absagen", "komme": "kommen", "kommst": "kommen", "kennst": "kennen",
      "isst": "essen", "essen": "essen",
      "nehme": "nehmen", "nimmst": "nehmen", "fährst": "fahren", "gebe": "geben", "gibst": "geben",
      "siehst": "sehen",
      "lese": "lesen", "kaufe": "kaufen", "kauften": "kaufen", "bezahle": "bezahlen",
      "kündige": "kündigen", "warte": "warten",
      "lerne": "lernen", "arbeite": "arbeiten", "mache": "machen", "wohne": "wohnen",
      "fahre": "fahren",
      "spreche": "sprechen", "helfe": "helfen", "hilfst": "helfen", "aßen": "essen",
      "fuhren": "fahren", "schrieben": "schreiben",
      "gehe": "gehen", "gehst": "gehen", "gingen": "gehen", "schreibe": "schreiben",
      "schreibst": "schreiben", "verschieben": "verschieben", "verschiebe": "verschieben",
      "liest": "lesen", "vertrittst": "vertreten", "sprecht": "sprechen",
      "sprichst": "sprechen", "umgezogen": "umziehen",
    ]
    guard
      ![
        "hat", "ist", "am", "der", "die", "das", "des", "um", "meist", "kein", "plural", "singular",
      ].contains(base)
    else { return nil }
    if let exact = all.first(where: { $0.bare.lowercased() == (aliases[base] ?? base) }) {
      return exact
    }
    if let match = all.first(where: { card in
      return card.forms.lowercased().components(separatedBy: " · ").contains { form in
        let tokens = form.split(separator: " ")
        return form == key
          || (tokens.count == 2
            && ["der", "des", "die", "hat", "ist", "am"].contains(String(tokens[0]))
            && tokens.last == Substring(base))
          || form == base
      }
    }) {
      return match
    }
    guard fuzzy, base.count >= 3 else { return nil }
    return all.first { card in
      let target = card.bare.lowercased()
      if abs(target.count - base.count) > 1 { return false }
      if distance(base, target) <= 1 { return true }
      let diffs = zip(base, target).filter { $0 != $1 }
      return base.count == target.count && diffs.count == 2 && diffs[0].0 == diffs[1].1
        && diffs[0].1 == diffs[1].0
    }
  }
}

/// A local calendar day, independent of DST and the device's time zone.
struct ExamCountdown: Codable, Equatable {
  private let year, month, day: Int
  var visible: Bool

  init(_ date: Date, visible: Bool = true, zone: TimeZone = .current) {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = zone
    year = calendar.component(.year, from: date)
    month = calendar.component(.month, from: date)
    day = calendar.component(.day, from: date)
    self.visible = visible
  }
  func date(in zone: TimeZone = .current) -> Date? {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = zone
    return calendar.date(from: DateComponents(year: year, month: month, day: day))
  }
  func remaining(at now: Date, zone: TimeZone = .current) -> Int? {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = zone
    guard let target = date(in: zone) else { return nil }
    return calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: target).day
  }
}

enum DailyCardLimit: Int, CaseIterable {
  case five = 5, ten = 10, fifteen = 15

  static func read(owner: String, defaults: UserDefaults = .standard) -> Self {
    Self(rawValue: defaults.integer(forKey: owner + "/dailyCardLimit")) ?? .five
  }
  func save(owner: String, defaults: UserDefaults = .standard) {
    defaults.set(rawValue, forKey: owner + "/dailyCardLimit")
  }
}

struct ProgressBook: Codable, Equatable {
  // For current calendar periods only the latest occurrence per card is needed.
  struct Activity: Codable, Equatable {
    var opened: Date?
    var reviewed: Date?
    var completed: Date?

    mutating func merge(_ other: Activity) {
      opened = [opened, other.opened].compactMap { $0 }.max()
      reviewed = [reviewed, other.reviewed].compactMap { $0 }.max()
      completed = [completed, other.completed].compactMap { $0 }.max()
    }
  }
  var activity: [String: Activity]?
  var favorites: Set<String>?
  // Local calendar day -> distinct answered cards. Older books have no daily history.
  var reviewDays: [String: Set<String>]?
  var historyStart: Date?

  static func dayID(_ date: Date, calendar: Calendar = .current) -> String {
    var gregorian = Calendar(identifier: .gregorian)
    gregorian.timeZone = calendar.timeZone
    return String(
      format: "%04d-%02d-%02d", gregorian.component(.year, from: date),
      gregorian.component(.month, from: date), gregorian.component(.day, from: date))
  }

  mutating func beginHistory(at now: Date, calendar: Calendar = .current) {
    if historyStart == nil { historyStart = calendar.startOfDay(for: now) }
    if let cutoff = calendar.date(byAdding: .day, value: -29, to: now) {
      let oldest = Self.dayID(cutoff, calendar: calendar)
      reviewDays = reviewDays?.filter { $0.key >= oldest }
    }
  }

  struct ReviewDay {
    let date: Date
    let count: Int?  // nil before tracking started, zero for a tracked day without reviews
  }

  func reviewWindow(days: Int, now: Date = Date(), calendar: Calendar = .current) -> [ReviewDay] {
    guard let start = historyStart else { return [] }
    let today = calendar.startOfDay(for: now)
    let first = calendar.startOfDay(for: start)
    return (0..<max(0, min(30, days))).reversed().compactMap { offset in
      guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
      let count = reviewDays?[Self.dayID(day, calendar: calendar)]?.count ?? 0
      return ReviewDay(date: day, count: day < first ? nil : count)
    }
  }

  func history(days: Int, now: Date = Date(), calendar: Calendar = .current) -> [(
    date: Date, count: Int
  )] {
    reviewWindow(days: days, now: now, calendar: calendar).compactMap { day in
      day.count.map { (day.date, $0) }
    }
  }

  mutating func openCard(_ id: String, now: Date = Date()) {
    if activity == nil { activity = [:] }
    activity?[id, default: Activity()].opened = now
  }

  mutating func reviewCard(_ id: String, now: Date = Date()) {
    openCard(id, now: now)
    activity?[id]?.reviewed = now
    let day = Self.dayID(now)
    if reviewDays?[day] == nil { beginHistory(at: now) }
    if reviewDays == nil { reviewDays = [:] }
    reviewDays?[day, default: []].insert(id)
  }

  func counts(_ period: Calendar.Component, now: Date = Date(), calendar: Calendar = .current)
    -> (opened: Int, reviewed: Int, completed: Int)
  {
    guard let start = calendar.dateInterval(of: period, for: now)?.start,
      let activity
    else { return (0, 0, 0) }
    func count(_ key: KeyPath<Activity, Date?>) -> Int {
      activity.values.compactMap { $0[keyPath: key] }.filter { start <= $0 && $0 <= now }.count
    }
    return (count(\.opened), count(\.reviewed), count(\.completed))
  }

  var countdown: ExamCountdown?
  var repeatIDs: Set<String>?

  mutating func completeCard(_ id: String, now: Date = Date()) {
    openCard(id, now: now)
    activity?[id]?.completed = now
    learned.insert(id)
    missed[id] = nil
    repeatIDs?.remove(id)
  }

  mutating func queueCard(_ id: String) {
    learned.remove(id)
    repeatIDs = (repeatIDs ?? []).union([id])
  }

  func repeatDeck(_ cards: [Card]) -> [Card] {
    guard let repeatIDs, !repeatIDs.isEmpty else { return [] }
    return cards.filter { repeatIDs.contains($0.id) && !learned.contains($0.id) }
  }

  var personal: [Card] = []
  var missed: [String: Card] = [:]
  var reviews: [String: Review] = [:]
  var learned: Set<String> = []
  var drop: [String] = []
  var lastDay: Date?
  var libraryStart: Date?
  var manualScenario: Bool?
  var masteredExercises: Set<String>?
  var triedExercises: Set<String>?
  var seen: Set<String>?
  var rules: [String: RuleReview]?
  var academy: [String: AcademyRecord]?
  var stamps: [String: Date]?
  var dialogues: [String: String]?
  var checkInDay: Date?
  var energy: String?
  var attempts = 0
  var hits = 0
  var drafts: [String: String] = [:]
  var lessonIndex = 0
  var tasks: Set<String> = []
  mutating func refresh(
    _ pool: [Card], now: Date, lessonCount: Int = 0, level: Level? = nil,
    limit: DailyCardLimit = .five
  )
    -> Bool
  {
    if libraryStart == nil { libraryStart = now }
    let sameDay = lastDay.map { Calendar.current.isDate(now, inSameDayAs: $0) } ?? false
    if !sameDay {
      manualScenario = nil
      if lessonCount > 0 {
        if !(0..<lessonCount).contains(lessonIndex) {
          lessonIndex = 0
        } else if lastDay != nil {
          lessonIndex = (lessonIndex + 1) % lessonCount
        }
      }
    }
    let eligible = pool.filter { !learned.contains($0.id) && (level?.includes($0.level) ?? true) }
    let due = eligible.filter { (reviews[$0.id]?.due ?? .distantFuture) <= now }
      .sorted { (reviews[$0.id]?.due ?? now) < (reviews[$1.id]?.due ?? now) }
    let shown = seen ?? Set(drop)
    let fresh = eligible.filter { reviews[$0.id] == nil }
    let later = eligible.filter { (reviews[$0.id]?.due ?? .distantPast) > now }
      .sorted { (reviews[$0.id]?.due ?? now) < (reviews[$1.id]?.due ?? now) }
    // Give unseen cards priority in the daily deck. The full review session
    // remains available for due material, including manually added cards.
    let unseen = fresh.filter { !shown.contains($0.id) }
    let old = fresh.filter { shown.contains($0.id) }
    let candidates = level == nil ? due + unseen + old + later : unseen + due + old + later
    if sameDay {
      // Preserve the order and completed slots. Fill retired PDF slots before extending the deck.
      let available = Set(pool.map(\.id))
      let reserved = Set(drop).union(learned)
      var additions = candidates.map(\.id).filter { !reserved.contains($0) }.makeIterator()
      var resized = drop.prefix(limit.rawValue).compactMap { id in
        available.contains(id) || learned.contains(id) ? id : additions.next()
      }
      while resized.count < limit.rawValue, let id = additions.next() { resized.append(id) }
      if resized != drop {
        drop = resized
        seen = shown.union(drop)
      }
      return false
    }
    drop = candidates.prefix(limit.rawValue).map(\.id)
    seen = shown.union(drop)
    if eligible.allSatisfy({ seen?.contains($0.id) == true }) { seen = Set(drop) }
    lastDay = now
    tasks = []
    return true
  }
  mutating func answer(_ card: Card, correct: Bool, now: Date = Date()) {
    reviewCard(card.id, now: now)
    reviews[card.id, default: Review()].mark(correct, now: now)
    if !correct {
      learned.remove(card.id)
      missed[card.id] = card
    } else {
      repeatIDs?.remove(card.id)
      missed.removeValue(forKey: card.id)
    }
    attempts += 1
    if correct { hits += 1 }
  }
}

struct Round {
  var queue: [Card] = []
  private var previousStart: String?
  mutating func restart(_ cards: [Card]) {
    let current = queue.first?.id
    queue = Array(cards.shuffled().prefix(20))
    if let different = queue.firstIndex(where: { $0.id != previousStart && $0.id != current }) {
      queue.swapAt(0, different)
    } else if queue.count > 1 && queue.first?.id == current {
      queue.swapAt(0, 1)
    }
    previousStart = queue.first?.id
  }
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

extension ProgressBook {
  func reviewQueue(_ cards: [Card], now: Date = Date()) -> [Card] {
    let priority = repeatDeck(cards)
    let active = cards.filter { !learned.contains($0.id) && repeatIDs?.contains($0.id) != true }
    let due = active.filter { (reviews[$0.id]?.due ?? .distantFuture) <= now }
      .sorted { (reviews[$0.id]?.due ?? now) < (reviews[$1.id]?.due ?? now) }
    let ids = Set(due.map(\.id))
    return Array((priority + due + active.filter { !ids.contains($0.id) }.shuffled()).prefix(50))
  }
}

extension Card {
  private static let knownVerbs = Set(Lexicon.all.filter(\.isVerb).map(\.id))
  var libraryKind: String {
    if article != nil { return "İsim" }
    if isVerb || Self.knownVerbs.contains(id) { return "Fiil" }
    return "Diğer"
  }
}

#if os(iOS)
  import Security

  // Share only a built-in noun ID and language. Never expose notes, credentials or custom cards.
  struct DailySnapshot: Codable, Equatable {
    let day: Int
    let wordID: String?
    let language: String

    private static var query: [String: Any]? {
      guard let group = Bundle.main.object(forInfoDictionaryKey: "DailyAccessGroup") as? String,
        !group.isEmpty, !group.contains("$(")
      else { return nil }
      return [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrAccessGroup as String: group, kSecAttrService as String: "MitKarte.daily",
        kSecAttrAccount as String: "today",
      ]
    }

    static func read() -> DailySnapshot? {
      guard var request = query else { return nil }
      request[kSecReturnData as String] = true
      var item: CFTypeRef?
      guard SecItemCopyMatching(request as CFDictionary, &item) == errSecSuccess,
        let data = item as? Data
      else { return nil }
      return try? JSONDecoder().decode(Self.self, from: data)
    }

    func publish() -> Bool {
      guard var request = Self.query, Self.read() != self,
        let data = try? JSONEncoder().encode(self)
      else { return false }
      let changes = [kSecValueData as String: data]
      let status = SecItemUpdate(request as CFDictionary, changes as CFDictionary)
      if status != errSecItemNotFound { return status == errSecSuccess }
      request[kSecValueData as String] = data
      request[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
      return SecItemAdd(request as CFDictionary, nil) == errSecSuccess
    }
  }
#endif
