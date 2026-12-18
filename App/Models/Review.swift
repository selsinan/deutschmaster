import Foundation

enum Recall: Int, CaseIterable {
  case again = 1
  case hard, good, easy
  var label: String { ["Unuttum", "Zor", "İyi", "Kolay"][rawValue - 1] }
}

/// FSRS-5 default weights, target retention 90%, without random interval fuzz.
/// Keep the old fields and make memory state optional for pre-MitKarte saves.
struct Review: Codable, Equatable {
  var stage = 0
  var due = Date.distantPast
  var stability: Double?
  var difficulty: Double?
  var last: Date?
  private static let weights = [
    0.40255, 1.18385, 3.173, 15.69105, 7.1949, 0.5345, 1.4604, 0.0046, 1.54575, 0.1192, 1.01925,
    1.9395, 0.11, 0.29605, 2.2698, 0.2315, 2.9898, 0.51655, 0.6621,
  ]
  mutating func mark(_ correct: Bool, now: Date) {
    let first = last == nil
    rate(correct ? .good : .again, now: now)
    if first && correct { schedule(1, now) }
  }
  private mutating func schedule(_ days: Int, _ now: Date) {
    due =
      Calendar.current.date(byAdding: .day, value: days, to: Calendar.current.startOfDay(for: now))
      ?? now
  }
  mutating func rate(_ grade: Recall, now: Date) {
    let w = Self.weights
    let g = Double(grade.rawValue)
    func initial(_ r: Double) -> Double { w[4] - exp(w[5] * (r - 1)) + 1 }
    var s = w[grade.rawValue - 1]
    var d = initial(g)
    if let old = stability, let prior = difficulty, let last {
      let days = max(
        0,
        Calendar.current.dateComponents(
          [.day], from: Calendar.current.startOfDay(for: last),
          to: Calendar.current.startOfDay(for: now)
        ).day ?? 0)
      let r = pow(1 + 19.0 / 81 * Double(days) / old, -0.5)
      let adjusted = prior - w[6] * (g - 3) * (10 - prior) / 9
      d = w[7] * initial(4) + (1 - w[7]) * adjusted
      if days == 0 {
        s = old * exp(w[17] * (g - 3 + w[18]))
      } else if grade == .again {
        s = min(
          old / exp(w[17] * w[18]),
          w[11] * pow(prior, -w[12]) * (pow(old + 1, w[13]) - 1) * exp((1 - r) * w[14]))
      } else {
        let factor = grade == .easy ? w[16] : grade == .hard ? w[15] : 1
        let gain = exp(w[8]) * (11 - prior) * pow(old, -w[9]) * (exp(w[10] * (1 - r)) - 1)
        s = old * (1 + gain * factor)
      }
    }
    s = min(36500, max(0.01, s))
    stability = s
    difficulty = min(10, max(1, d))
    last = now
    stage = grade == .again ? 0 : min(5, stage + 1)
    if grade == .again {
      due = now.addingTimeInterval(600)
    } else {
      schedule(max(1, Int(s.rounded())), now)
    }
  }
}

extension Review {
  enum Preview: Equatable { case minutes(Int), days(Int) }
  /// The next interval a grade would schedule, without changing this review.
  func preview(_ grade: Recall, now: Date = Date()) -> Preview {
    var copy = self
    copy.rate(grade, now: now)
    if grade == .again {
      return .minutes(max(1, Int((copy.due.timeIntervalSince(now) / 60).rounded())))
    }
    let calendar = Calendar.current
    let days =
      calendar.dateComponents(
        [.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: copy.due)
      ).day ?? 1
    return .days(max(1, days))
  }
}

struct RuleReview: Codable, Equatable {
  var index = 0
  var due: Date
  var variant: Int
  init(now: Date, variant: Int) {
    self.variant = variant
    due = Calendar.current.date(byAdding: .day, value: 1, to: now) ?? now
  }
  mutating func advance(at now: Date) {
    index += 1
    variant += 1
    if index < 4 {
      due = Calendar.current.date(byAdding: .day, value: [1, 3, 7, 14][index], to: now) ?? now
    }
  }
}

/// Only exercise identifiers and scheduling state are synced, never recordings or free answers.
struct AcademyRecord: Codable, Equatable {
  var solved = Set<Int>()
  var attempts = 0
  var mistakes = 0
  var retry: Int?
  var memory = Review()
}
