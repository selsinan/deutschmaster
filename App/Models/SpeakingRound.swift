import Foundation

struct SpokenAnswer: Equatable {
  let text: String
  let seconds: TimeInterval?
  init?(_ raw: String, seconds: TimeInterval?) {
    let clean = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    guard clean.contains(where: { $0.isLetter || $0.isNumber }) else { return nil }
    text = clean
    self.seconds = seconds.flatMap { $0.isFinite && $0 > 0 ? $0 : nil }
  }
}

/// The default is always offline. Permission to record is separate from
/// permission to send a specific clip to Apple's recognition service.
enum SpeechRoute: Equatable {
  case local, review, apple
  static func choose(
    authorized: Bool, available: Bool, localSupport: Bool,
    approvedForThisClip: Bool = false
  ) -> Self {
    guard authorized && available else { return .review }
    if approvedForThisClip { return .apple }
    return localSupport ? .local : .review
  }
}

struct RecordedTurn {
  let duration: TimeInterval
  let text: String
  let incomplete: Bool

  var automaticAnswer: SpokenAnswer? {
    guard !incomplete else { return nil }
    return SpokenAnswer(text, seconds: duration)
  }
}

struct FollowUps: Equatable {
  let first, second: String
  let generated: Bool
}

struct SpeakingFeedback: Equatable {
  let grammar, format, next: String
  let generated: Bool
}

struct SpeakingRound {
  let topic: SpeakingTopic
  private(set) var answers: [SpokenAnswer] = []
  private(set) var questions: FollowUps?
  var complete: Bool { answers.count == 3 }
  var prompt: String? {
    switch answers.count {
    case 0: return topic.prompt
    case 1: return questions?.first
    case 2: return questions?.second
    default: return nil
    }
  }
  var prompts: [String] { [topic.prompt, questions?.first, questions?.second].compactMap { $0 } }
  var total: TimeInterval? {
    let durations = answers.compactMap(\.seconds)
    return durations.isEmpty ? nil : durations.reduce(0, +)
  }
  var timing: String {
    guard let seconds = answers.first?.seconds else { return L("İlk yanıt için süre ölçülmedi.") }
    let limit = Double(topic.seconds)
    if seconds > limit { return L("İlk yanıt hedefi aştı. Bir ana fikir ve bir örnek seç.") }
    if seconds < limit * 0.65 { return L("İlk yanıt kısa kaldı. Konuyla ilgili bir ayrıntı ekle.") }
    return L("İlk yanıt hedef süre içinde.")
  }
  static func clock(_ interval: TimeInterval) -> String {
    let s = Int(interval.rounded())
    return String(format: "%02d:%02d", s / 60, s % 60)
  }
  mutating func submit(_ answer: SpokenAnswer, followUps: FollowUps? = nil) {
    guard !complete else { return }
    if answers.isEmpty {
      guard let followUps else { return }
      questions = followUps
    }
    answers.append(answer)
  }
  mutating func undo() -> SpokenAnswer? {
    let last = answers.popLast()
    if answers.isEmpty { questions = nil }
    return last
  }
}

enum SpeechBoundary {
  // Select the quietest 100 ms within the last six seconds. The next
  // recognition request starts exactly where this one ends.
  static func split(_ samples: UnsafeBufferPointer<Float>, sampleRate: Int) -> Int {
    let width = sampleRate / 10
    guard width > 1, samples.count > sampleRate * 6 else { return samples.count }
    var best = samples.count
    var lowest = Float.infinity
    for start in stride(
      from: samples.count - width, through: samples.count - sampleRate * 6, by: -width)
    {
      let energy = samples[start..<(start + width)].reduce(Float.zero) { $0 + abs($1) }
      if energy < lowest {
        best = start + width / 2
        lowest = energy
      }
    }
    return best
  }
}
