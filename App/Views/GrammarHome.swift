import SwiftUI

struct XRay: View {
  let rule: GrammarRule
  let variant: Int
  var input: String? = nil
  @AppStorage("translation") private var language = "TR"
  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      let sentence = input ?? rule.sentence(variant)
      let parts = sentence.components(separatedBy: "___")
      let first = parts.first ?? ""
      let answer =
        first.isEmpty ? rule.answer.prefix(1).uppercased() + rule.answer.dropFirst() : rule.answer
      let tail = parts.last ?? ""
      let verb =
        ["B1_WEIL", "B1_DASS", "B2_OBWOHL", "B1_DAMIT", "B1_REL"].contains(rule.id)
        ? String(tail.split(separator: " ").last ?? "") : ""
      (Text(first) + Text(answer).bold().foregroundColor(.indigo)
        + Text(String(tail.dropLast(verb.count))) + Text(verb).bold().foregroundColor(.teal))
        .font(.title3).fixedSize(horizontal: false, vertical: true)
      if !verb.isEmpty {
        Label(rule.answer + "   →   " + verb, systemImage: "arrow.turn.down.right").bold()
      }
      Text(rule.explanation(language)).font(.callout)
    }
  }
}

struct GrammarHome: View {
  @EnvironmentObject var store: StudyStore
  var body: some View {
    List {
      LanguagePicker()
      NavigationLink("Sprachbausteine") { SprachTrainer() }
      Section("Hata defteri") {
        if store.book.rules?.isEmpty != false { Text("Yanlış yaptığın kurallar burada görünür.") }
        ForEach(GrammarRule.rules) { rule in
          if let item = store.book.rules?[rule.id] {
            NavigationLink {
              RulePractice(rule: rule, variant: item.variant)
            } label: {
              VStack(alignment: .leading) {
                Text(rule.sentence(item.variant))
                Text(item.due, style: .date).font(.caption)
              }
            }
          }
        }
        if !store.book.missed.isEmpty {
          NavigationLink("Kelime hataları") { Practice(mode: .errors) }
        }
      }
      Section("Gramer kartları") {
        ForEach(GrammarRule.rules) { rule in
          NavigationLink {
            RulePractice(rule: rule, variant: 0)
          } label: {
            Text(rule.sentence(0))
          }
        }
      }
    }.navigationTitle("Röntgen")
  }
}

struct RulePractice: View {
  @EnvironmentObject var store: StudyStore
  let rule: GrammarRule
  let variant: Int
  @State private var response: String?
  @State private var choices: [String] = []
  @Environment(\.dismiss) private var dismiss
  var body: some View {
    Page {
      Text(rule.sentence(variant)).font(.title2.bold())
      if let response {
        Text(response == rule.answer ? "Richtig!" : "Tekrar listene eklendi.")
        XRay(rule: rule, variant: variant).panel()
        Button("Devam") { dismiss() }.primaryAction()
      } else {
        ForEach(choices, id: \.self) { option in
          Button(option) { answer(option) }.buttonStyle(.bordered)
        }
        Button("Bilmiyorum, göster") { answer("") }
      }
    }.navigationTitle("Grammatik").onAppear {
      if choices.isEmpty { choices = rule.options.shuffled() }
    }
  }
  func answer(_ value: String) {
    response = value
    store.book.recordRule(rule.id, correct: value == rule.answer, variant: variant)
    store.feedback(value == rule.answer)
  }
}

struct SprachTrainer: View {
  @EnvironmentObject var store: StudyStore
  @State private var index = 0
  @State private var entries: [Int: String] = [:]
  @State private var checked = false
  @State private var options: [String: [String]] = [:]
  var item: ClozeText { ClozeText.texts[index] }
  var body: some View {
    Page {
      Picker("Konu", selection: $index) {
        ForEach(ClozeText.texts.indices, id: \.self) { i in Text(ClozeText.texts[i].title).tag(i) }
      }.onChange(of: index) { _, _ in reset() }
      Text(item.lines[0]).font(.headline)
      ForEach(item.ids.indices, id: \.self) { i in
        if let rule = GrammarRule.find(item.ids[i]) {
          VStack(alignment: .leading, spacing: 12) {
            let line = item.lines[i + 1]
            StudyText(
              text: line.replacingOccurrences(of: "___", with: "[\(entries[i] ?? String(i+1))]"))
            if checked {
              Label(
                rule.answer,
                systemImage: entries[i] == rule.answer
                  ? "checkmark.circle.fill" : "arrow.uturn.backward")
              DisclosureGroup("Röntgeni aç") { XRay(rule: rule, variant: index, input: line) }
            } else {
              LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))]) {
                ForEach(options[rule.id] ?? rule.options, id: \.self) { option in
                  Button(option) { entries[i] = option }.buttonStyle(.bordered).tint(
                    entries[i] == option ? Color.indigo : Color.secondary)
                }
              }
            }
          }.panel()
        }
      }
      Button(
        checked
          ? "Yeniden dene" : entries.count < item.ids.count ? "Cevapları göster" : "Kontrol et"
      ) {
        if checked {
          reset()
          return
        }
        checked = true
        var correct = true
        for i in item.ids.indices {
          let ok = entries[i] == GrammarRule.find(item.ids[i])?.answer
          store.book.recordRule(item.ids[i], correct: ok, variant: index)
          correct = correct && ok
        }
        store.feedback(correct)
      }.primaryAction()
    }.navigationTitle("Sprachbausteine")
      .onAppear { if options.isEmpty { reset() } }
  }
  func reset() {
    for id in item.ids { options[id] = GrammarRule.find(id)?.options.shuffled() }
    entries = [:]
    checked = false
  }
}
