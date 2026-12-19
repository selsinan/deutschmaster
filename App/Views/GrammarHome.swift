import SwiftUI

struct GrammarOverview: View {
  let rule: GrammarRule
  var showChapter = true
  @AppStorage("translation") private var language = "TR"
  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      Label(showChapter ? (rule.chapter?.title(language) ?? L("Konu özeti")) : L("Konu özeti"), systemImage: "book.closed").font(.subheadline.bold()).foregroundStyle(.indigo)
      Text(verbatim: rule.overview(language)).fixedSize(horizontal: false, vertical: true)
      if !rule.patternExample.isEmpty {
        Text(verbatim: rule.patternExample).font(.subheadline.bold()).foregroundStyle(.indigo)
      }
    }.frame(maxWidth: .infinity, alignment: .leading)
  }
}

struct XRay: View {
  var showHint = true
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
      if sentence == rule.sentence(0) {
        Text(verbatim: rule.plainExample(language)).foregroundStyle(.secondary)
      }
      if showHint {
        Text(rule.explanation(language)).font(.callout)
        if sentence == rule.sentence(0) { Text(verbatim: rule.patternExample).font(.subheadline.bold()) }
      }
    }
  }
}

struct GrammarHome: View {
  @State private var run: GrammarRun?
  @AppStorage("translation") private var language = "TR"
  @State private var chosen: Level?
  private var level: Level { chosen ?? store.track?.level ?? .A1 }
  @EnvironmentObject var store: StudyStore
  var body: some View {
    List {
      Picker("Seviye", selection: Binding(get: { level }, set: { chosen = $0 })) {
        ForEach(Level.allCases, id: \.self) { Text($0.rawValue).tag($0) }
      }
      NavigationLink {
        SprachTrainer()
      } label: {
        Label("Sprachbausteine", systemImage: "puzzlepiece.extension.fill")
      }
      if !ClozeText.workplace(level).isEmpty {
        NavigationLink {
          SprachTrainer(workLevel: level).id(level)
        } label: {
          Label(L("İş yerinde Almanca") + " · " + level.rawValue, systemImage: "briefcase")
        }
      }
      AcademyMap(level: level)
      Section("Hata defteri") {
        if store.book.rules?.isEmpty != false { Text("Yanlış yaptığın kurallar burada görünür.") }
        ForEach(GrammarRule.rules) { rule in
          if let item = store.book.rules?[rule.id] {
            Button {
              run = GrammarRun(
                start: rule.id, rules: GrammarRule.rules.filter { store.book.rules?[$0.id] != nil },
                reviews: store.book.rules)
            } label: {
              VStack(alignment: .leading) {
                Text(rule.sentence(item.variant))
                if let entry = store.book.academy?[rule.id], entry.mistakes > 0 {
                  Text(L("{0} hata", entry.mistakes)).font(.caption).foregroundStyle(.orange)
                }
                Text(item.due, style: .date).font(.caption)
              }
            }
          }
        }
        if !store.book.reviewMistakes.isEmpty {
          NavigationLink("Kelime hataları") { Practice(mode: .errors) }
        }
      }
      Section("Gramer kartları") {
        let cards = GrammarRule.cards(for: level)
        ForEach(cards) { rule in
          VStack(alignment: .leading, spacing: 10) {
            Button {
              run = GrammarRun(start: rule.id, rules: cards)
            } label: {
              Label(rule.sentence(0), systemImage: "play.circle.fill")
            }.buttonStyle(.borderless)
            DisclosureGroup("Kural") {
              GrammarOverview(rule: rule)
              XRay(showHint: false, rule: rule, variant: 0)
            }.font(.subheadline)
          }.padding(.vertical, 4)
        }
      }
    }.onChange(of: store.track) { _, _ in chosen = nil }.studyList().navigationTitle("Röntgen")
      .navigationDestination(item: $run) {
        RulePractice(session: $0)
      }
  }
}

struct RulePractice: View {
  @EnvironmentObject var store: StudyStore
  @State private var run: GrammarRun
  @State private var choices: [String] = []
  @Environment(\.dismiss) private var dismiss
  init(session: GrammarRun) { _run = State(initialValue: session) }
  var body: some View {
    Page {
      if let current = run.current, let rule = GrammarRule.find(current.id) {
        Text("\(run.index+1) / \(run.questions.count)").monospacedDigit()
        ProgressView(
          value: Double(run.index + (run.response == nil ? 0 : 1)),
          total: Double(run.questions.count))
        Text(rule.sentence(current.variant)).font(.title2.bold())
        if let response = run.response {
          Text(response == rule.answer ? L("Doğru") : L("Tekrar listene eklendi."))
          if !response.isEmpty && response != rule.answer {
            Text(L("Yanıtın · ") + response).strikethrough().foregroundStyle(.secondary)
          }
          XRay(rule: rule, variant: current.variant).panel()
          Button("Devam") {
            run.advance()
            shuffle()
          }.primaryAction()
        } else {
          ForEach(choices, id: \.self) { option in
            Button(option) { answer(option) }.buttonStyle(.bordered)
          }
          Button("Bilmiyorum, göster") { answer("") }
        }
      } else {
        Label("Tur tamamlandı", systemImage: "checkmark.seal.fill").font(.title2.bold())
        Text(L("Doğru") + " · \(run.hits) / \(run.questions.count)")
        Button("Kapat") { dismiss() }.primaryAction()
      }
    }.navigationTitle("Grammatik").onAppear { if choices.isEmpty { shuffle() } }
  }
  private func shuffle() {
    choices = run.current.flatMap { GrammarRule.find($0.id) }?.options.shuffled() ?? []
  }
  private func answer(_ value: String) {
    guard let current = run.current, let correct = run.answer(value) else { return }
    store.book.recordRule(current.id, correct: correct, variant: current.variant)
    store.feedback(correct)
  }
}

