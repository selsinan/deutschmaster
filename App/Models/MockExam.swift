import Foundation

/// Page numbers refer to the PDF file, including its cover sheets.
enum MockExam: String, CaseIterable {
  case general, plus, dtb

  static func identify(pdfSHA256: String) -> MockExam? {
    switch pdfSHA256 {
    case "f4c07dfbf70bff1ad0a97b2917027b1b32ef3997042a55b194ca3e674c8701cf": return .dtb
    case "eb04a597536837e8df6713ebab62f58c82526980130eef7a14b0769179e1df0b": return .general
    case "6a9a1220bf97af868a5fa00a1a4cecf27054fe59cd0a9ce30c85d6bef2ddd3cf": return .plus
    default: return nil
    }
  }

  var audioSHA256: String? {
    switch self {
    case .dtb: return nil
    case .general: return "259a69c6c70d5819ab45c9c78ab87d3507ab4b827df38cf4a5a3d33806cea912"
    case .plus: return "10c185a876ea257625656897a07238cf60f220d6c048a82d8c58838fbdeafb6d"
    }
  }

  var title: String {
    self == .dtb ? Track.beruf : self == .general ? "telc Deutsch B2" : "telc Deutsch B2+ Beruf"
  }
  var rubric: Int { self == .dtb ? 40 : self == .general ? 42 : 36 }
  var answerPage: Int { self == .dtb ? 54 : self == .general ? 49 : 55 }

  // Übungstest 1, printed pages 47, 53 and 54 (dots represent manually assessed tasks). Only match the corresponding PDF edition.
  private var key: [Character] {
    switch self {
    case .dtb: return Array("fchad-c+cfbcxcccccbb.-c+c-bfcdecbacaacbba....hfbiacbcbcbb.")
    case .general: return Array("bafdiaacccabjxfihgcebcbbcaabbcjfkcmobhld+++--+--++-+-++--+-+")
    case .plus: return Array("cbcccbbbbaacaaccbabb+-+---bacaacbbbbbbcbcacaabccacmdnfcakleo")
    }
  }
  var numbers: [Int] { groups.flatMap { Array($0.range) } }
  func solution(_ number: Int) -> String {
    let answers = key
    guard number > 0, number <= answers.count, answers[number - 1] != "." else { return "" }
    return String(answers[number - 1])
  }

  struct Group: Identifiable {
    let title: String
    let range: ClosedRange<Int>
    private let alphabet: String
    private let binary: Set<Int>
    func options(_ number: Int) -> String { binary.contains(number) ? "+-" : alphabet }
    let weight: Double
    var id: Int { range.lowerBound }
    init(
      _ title: String, _ range: ClosedRange<Int>, _ alphabet: String, _ weight: Double,
      binary: Set<Int> = []
    ) {
      self.binary = binary
      self.title = title
      self.range = range
      self.alphabet = alphabet
      self.weight = weight
    }
  }

  var groups: [Group] {
    switch self {
    case .dtb:
      return [
        Group("Lesen 1", 1...5, "abcdefgh", 3),
        Group("Lesen 2", 6...9, "abc", 3, binary: [6, 8]),
        Group("Lesen 3", 10...13, "abcdefx", 3),
        Group("Lesen 4", 14...18, "abc", 3),
        Group("Lesen und Schreiben", 19...20, "abc", 3),
        Group("Hören 1", 22...27, "abc", 3, binary: [22, 24, 26]),
        Group("Hören 2", 28...31, "abcdef", 3),
        Group("Hören 3", 32...35, "abc", 3),
        Group("Hören 4", 36...40, "abc", 3),
        Group("Hören und Schreiben", 41...41, "abc", 3),
        Group("Sprachbausteine 1", 46...51, "abcdefghij", 0.5),
        Group("Sprachbausteine 2", 52...57, "abc", 0.5),
      ]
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
    case .dtb:
      // The invigilator instructions (p. 44) combine reading and listening with their writing tasks.
      return [
        Stage(
          title: "Lesen + Lesen und Schreiben", pages: 8...17, minutes: 65, numbers: Array(1...20),
          prompts: ["21 · Şikâyete yanıt"]),
        Stage(
          title: "Hören + Hören und Schreiben", pages: 18...22, minutes: 25,
          numbers: Array(22...41),
          listening: true,
          prompts: ["42 · İsim", "43 · Telefon", "44 · Diğer bilgiler", "45 · Yapılacaklar"]),
        Stage(
          title: "Sprachbausteine und Schreiben", pages: 23...25, minutes: 35,
          numbers: Array(46...57),
          prompts: ["58 · Forumsbeitrag"]),
        Stage(title: "Sprechen · İkili sınav", pages: 27...29, minutes: 16),
      ]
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
    if self == .dtb {
      return
        "Okuma 60, dinleme 60, dil bilgisi 6 puan. Kalan 54 yazma ve 60 konuşma puanını 40–49. sayfalardaki ölçütlerle değerlendir."
    }
    return self == .general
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

struct MockAttempt: Codable, Equatable {
  var index = 0
  var deadline: Date?
  var answers: [Int: String] = [:]
  var drafts: [String: String] = [:]
  // Optional for attempts created before the DTB rubric was added.
  var ratings: [String: Double]?
  var speakingTopics: [Int]?

  func remaining(at now: Date) -> Int {
    guard let deadline else { return 0 }
    return max(0, Int(ceil(deadline.timeIntervalSince(now))))
  }
  mutating func begin(_ exam: MockExam, at now: Date) {
    guard deadline == nil, exam.stages.indices.contains(index) else { return }
    if exam == .dtb && index == exam.stages.count - 1 {
      speakingTopics = Array((1...8).shuffled().prefix(4))
    }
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
      exam.groups.contains(where: {
        $0.range.contains(number) && $0.options(number).contains(value)
      })
    else { return }
    if answers[number] == value { answers[number] = nil } else { answers[number] = value }
  }
}

struct SectionProgress {
  let filled: Int
  let total: Int
  var fraction: Double { total > 0 ? Double(filled) / Double(total) : 0 }

  init(_ stage: MockExam.Stage, attempt: MockAttempt) {
    total = stage.numbers.count + stage.prompts.count
    let selected = stage.numbers.filter { attempt.answers[$0] != nil }.count
    let written = stage.prompts.filter {
      !(attempt.drafts[$0] ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }.count
    filled = selected + written
  }
}
