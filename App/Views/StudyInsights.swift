import Charts
import SwiftUI

struct ReviewHistory: View {
  @EnvironmentObject private var store: StudyStore
  @Environment(\.locale) private var locale
  @State private var days = 7
  @State private var selection: Date?
  var body: some View {
    let series = store.book.history(days: days)
    VStack(alignment: .leading, spacing: 10) {
      Text("Günlük tekrar").font(.headline)
      Picker("Dönem", selection: $days) {
        Text("Son 7 gün").tag(7)
        Text("Son 30 gün").tag(30)
      }.pickerStyle(.segmented).onChange(of: days) { selection = nil }
      if let first = series.first, let last = series.last {
        let focus =
          series.first { Calendar.current.isDate($0.date, inSameDayAs: selection ?? last.date) }
          ?? last
        HStack {
          Text(focus.date, format: .dateTime.day().month(.wide))
          Spacer()
          Text(L("{0} kart", focus.count)).bold().monospacedDigit()
        }
        Chart(series, id: \.date) { item in
          BarMark(
            x: .value(L("Gün"), item.date, unit: .day),
            y: .value(L("Tekrar edilen kart"), item.count)
          )
          .foregroundStyle(item.date == focus.date ? Color.indigo : Color.teal)
          .cornerRadius(3)
        }.chartYScale(domain: 0...max(1, series.map(\.count).max() ?? 1))
          .chartXSelection(value: $selection)
          .chartYAxis { AxisMarks(values: .automatic(desiredCount: 4, roundLowerBound: true)) }
          .frame(height: 154)
        if series.count < days {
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
  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      Label("Lumi’nin önerisi", systemImage: "sparkles").font(.headline)
      let mistakes = book.reviewMistakes
      if !mistakes.isEmpty {
        Text(
          L(
            "Önce bu kelimeleri hatırla · {0}",
            mistakes.map(\.word).sorted().prefix(3).joined(separator: ", ")))
        NavigationLink(L("Yanlışları tekrarla ({0})", mistakes.count)) {
          Practice(mode: .errors)
        }
        .buttonStyle(.bordered)
      }
      let rules = book.dueRules
      if let first = rules.first {
        NavigationLink(L("Gramer tekrarı ({0})", rules.count)) {
          RulePractice(session: GrammarRun(start: first.id, rules: rules, reviews: book.rules))
        }.buttonStyle(.bordered)
      } else if mistakes.isEmpty {
        if book.attempts > 0 {
          Text(L("{0} doğru / {1} yanıt", book.hits, book.attempts)).font(.subheadline)
        }
        if book.attempts > 0 && Double(book.hits) / Double(book.attempts) < 0.75 {
          NavigationLink("Aktif tekrar") { RecallSession(daily: false) }
        } else if let skill = Skill.allCases.first(where: { !book.tasks.contains($0.rawValue) }) {
          skillLink(skill)
        } else {
          NavigationLink("Deneme sınavları") { ExamShelf(track: track) }
        }
      }
      if let countdown = book.countdown, countdown.visible,
        let remaining = countdown.remaining(at: Date()), remaining >= 0
      {
        Divider()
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

  private func skillLink(_ skill: Skill) -> some View {
    NavigationLink {
      switch skill {
      case .write: WritingStudio(track: track)
      case .speak: SpeakingStudio(track: track)
      default: TaskView(skill: skill, track: track)
      }
    } label: {
      Label(skill.rawValue, systemImage: skill.icon)
    }
  }
}
