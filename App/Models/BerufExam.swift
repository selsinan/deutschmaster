import Foundation

/// A numbered item in an original paper. Empty options denote a written response.
struct BerufItem: Identifiable {
  let id: Int
  let prompt: String
  let options: [String]
  let answer: String
  let explanation: String
  var letters: [String] {
    if options.isEmpty { return [] }
    if options.count == 2 { return ["+", "-"] }
    if (10...13).contains(id) { return Array("abcdefx").map(String.init) }
    return "abcdefghij".prefix(options.count).map(String.init)
  }
  init(_ id: Int, _ prompt: String, _ options: [String], _ answer: String, _ explanation: String) {
    self.id = id
    self.prompt = prompt
    self.options = options
    self.answer = answer
    self.explanation = explanation
  }
  static func binary(_ n: Int, _ text: String, _ correct: Bool, _ why: String) -> Self {
    Self(n, text, ["Richtig", "Falsch"], correct ? "+" : "-", why)
  }
  static func open(_ n: Int, _ text: String, _ sample: String) -> Self {
    Self(n, text, [], "", sample)
  }
}

struct BerufPart: Identifiable {
  let title: String
  let text: String
  let clips: [[String]]
  let items: [BerufItem]
  var id: String { title }
  init(_ title: String, _ text: String, audio: [[String]] = [], _ items: [BerufItem] = []) {
    self.title = title
    self.text = text
    self.clips = audio
    self.items = items
  }

  static func match(_ title: String, _ instruction: String, _ bank: [String], _ start: Int,
                    _ prompts: [String], _ key: String, audio: [[String]] = []) -> Self {
    let labels = Array("abcdefghij")
    let list = bank.enumerated().map { "\(labels[$0.offset])  \($0.element)" }.joined(separator: "\n\n")
    var choices = bank
    if start == 10 { choices.append("Kein passender Beitrag") }
    let items = zip(prompts, key).enumerated().map { i, pair in
      BerufItem(start + i, pair.0, choices, String(pair.1), "")
    }
    return Self(title, instruction + "\n\n" + list, audio: audio, items)
  }

  static func call(_ message: String, _ key: String, _ notes: [String]) -> Self {
    Self("Hören und Schreiben", "Hören Sie die Nachricht einmal. Füllen Sie die Telefonnotiz für Ihr Team aus.",
         audio: [[message]], [
          .init(41, "Grund des Anrufs", ["Angebot", "Bestellung oder Buchung", "Beschwerde"], key, ""),
          .open(42, "Name und Firma", notes[0]), .open(43, "Telefonnummer", notes[1]),
          .open(44, "Weitere Informationen", notes[2]), .open(45, "Zu erledigen", notes[3])
         ])
  }

  static func forum(_ a: String, _ b: String, _ guidance: String) -> Self {
    Self("Schreiben · 58", "A · " + a + "\n\nB · " + b, [
      .open(58, "Wählen Sie A oder B. Verfassen Sie einen Beitrag für das Firmenforum. Begründen Sie Ihre Meinung mit Beispielen, berücksichtigen Sie andere Sichtweisen und gliedern Sie Ihren Beitrag.", guidance)
    ])
  }
}

struct BerufExam: Identifiable {
  static let all: [Self] = [.textiles, .catering]
  static let stages = ["Lesen", "Lesen und Schreiben", "Hören", "Hören und Schreiben",
                       "Sprachbausteine und Schreiben", "Sprechen"]
  static let minutes = [45, 20, 20, 5, 35, 16]
  let id: String
  let title: String
  let sections: [[BerufPart]]
  var questions: [BerufItem] { sections.flatMap { $0 }.flatMap(\.items) }

  func score(_ answers: [Int: String], in range: ClosedRange<Int>) -> Double {
    questions.reduce(0.0) { total, q in
      guard range.contains(q.id), !q.answer.isEmpty, answers[q.id] == q.answer else { return total }
      return total + (q.id >= 46 ? 0.5 : 3)
    }
  }

  static func oral(_ topics: [String], _ chats: [String], _ issue: String) -> [BerufPart] {
    [
      BerufPart("Sprechen 1 · 8 min", """
        1A · Wählen Sie pro Person eines der beiden Themen. Sprechen Sie jeweils etwa zwei Minuten frei und nennen Sie konkrete Beispiele.

        A
        1. \(topics[0])
        2. \(topics[1])

        B
        1. \(topics[2])
        2. \(topics[3])

        1B · Die prüfende Person fragt nach. Was war besonders schwierig? Was würden Sie heute anders machen?

        1C · Die zuhörende Person erklärt einen wichtigen Aspekt des Vortrags in eigenen Worten. Wechseln Sie dann die Rollen.
        """),
      BerufPart("Sprechen 2 · 3 min", """
        Sie unterhalten sich in der Pause. Beginnen Sie abwechselnd ein Gespräch, reagieren Sie aufeinander und fragen Sie nach.

        A · \(chats[0])

        B · \(chats[1])
        """),
      BerufPart("Sprechen 3 · 5 min", """
        \(issue)

        Besprechen Sie zu zweit die nächsten Schritte. Vergleichen Sie Vorschläge, reagieren Sie auf Einwände und legen Sie fest, wer bis wann welche Aufgabe übernimmt. Wie lässt sich eine Wiederholung verhindern?
        """)
    ]
  }
}

struct BerufSession: Codable, Equatable {
  var attempt = MockAttempt()
  var part = 0
  var heard: Set<String> = []
  var complete: Bool { attempt.index >= BerufExam.stages.count }
  mutating func begin(at now: Date) {
    guard !complete, attempt.deadline == nil else { return }
    attempt.deadline = now.addingTimeInterval(Double(BerufExam.minutes[attempt.index] * 60))
  }
  mutating func finish() {
    guard attempt.deadline != nil else { return }
    attempt.submit()
    part = 0
  }
  mutating func expire(at now: Date) {
    if attempt.deadline != nil && attempt.remaining(at: now) == 0 { finish() }
  }
}

extension BerufPart {
  func clipIndex(before number: Int) -> Int? {
    guard !clips.isEmpty else { return nil }
    switch number {
    case 22, 24, 26: return (number - 22) / 2
    case 28...31: return number - 28
    case 32, 41: return 0
    case 36...40: return number - 36
    default: return nil
    }
  }
}

extension BerufSession {
  func valid(for paper: BerufExam) -> Bool {
    if complete { return attempt.index == paper.sections.count && attempt.deadline == nil }
    return paper.sections.indices.contains(attempt.index) && paper.sections[attempt.index].indices.contains(part)
  }
}
