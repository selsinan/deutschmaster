import Foundation

struct AcademyTopic: Identifiable {
  let rule: GrammarRule
  let title: String
  let prompts: [String]
  let transfer: String
  var id: String { rule.id }

  static let all: [AcademyTopic] = syllabus.split(separator: "\n").compactMap { row in
    let fields = row.components(separatedBy: "|")
    guard fields.count == 5, let rule = GrammarRule.find(fields[0]) else { return nil }
    return AcademyTopic(
      rule: rule, title: fields[1], prompts: rule.variants + [fields[2], fields[3]],
      transfer: fields[4])
  }

  static func course(_ level: Level) -> [Self] {
    let topics = all.filter { $0.id.hasPrefix(level.rawValue + "_") }
      .sorted { $0.rule.position < $1.rule.position }
    var seen = Set<String>()
    let chapters = topics.map { $0.rule.chapter?.id ?? $0.id }.filter { seen.insert($0).inserted }
    return chapters.flatMap { chapter in topics.filter { ($0.rule.chapter?.id ?? $0.id) == chapter } }
  }

  var exercises: [AcademyExercise] {
    (0..<20).map { AcademyExercise(topic: self, number: $0) }
  }

  func next(_ record: AcademyRecord, count: Int) -> [AcademyExercise] {
    var pool = exercises
    let offset = max(0, record.attempts) % pool.count
    pool = Array(pool[offset...] + pool[..<offset])
    let unseen = pool.filter { !record.solved.contains($0.number) }
    let done = pool.filter { record.solved.contains($0.number) }
    return Array((unseen + done).prefix(count))
  }

  static func daily(_ level: Level, book: ProgressBook, now: Date = Date()) -> [AcademyExercise] {
    let course = course(level)
    let records = book.academy ?? [:]
    let day = Calendar.current.ordinality(of: .day, in: .era, for: now) ?? 0
    func priority(_ topic: Self) -> Int {
      let record = records[topic.id]
      if record?.retry != nil || (book.rules?[topic.id]?.due ?? .distantFuture) <= now { return 0 }
      if book.rules?[topic.id] != nil && record == nil { return 1 }
      if let record, record.memory.due <= now { return 1 }
      if record == nil { return 2 }
      return 3
    }
    let ordered = course.enumerated().sorted { a, b in
      let x = priority(a.element)
      let y = priority(b.element)
      if x != y { return x < y }
      let left = records[a.element.id]?.memory.due ?? .distantPast
      let right = records[b.element.id]?.memory.due ?? .distantPast
      if left != right { return left < right }
      if x == 2 { return a.offset < b.offset }
      return (a.offset + day) % course.count < (b.offset + day) % course.count
    }
    return ordered.prefix(5).enumerated().compactMap { index, pair in
      let topic = pair.element
      let record = records[topic.id] ?? AcademyRecord()
      let pool = topic.next(record, count: 20)
      if let retry = record.retry, let missed = pool.first(where: { $0.number == retry }) {
        return missed
      }
      return pool.first { $0.kind.rawValue == index % 4 && !record.solved.contains($0.number) }
        ?? pool.first
    }
  }
}

struct AcademyExercise: Identifiable {
  enum Kind: Int { case choose, order, fill, dictate }
  let topic: AcademyTopic
  let number: Int
  var id: String { topic.id + "-" + String(number) }
  var kind: Kind { Kind(rawValue: number % 4) ?? .choose }
  var prompt: String { topic.prompts[number % 5] }
  var answer: String {
    let word = topic.rule.answer
    return prompt.hasPrefix("___") ? word.prefix(1).uppercased() + word.dropFirst() : word
  }
  var sentence: String { prompt.replacingOccurrences(of: "___", with: answer) }
  var tokens: [String] { sentence.components(separatedBy: " ") }
  func matches(_ text: String) -> Bool {
    let full = kind == .order || kind == .dictate
    let expected = full ? sentence : answer
    if kind == .choose { return text == topic.rule.answer }
    func normal(_ input: String) -> String {
      let plain = input.split { $0.isWhitespace || ".,!?„“".contains($0) }.joined(separator: " ")
      return topic.id == "B2_NOM" ? plain : plain.lowercased()
    }
    return normal(text) == normal(expected)
  }
}

extension ProgressBook {
  mutating func recordAcademy(_ exercise: AcademyExercise, correct: Bool, now: Date = Date()) {
    let key = exercise.topic.id
    var item = academy?[key] ?? AcademyRecord()
    item.attempts += 1
    if correct {
      item.solved.insert(exercise.number)
      if item.retry == exercise.number { item.retry = nil }
    } else {
      item.retry = exercise.number
      item.mistakes += 1
    }
    // A block of same-day drills is one spaced review, not five days of recall.
    if !correct || item.memory.due <= now { item.memory.mark(correct, now: now) }
    if academy == nil { academy = [:] }
    academy?[key] = item
    recordRule(key, correct: correct, variant: exercise.number % 5, now: now)
  }

  mutating func noteGrammar(in text: String) {
    for fix in GrammarSignal.detect(text) where rules?[fix.rule] == nil {
      recordRule(fix.rule, correct: false, variant: 0)
    }
  }
}

struct GrammarSignal {
  let rule, error, correction: String
  static func detect(_ text: String) -> [Self] {
    let pairs = [
      ("A2_PERFEKT", "ich habe gegangen", "ich bin gegangen"),
      ("A2_HAT", "ich bin gearbeitet", "ich habe gearbeitet"),
      ("A1_SEIN", "ich habe müde", "ich bin müde"),
      ("A1_HABEN", "ich hat", "ich habe"),
      ("A2_DAT", "mit den bus", "mit dem Bus"),
      ("A2_DAT", "mit der zug", "mit dem Zug"),
      ("A1_HABEN", "ich bin hunger", "ich habe Hunger"),
      ("A1_HABEN", "ich bin durst", "ich habe Durst"),
      ("A1_AUS", "ich komme aus die türkei", "ich komme aus der Türkei"),
      ("B1_WEIL", "weil ich bin müde", "weil ich müde bin"),
      ("B1_DASS", "dass ich habe zeit", "dass ich Zeit habe"),
    ]
    return pairs.compactMap { key, source, replacement in
      guard
        let match = text.range(
          of: "\\b" + source + "\\b", options: [.regularExpression, .caseInsensitive])
      else { return nil }
      return GrammarSignal(rule: key, error: String(text[match]), correction: replacement)
    }
  }
}