struct SprachTrainer: View {
  let texts: [ClozeText]
  let workLevel: Level?
  init(workLevel: Level? = nil) {
    self.workLevel = workLevel
    let selected = workLevel.map { ClozeText.workplace($0) } ?? []
    texts = selected.isEmpty ? ClozeText.texts : selected
  }
  @EnvironmentObject var store: StudyStore
  @State private var index = 0
  @State private var entries: [Int: String] = [:]
  @State private var checked = false
  @State private var options: [String: [String]] = [:]
  @Environment(\.dynamicTypeSize) private var typeSize
  var item: ClozeText { texts[index] }
  var body: some View {
    Page {
      Picker("Konu", selection: $index) {
        ForEach(texts.indices, id: \.self) { i in
          Text(topicTitle(texts[i].title)).tag(i)
        }
      }.onChange(of: index) { _, _ in reset() }
      ProgressView(value: Double(index + 1), total: Double(texts.count)) {
        Text(verbatim: "\(index + 1) / \(texts.count)").monospacedDigit()
      }
      Text(item.lines[0]).font(.headline)
      ForEach(item.ids.indices, id: \.self) { i in
        if let rule = GrammarRule.find(item.ids[i]) {
          VStack(alignment: .leading, spacing: 12) {
            let line = item.lines[i + 1]
            StudyText(
              text: line.replacingOccurrences(of: "___", with: "[\(entries[i] ?? String(i+1))]"),
              exampleSource: checked ? line.replacingOccurrences(of: "___", with: rule.answer) : nil)
            if checked {
              Label(
                rule.answer,
                systemImage: entries[i] == rule.answer
                  ? "checkmark.circle.fill" : "arrow.uturn.backward")
              if entries[i] != rule.answer {
                XRay(rule: rule, variant: index, input: line)
              } else {
                DisclosureGroup("Röntgeni aç") { XRay(rule: rule, variant: index, input: line) }
              }
            } else {
              LazyVGrid(columns: [typeSize.isAccessibilitySize ? GridItem(.flexible()) : GridItem(.adaptive(minimum: 90))]) {
                ForEach(options[rule.id] ?? rule.options, id: \.self) { option in
                  let selected = entries[i] == option
                  Button {
                    entries[i] = option
                  } label: {
                    Text(option).bold(selected).fixedSize(horizontal: false, vertical: true)
                      .frame(maxWidth: .infinity, minHeight: 44)
                      .foregroundStyle(selected ? Color.white : Color.primary)
                      .background(selected ? Color.indigo : Color.secondary.opacity(0.12),
                        in: RoundedRectangle(cornerRadius: 12))
                      .contentShape(Rectangle())
                  }.buttonStyle(.plain).accessibilityAddTraits(selected ? .isSelected : [])
                }
              }
            }
          }.panel()
        }
      }
      Button(
        checked
          ? L("Sonraki")
          : entries.count < item.ids.count ? L("Cevapları göster") : L("Kontrol et")
      ) {
        if checked {
          index = (index + 1) % texts.count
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
    }.navigationTitle(workLevel == nil ? L("Sprachbausteine") : L("İş yerinde Almanca"))
      .onAppear { if options.isEmpty { reset() } }
  }
  func reset() {
    for id in item.ids { options[id] = GrammarRule.find(id)?.options.shuffled() }
    entries = [:]
    checked = false
  }
}

struct LevelRuleCards: View {
  let level: Level
  @AppStorage("translation") private var language = "TR"
  var body: some View {
    List {
      ForEach(GrammarRule.cards(for: level)) { rule in
        VStack(alignment: .leading, spacing: 12) {
          Text(verbatim: rule.focus).font(.title3.bold()).foregroundStyle(.indigo)
          GrammarOverview(rule: rule)
          XRay(showHint: false, rule: rule, variant: 0)
          ForEach(Array(rule.examplePrompts.dropFirst().prefix(1)), id: \.self) { prompt in
            sample(prompt, rule)
          }
          if rule.examplePrompts.count > 2 {
            DisclosureGroup("Diğer örnekler") {
              ForEach(Array(rule.examplePrompts.dropFirst(2)), id: \.self) { prompt in
                sample(prompt, rule).padding(.vertical, 4)
              }
            }
          }
          NavigationLink {
            RulePractice(session: GrammarRun(start: rule.id, rules: [rule]))
          } label: {
            Label("Kuralı uygula", systemImage: "play.circle.fill")
          }
          .buttonStyle(.bordered)
        }.padding(.vertical, 8)
      }
    }.studyList().navigationTitle(L("Gramer kartları") + " · " + level.rawValue)
  }
  private func sample(_ prompt: String, _ rule: GrammarRule) -> some View {
    let parts = prompt.components(separatedBy: "___")
    let first = parts.first ?? ""
    let answer =
      first.isEmpty ? rule.answer.prefix(1).uppercased() + rule.answer.dropFirst() : rule.answer
    return
      (Text(verbatim: first) + Text(verbatim: answer).bold().foregroundColor(.indigo)
      + Text(verbatim: parts.last ?? ""))
      .frame(maxWidth: .infinity, alignment: .leading)
  }
}
