import Foundation

enum SyncIssue: Error { case conflict, invalid, tooLarge, busy }
enum Resolution { case ask, local, remote }

/// Three-way reconciliation against the last acknowledged snapshot. Only an
/// overlapping edit to the same entry requires a choice from the user.
struct Reconcile {
  let policy: Resolution
  func field<T: Equatable>(_ base: T, _ local: T, _ remote: T) throws -> T {
    if local == base { return remote }
    if remote == base || local == remote { return local }
    switch policy {
    case .ask: throw SyncIssue.conflict
    case .local: return local
    case .remote: return remote
    }
  }

  func map<T: Equatable>(_ base: [String: T], _ local: [String: T], _ remote: [String: T]) throws
    -> [String: T]
  {
    var merged = remote
    for id in Set(base.keys).union(local.keys) {
      merged[id] = try field(base[id], local[id], remote[id])
    }
    return merged
  }

  func tags(_ base: Set<String>?, _ local: Set<String>?, _ remote: Set<String>?) -> Set<String> {
    let a = local ?? []
    let b = remote ?? []
    let old = base ?? []
    return a.intersection(b).union(a.union(b).subtracting(old))
  }

  func book(_ b: ProgressBook, _ l: ProgressBook, _ r: ProgressBook) throws -> ProgressBook {
    var out = l
    func cards(_ book: ProgressBook) -> [String: Card] {
      Dictionary(book.personal.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
    }
    var remaining = try map(cards(b), cards(l), cards(r))
    out.personal = (l.personal + r.personal).compactMap { remaining.removeValue(forKey: $0.id) }
    out.missed = try map(b.missed, l.missed, r.missed)
    out.reviews = try map(b.reviews, l.reviews, r.reviews)
    out.rules = try map(b.rules ?? [:], l.rules ?? [:], r.rules ?? [:])
    if b.academy != nil || l.academy != nil || r.academy != nil {
      out.academy = try map(b.academy ?? [:], l.academy ?? [:], r.academy ?? [:])
    }
    if let remote = r.activity {
      if out.activity == nil { out.activity = [:] }
      for (id, value) in remote {
        out.activity?[id, default: ProgressBook.Activity()].merge(value)
      }
    }
    out.learned = tags(b.learned, l.learned, r.learned).subtracting(out.missed.keys)
    if l.favorites != nil || r.favorites != nil || b.favorites != nil {
      out.favorites = tags(b.favorites, l.favorites, r.favorites)
    }
    out.historyStart = [l.historyStart, r.historyStart].compactMap { $0 }.min()
    if let remote = r.reviewDays {
      let days = (l.reviewDays ?? [:]).merging(remote) { $0.union($1) }
      out.reviewDays = Dictionary(uniqueKeysWithValues: days.keys.sorted().suffix(30).map { ($0, days[$0]!) })
    }
    out.countdown = try field(b.countdown, l.countdown, r.countdown)
    if b.repeatIDs != nil || l.repeatIDs != nil || r.repeatIDs != nil {
      out.repeatIDs = tags(b.repeatIDs, l.repeatIDs, r.repeatIDs).subtracting(out.learned)
    }
    out.triedExercises = tags(b.triedExercises, l.triedExercises, r.triedExercises)
    out.masteredExercises = tags(b.masteredExercises, l.masteredExercises, r.masteredExercises)
    out.seen = tags(b.seen, l.seen, r.seen)
    out.drafts = try map(b.drafts, l.drafts, r.drafts)
    out.dialogues = try map(b.dialogues ?? [:], l.dialogues ?? [:], r.dialogues ?? [:])
    out.stamps = (l.stamps ?? [:]).merging(r.stamps ?? [:], uniquingKeysWith: max)
    out.libraryStart = [l.libraryStart, r.libraryStart].compactMap { $0 }.min()
    out.attempts = max(l.attempts, r.attempts, l.attempts + r.attempts - b.attempts)
    out.hits = max(l.hits, r.hits, l.hits + r.hits - b.hits)
    if (r.lastDay ?? .distantPast) > (l.lastDay ?? .distantPast) {
      out.lastDay = r.lastDay
      out.drop = r.drop
      out.lessonIndex = r.lessonIndex
      out.manualScenario = r.manualScenario
      out.tasks = r.tasks
    }
    if let a = l.lastDay, let other = r.lastDay, Calendar.current.isDate(a, inSameDayAs: other) {
      out.tasks = l.tasks.union(r.tasks)
    }
    return out
  }

  func combine(base: StudyArchive, local: StudyArchive, remote: StudyArchive) throws -> StudyArchive
  {
    var out = remote
    for (name, localBook) in local.books {
      if let other = remote.books[name] {
        let old = base.books[name] ?? ProgressBook()
        if localBook == old { continue }
        out.books[name] = other == old ? localBook : try book(old, localBook, other)
      } else {
        out.books[name] = localBook
      }
    }
    out.exams = try map(base.exams, local.exams, remote.exams)
    out.notes = try map(base.notes, local.notes, remote.notes)
    return out
  }
}

/// Allow-list storage keys. Do not copy preferences, credentials, recordings or documents.
struct StudyArchive: Codable, Equatable {
  var format = 1
  var books: [String: ProgressBook] = [:]
  var exams: [String: MockAttempt] = [:]
  var notes: [String: String] = [:]
  // Receipts make retries safe even if a successful response was lost.
  var receipts: [String: UUID] = [:]
  static let routes = Set(
    Level.allCases.flatMap { level in level.exams.map { Track(level: level, exam: $0).key } })
  var empty: Bool { books.isEmpty && exams.isEmpty && notes.isEmpty }

