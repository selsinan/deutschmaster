import Foundation

/// Page numbers refer to the PDF file, including its cover sheets.
enum MockExam: String, CaseIterable {
  case general, plus

  static func identify(pdfSHA256: String) -> MockExam? {
    switch pdfSHA256 {
    case "eb04a597536837e8df6713ebab62f58c82526980130eef7a14b0769179e1df0b": return .general
    case "6a9a1220bf97af868a5fa00a1a4cecf27054fe59cd0a9ce30c85d6bef2ddd3cf": return .plus
    default: return nil
    }
  }

  var audioSHA256: String {
    switch self {
    case .general: return "259a69c6c70d5819ab45c9c78ab87d3507ab4b827df38cf4a5a3d33806cea912"
    case .plus: return "10c185a876ea257625656897a07238cf60f220d6c048a82d8c58838fbdeafb6d"
    }
  }

  var title: String { self == .general ? "telc Deutsch B2" : "telc Deutsch B2+ Beruf" }
  var rubric: Int { self == .general ? 42 : 36 }
  var answerPage: Int { self == .general ? 49 : 55 }

  // Übungstest 1, printed pages 47 and 53. Only match the corresponding PDF edition.
  private var key: [Character] {
    switch self {
    case .general: return Array("bafdiaacccabjxfihgcebcbbcaabbcjfkcmobhld+++--+--++-+-++--+-+")
    case .plus: return Array("cbcccbbbbaacaaccbabb+-+---bacaacbbbbbbcbcacaabccacmdnfcakleo")
    }
  }
  func solution(_ number: Int) -> String { String(key[number - 1]) }

  struct Group: Identifiable {
    let title: String
    let range: ClosedRange<Int>
    let alphabet: String
    let weight: Double
    var id: Int { range.lowerBound }
    init(_ title: String, _ range: ClosedRange<Int>, _ alphabet: String, _ weight: Double) {
      self.title = title
      self.range = range
      self.alphabet = alphabet
      self.weight = weight
    }
  }

  var groups: [Group] {
    switch self {
    case .general:
      return [
        Group("Lesen 1", 1...5, "abcdefghij", 5),
        Group("Lesen 2", 6...10, "abc", 5),
        Group("Lesen 3", 11...20, "abcdefghijklx", 2.5),
        Group("Sprachbausteine 1", 21...30, "abc", 1.5),
        Group("Sprachbausteine 2", 31...40, "abcdefghijklmno", 1.5),
        Group("Hören 1", 41...45, "+-", 5),
        Group("Hören 2", 46...55, "+-", 2.5),
        Group("Hören 3", 56...60, "+-", 5),
      ]
    case .plus:
      return [
        Group("Lesen", 1...20, "abc", 1),
        Group("Hören 1", 21...26, "+-", 1),
        Group("Hören 2", 27...33, "abc", 1),
        Group("Hören 3", 34...40, "abc", 1),
        Group("Sprachbausteine 1", 41...50, "abc", 0.5),
        Group("Sprachbausteine 2", 51...60, "abcdefghijklmno", 0.5),
      ]
    }
  }
  struct Stage {
    let title: String
    let pages: ClosedRange<Int>?
    let minutes: Int
    var numbers: [Int] = []
    var listening = false
    var prompts: [String] = []
  }
  var stages: [Stage] {
    switch self {
    case .general:
      return [
        Stage(title: "Lesen & Sprachbausteine", pages: 8...16, minutes: 90, numbers: Array(1...40)),
        Stage(
          title: "Hören", pages: 17...19, minutes: 20, numbers: Array(41...60), listening: true),
        Stage(title: "Schreiben", pages: 20...22, minutes: 30, prompts: ["A veya B · E-posta"]),
        Stage(
          title: "Sprechen · Hazırlık", pages: 23...26, minutes: 20, prompts: ["Konuşma notları"]),
        Stage(title: "Sprechen · İkili sınav", pages: 23...26, minutes: 15),
      ]
    case .plus:
      return [
        Stage(
          title: "Lesen & Schreiben", pages: 8...20, minutes: 120, numbers: Array(1...20),
          prompts: ["Teil 1 · 180–200 kelime", "Teil 2 · 60–80 kelime"]),
        Stage(title: "Mola", pages: nil, minutes: 20),
        Stage(
          title: "Hören", pages: 21...23, minutes: 30, numbers: Array(21...40), listening: true),
        Stage(title: "Sprachbausteine", pages: 24...25, minutes: 30, numbers: Array(41...60)),
        Stage(
          title: "Sprechen · Hazırlık", pages: 26...35, minutes: 20, prompts: ["Konuşma notları"]),
        Stage(title: "Sprechen · İkili sınav", pages: 26...35, minutes: 18),
      ]
    }
  }
  var manual: String {
    self == .general
      ? "Yazma 45, konuşma 75 puan. Eşikler yazılı 135/225 ve sözlü 45/75."
      : "Yazma 25, konuşma 25 puan. Eşikler yazılı 45/75 ve sözlü 15/25."
  }
  func score(_ answers: [Int: String], in subset: [Group]? = nil) -> Double {
    (subset ?? groups).reduce(0) { total, group in
      total + group.weight * Double(group.range.filter { answers[$0] == solution($0) }.count)
    }
  }
  var maximum: Double { groups.reduce(0) { $0 + $1.weight * Double($1.range.count) } }
}

struct MockAttempt: Codable {
  var index = 0
  var deadline: Date?
  var answers: [Int: String] = [:]
  var drafts: [String: String] = [:]

  func remaining(at now: Date) -> Int {
    guard let deadline else { return 0 }
    return max(0, Int(ceil(deadline.timeIntervalSince(now))))
  }
  mutating func begin(_ exam: MockExam, at now: Date) {
    guard deadline == nil, exam.stages.indices.contains(index) else { return }
    deadline = now.addingTimeInterval(Double(exam.stages[index].minutes * 60))
  }
  mutating func submit() {
    guard deadline != nil else { return }
    index += 1
    deadline = nil
  }
  mutating func expire(at now: Date) {
    if deadline != nil && remaining(at: now) == 0 { submit() }
  }
  mutating func answer(_ value: String, number: Int, exam: MockExam, at now: Date) {
    guard remaining(at: now) > 0, exam.stages.indices.contains(index),
      exam.stages[index].numbers.contains(number), value.count == 1,
      exam.groups.contains(where: { $0.range.contains(number) && $0.alphabet.contains(value) })
    else { return }
    if answers[number] == value { answers[number] = nil } else { answers[number] = value }
  }
}
