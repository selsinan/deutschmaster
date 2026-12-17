import Foundation

/// A question points to the one-based dialogue turn that justifies its answer.
struct ListeningQuestion {
  enum Kind { case statement, choice, match }
  let kind: Kind
  let prompt: String
  let options: [String]
  let answer: Int
  let evidence: Int

  static func statement(_ turn: Int, _ correct: Bool, _ text: String) -> Self {
    Self(
      kind: .statement, prompt: text, options: ["Richtig", "Falsch"],
      answer: correct ? 0 : 1, evidence: turn)
  }

  static func choice(
    _ turn: Int, _ prompt: String, _ a: String, _ b: String, _ c: String,
    answer: Int
  ) -> Self {
    Self(kind: .choice, prompt: prompt, options: [a, b, c], answer: answer, evidence: turn)
  }

  func optionLabel(_ index: Int) -> String {
    guard options.indices.contains(index) else { return "" }
    if kind == .statement { return options[index] }
    let letter = String("abcdefghij".dropFirst(index).prefix(1))
    return "\(letter) · \(options[index])"
  }
}

struct ListeningDialogue: Identifiable {
  let title: String
  let turns: [String]
  let questions: [ListeningQuestion]
  var id: String { title }

  init(_ title: String, turns: [String], questions: [ListeningQuestion]) {
    self.title = title
    self.turns = turns
    self.questions = questions
  }

  static func matching(
    _ title: String, turns: [String], pairs: [(Int, String, String)],
    extras: [String], alternatives: [ListeningQuestion]
  ) -> Self {
    let bank = (pairs.map { $0.2 } + extras).sorted()
    let items = pairs.map { turn, prompt, solution in
      ListeningQuestion(
        kind: .match, prompt: prompt, options: bank,
        answer: bank.firstIndex(of: solution) ?? -1, evidence: turn)
    }
    return Self(title, turns: turns, questions: items + alternatives)
  }

  func evidence(for item: ListeningQuestion) -> String {
    turns.indices.contains(item.evidence - 1) ? turns[item.evidence - 1] : ""
  }
}

/// The recordings are original drills. The question pattern and suggested listening
/// limit depend on the selected track. Some recordings support two different tasks.
enum ListeningFormat {
  case shortTalk, matching, conversation, interview, workplace, mixed, radio

  init(track: Track) {
    switch (track.level, track.exam) {
    case (.B2, Track.beruf): self = .workplace
    case (.B2, Track.plus): self = .radio
    case (.A1, _): self = .shortTalk
    case (.A2, "DTZ A2–B1"), (.B1, "DTZ A2–B1"), (.B1, "Goethe"), (.B2, "Goethe"):
      self = .mixed
    case (.A2, _): self = .matching
    case (.B1, _): self = .conversation
    case (.B2, "telc Deutsch"): self = .interview
    case (.B2, _): self = .mixed
    case (.C1, _), (.C2, _): self = .radio
    }
  }

  var repetitions: Int {
    switch self {
    case .shortTalk, .matching, .conversation: return 2
    default: return 1
    }
  }

  var instruction: String {
    switch self {
    case .matching:
      return "Ordnen Sie jeder Person die passende Antwort zu. Drei Antworten bleiben übrig."
    case .conversation, .interview: return "Sind die Aussagen richtig oder falsch?"
    case .mixed, .workplace:
      return "Ist die Aussage richtig oder falsch? Wählen Sie danach a, b oder c."
    case .shortTalk, .radio: return "Welche Antwort passt am besten? Wählen Sie a, b oder c."
    }
  }

  func exercise(_ recording: ListeningDialogue) -> ListeningDialogue {
    let statements = recording.questions.filter { $0.kind == .statement }
    let choices = recording.questions.filter { $0.kind == .choice }
    let items: [ListeningQuestion]
    switch self {
    case .matching: items = recording.questions.filter { $0.kind == .match }
    case .conversation, .interview: items = statements
    case .workplace, .mixed: items = Array(statements.prefix(1)) + Array(choices.prefix(1))
    case .shortTalk, .radio: items = choices
    }
    return ListeningDialogue(recording.title, turns: recording.turns, questions: items)
  }
}

extension ListeningDialogue {
  static func course(_ track: Track) -> [Self] {
    let recordings: [Self]
    switch track.level {
    case .A1: recordings = elementary
    case .A2: recordings = everyday
    case .B1: recordings = conversations
    case .B2: recordings = track.job ? professional : interviews
    case .C1: recordings = advanced
    case .C2: recordings = debates
    }
    let format = ListeningFormat(track: track)
    return recordings.map(format.exercise)
  }
}

struct ListeningRound {
  let dialogue: ListeningDialogue
  let format: ListeningFormat
  let examPace: Bool
  private(set) var plays = 0
  private(set) var answers: [Int: Int] = [:]
  private(set) var submitted = false

  init(_ dialogue: ListeningDialogue, format: ListeningFormat, examPace: Bool) {
    self.dialogue = dialogue
    self.format = format
    self.examPace = examPace
  }

  var canPlay: Bool { !examPace || submitted || plays < format.repetitions }
  var canRead: Bool { !examPace || submitted }
  var score: Int? {
    guard submitted else { return nil }
    return dialogue.questions.indices.filter { answers[$0] == dialogue.questions[$0].answer }.count
  }

  mutating func finishedPlayback() {
    if !submitted && canPlay { plays += 1 }
  }

  mutating func choose(_ option: Int, for index: Int) {
    guard !submitted, dialogue.questions.indices.contains(index),
      dialogue.questions[index].options.indices.contains(option)
    else { return }
    if dialogue.questions[index].kind == .match,
      let old = answers.first(where: { $0.value == option })?.key
    {
      answers[old] = nil
    }
    answers[index] = option
  }

  func canSubmit(usingText: Bool) -> Bool {
    !submitted && !dialogue.questions.isEmpty && answers.count == dialogue.questions.count
      && (plays > 0 || (usingText && canRead))
  }

  @discardableResult
  mutating func submit(usingText: Bool) -> Bool {
    guard canSubmit(usingText: usingText) else { return false }
    submitted = true
    return true
  }
}
