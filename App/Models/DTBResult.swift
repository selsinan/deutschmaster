import Foundation

/// DTB B2 Übungstest 1, revised edition, pages 47–49.
struct DTBResult {
  struct Criterion: Identifiable {
    let id: String
    let points: [Double]
    init(_ id: String, _ points: [Double]) {
      self.id = id
      self.points = points
    }
  }

  static let writing: [Criterion] = [
    Criterion("21 · E-posta", [7, 5, 3, 0]),
    Criterion("42 · İsim", [0.5, 0]),
    Criterion("43 · Telefon", [0.5, 0]),
    Criterion("44 · Diğer bilgiler", [4, 3, 2, 1, 0]),
    Criterion("45 · Yapılacaklar", [1, 0]),
    Criterion("58 · Forum", [14, 10.5, 5.5, 0]),
    Criterion("Yazma II", [9, 7, 3.5, 0]),
    Criterion("Yazma III", [9, 7, 3.5, 0]),
    Criterion("Yazma IV", [9, 7, 3.5, 0]),
  ]
  static let speaking: [Criterion] = [
    Criterion("1A · Konu", [5, 3.5, 2, 0]),
    Criterion("1B · Sorular", [5, 3.5, 2, 0]),
    Criterion("1C · Açıklama", [2, 1.5, 1, 0]),
    Criterion("2 · Sohbet", [8, 6, 3, 0]),
    Criterion("3 · Çözüm", [10, 7.5, 4, 0]),
    Criterion("Konuşma II", [10, 7.5, 4, 0]),
    Criterion("Konuşma III", [10, 7.5, 4, 0]),
    Criterion("Konuşma IV", [10, 7.5, 4, 0]),
  ]
  let reading, listening, language: Double
  let written, oral: Double?
  init(_ attempt: MockAttempt, paper: BerufExam? = nil) {
    func subtotal(_ range: ClosedRange<Int>) -> Double {
      if let paper { return paper.score(attempt.answers, in: range) }
      let groups = MockExam.dtb.groups.filter { range.contains($0.id) }
      return MockExam.dtb.score(attempt.answers, in: groups)
    }
    func manual(_ criteria: [Criterion]) -> Double? {
      var total = 0.0
      for criterion in criteria {
        guard let value = attempt.ratings?[criterion.id], criterion.points.contains(value) else {
          return nil
        }
        total += value
      }
      return total
    }
    reading = subtotal(1...20)
    listening = subtotal(22...41)
    language = subtotal(46...57)
    written = manual(Self.writing).map { $0 + subtotal(46...57) }
    oral = manual(Self.speaking)
  }

  var total: Double? {
    guard let written, let oral else { return nil }
    return reading + listening + written + oral
  }
  var meetsTarget: Bool? {
    guard let total, let written, let oral else { return nil }
    let skills = [reading, listening, written, oral]
    return total >= 144 && skills.filter { $0 >= 36 }.count >= 3 && skills.allSatisfy { $0 >= 24 }
  }
}