  static func read(_ owner: String, defaults: UserDefaults = .standard) throws -> Self {
    var snapshot = Self()
    let prefix = owner + "/"
    let decoder = JSONDecoder()
    for (key, value) in defaults.dictionaryRepresentation() where key.hasPrefix(prefix) {
      let name = String(key.dropFirst(prefix.count))
      if Self.routes.contains(name), let data = value as? Data {
        snapshot.books[name] = try decoder.decode(ProgressBook.self, from: data)
      } else if name.hasPrefix("exam/"), let data = value as? Data {
        snapshot.exams[name] = try decoder.decode(MockAttempt.self, from: data)
      } else if name.hasPrefix("paper/"), let text = value as? String {
        snapshot.notes[name] = text
      }
    }
    return snapshot
  }

  func validate() throws {
    guard format == 1, Set(books.keys).isSubset(of: Self.routes),
      exams.keys.allSatisfy({ $0.hasPrefix("exam/") }),
      notes.keys.allSatisfy({ $0.hasPrefix("paper/") }),
      books.values.allSatisfy({
        $0.hits >= 0 && $0.hits <= $0.attempts && $0.attempts < 1_000_000_000
      }),
      exams.values.allSatisfy({
        $0.index >= 0 && $0.index < 100 && abs($0.deadline?.timeIntervalSinceNow ?? 0) < 1e12
      })
    else { throw SyncIssue.invalid }
  }

  func install(_ owner: String, defaults: UserDefaults = .standard) throws {
    try validate()
    let encoder = JSONEncoder()
    for (name, item) in books { defaults.set(try encoder.encode(item), forKey: owner + "/" + name) }
    for (name, item) in exams { defaults.set(try encoder.encode(item), forKey: owner + "/" + name) }
    for (name, item) in notes { defaults.set(item, forKey: owner + "/" + name) }
  }
}

struct SyncLedger: Codable {
  var writer = UUID().uuidString
  var base = StudyArchive()
  var pending: StudyArchive?

  func merged(_ local: StudyArchive, remote: StudyArchive, policy: Resolution) throws
    -> StudyArchive
  {
    var ancestor = base
    if let pending, let receipt = pending.receipts[writer], remote.receipts[writer] == receipt {
      ancestor = pending
    }
    return try Reconcile(policy: policy).combine(base: ancestor, local: local, remote: remote)
  }
}

struct CloudSnapshot: Decodable {
  let revision: UUID
  let payload: String
  func unpack() throws -> StudyArchive {
    guard let data = Data(base64Encoded: payload) else { throw SyncIssue.invalid }
    let archive = try JSONDecoder().decode(StudyArchive.self, from: data)
    try archive.validate()
    return archive
  }
}
extension Cloud {
  func snapshot() async throws -> CloudSnapshot? {
    let data = try await call("rest/v1/study_progress?select=revision,payload")
    return try JSONDecoder().decode([CloudSnapshot].self, from: data).first
  }
  func upload(_ archive: StudyArchive, revision: UUID?, next: UUID) async throws -> Bool {
    let payload = try JSONEncoder().encode(archive).base64EncodedString()
    guard payload.utf8.count <= 4_194_304 else { throw SyncIssue.tooLarge }
    let result = try await call(
      "rest/v1/rpc/save_progress", "POST",
      [
        "expected": revision?.uuidString as Any? ?? NSNull(), "next_id": next.uuidString,
        "contents": payload,
      ])
    return try JSONDecoder().decode(Bool.self, from: result)
  }
}
