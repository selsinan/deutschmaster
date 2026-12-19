import Charts
import SwiftUI

struct ReviewHistory: View {
  @EnvironmentObject private var store: StudyStore
  @Environment(\.locale) private var locale
  @State private var days = 7
  @State private var selection: Double?
  var body: some View {
    let series = store.book.reviewWindow(days: days)
    VStack(alignment: .leading, spacing: 10) {
      Text("Günlük tekrar").font(.headline)
      Picker("Dönem", selection: $days) {
        Text("Son 7 gün").tag(7)
        Text("Son 30 gün").tag(30)
      }.pickerStyle(.segmented).onChange(of: days) { selection = nil }
      if let first = series.first(where: { $0.count != nil }) {
        let index = min(max(Int(selection?.rounded() ?? Double(series.count - 1)), 0), series.count - 1)
        let focus = series[index]
        let top = max(5, series.compactMap(\.count).max() ?? 0)
        let ticks = days == 7 ? Array(series.indices) : [0, 6, 12, 18, 24, 29]
        HStack {
          Text(focus.date, format: .dateTime.day().month(.wide))
          Spacer()
          if let count = focus.count {
            Text(L("{0} kart", count)).bold().monospacedDigit()
          } else {
            Text("Kayıt yok").foregroundStyle(.secondary)
          }
        }
        Chart(series.indices, id: \.self) { i in
          if let count = series[i].count {
            RectangleMark(
              xStart: .value(L("Gün"), Double(i) - 0.32),
              xEnd: .value(L("Gün"), Double(i) + 0.32),
              yStart: .value(L("Tekrar edilen kart"), 0),
              yEnd: .value(L("Tekrar edilen kart"), count)
            )
            .foregroundStyle(i == index ? Color.indigo : Color.teal)
            .cornerRadius(3)
            .accessibilityLabel(Text(series[i].date, format: .dateTime.day().month(.wide)))
          }
        }
        .chartXScale(domain: -0.5...(Double(series.count) - 0.5))
        .chartYScale(domain: 0...top)
        .chartXSelection(value: $selection)
        .chartXAxis {
          AxisMarks(values: ticks.map { Double($0) }) { value in
            if let x = value.as(Double.self), series.indices.contains(Int(x)) {
              AxisValueLabel { Text(series[Int(x)].date, format: .dateTime.day()) }
            }
          }
        }
        .chartYAxis { AxisMarks(values: .automatic(desiredCount: 4, roundLowerBound: true)) }
        .frame(height: 154)
        if first.date != series.first?.date {
          Text(
            L(
              "Günlük geçmiş {0} tarihinde başladı.",
              first.date.formatted(.dateTime.day().month().year().locale(locale)))
          )
          .font(.footnote).foregroundStyle(.secondary)
        }
      }
    }
  }
}

struct LumiPlan: View {
  let track: Track
  @EnvironmentObject private var store: StudyStore
  private var book: ProgressBook { store.book }
  @AppStorage("learningGoal") private var goal = "exam"

  var body: some View {
    let mistakes = book.reviewMistakes
    let rules = book.dueRules
    let remaining = book.countdown.flatMap { $0.visible ? $0.remaining(at: Date()) : nil }
    let mission = goal == "life" ? Mission.everyday.first { book.stamps?[$0.id] == nil } : nil
    let hasSuggestion = !mistakes.isEmpty || !rules.isEmpty || mission != nil || goal == "grammar"
      || book.needsActiveRecall || book.nextGoal == nil
    if hasSuggestion || (remaining ?? -1) >= 0 {
      VStack(alignment: .leading, spacing: 10) {
        if hasSuggestion {
          Label("Lumi’nin önerisi", systemImage: "sparkles").font(.headline)
          if !mistakes.isEmpty {
            Text(
              L("Önce bu kelimeleri hatırla · {0}",
                mistakes.map(\.word).sorted().prefix(3).joined(separator: ", ")))
            NavigationLink(L("Yanlışları tekrarla ({0})", mistakes.count)) {
              Practice(mode: .errors)
            }.buttonStyle(.bordered)
          }
          if let first = rules.first {
            NavigationLink(L("Gramer tekrarı ({0})", rules.count)) {
              RulePractice(session: GrammarRun(start: first.id, rules: rules, reviews: book.rules))
            }.buttonStyle(.bordered)
          } else if mistakes.isEmpty {
            if let mission {
              NavigationLink(L("Günün görevi · ") + topicTitle(mission.title)) {
                MissionView(mission: mission)
              }
            } else if goal == "grammar" {
              NavigationLink(L("Gramer kartları") + " · " + track.level.rawValue) {
                LevelRuleCards(level: track.level)
              }
            } else if book.needsActiveRecall {
              NavigationLink("Aktif tekrar") { RecallSession(daily: false) }
            } else if book.nextGoal == nil {
              NavigationLink("Deneme sınavları") { ExamShelf(track: track) }
            }
          }
        }
        if let remaining, remaining >= 0 {
          if hasSuggestion { Divider() }
          DisclosureGroup("Sınav planım") {
            ForEach(book.examPlan(remaining: remaining), id: \.offset) { day in
              HStack {
                Text(
                  Calendar.current.date(byAdding: .day, value: day.offset, to: Date()) ?? Date(),
                  format: .dateTime.day().month().weekday()
                ).font(.caption)
                Spacer()
                switch day.focus {
                case .light:
                  NavigationLink("Günün kartları") { RecallSession() }
                case .mock:
                  NavigationLink("Deneme sınavları") { ExamShelf(track: track) }
                case .mistakes:
                  NavigationLink("Tekrar") { Practice(mode: .errors) }
                case .skill(let skill): skillLink(skill)
                }
              }.frame(minHeight: 44)
            }
          }
        }
      }.panel()
    }
  }

  private func skillLink(_ skill: Skill) -> some View {
    NavigationLink {
      SkillDestination(skill: skill, track: track)
    } label: {
      Label(LocalizedStringKey(skill.rawValue), systemImage: skill.icon)
    }
  }
}
