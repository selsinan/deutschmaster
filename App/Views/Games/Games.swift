import SwiftUI

private extension PracticeMode {
  var symbol: String {
    switch self {
    case .wheel: return "circle.hexagongrid.fill"
    case .deck: return "rectangle.stack.fill"
    case .prep: return "puzzlepiece.fill"
    case .writing: return "pencil.line"
    case .article: return "character.book.closed.fill"
    case .match: return "arrow.left.arrow.right"
    case .chunks: return "square.grid.3x3.fill"
    case .synonym: return "quote.bubble.fill"
    case .daily: return "calendar"
    case .errors: return "arrow.counterclockwise"
    }
  }
}

struct Games: View {
  let track: Track
  @EnvironmentObject private var store: StudyStore
  @EnvironmentObject private var duels: DuelSession
  var body: some View {
    List {
      NavigationLink {
        DuelLobby().id(store.owner)
      } label: {
        StudyMenuLabel(title: "Kelime düellosu", icon: "person.2.fill",
          detail: "Bir arkadaşınla sırayla kelime kur")
      }.badge(duels.pending(in: store))
      ForEach(PracticeMode.Category.allCases, id: \.self) { category in
        Section(LocalizedStringKey(category.rawValue)) {
          ForEach(category.games, id: \.self) { mode in
            NavigationLink {
              switch mode {
              case .wheel: Spinner()
              case .prep, .writing: Completion(writing: mode == .writing, job: track.job)
              default: Practice(mode: mode)
              }
            } label: {
              StudyMenuLabel(title: mode.rawValue, icon: mode.symbol, detail: mode.game?.hint)
            }
          }
        }
      }
    }.studyList().navigationTitle("Oyunlar")
      .task { if !store.contacts.isEmpty { await duels.run(store) } }
  }
}

struct Completion: View {
  @AppStorage("translation") private var language = "TR"
  let writing: Bool
  let job: Bool
  @State private var topic = 0
  @State private var values: [String: String] = [:]
  @State private var items: [GapExercise] = []
  @State private var checked = false
  @State private var hints = Set<String>()
  @EnvironmentObject var store: StudyStore
  var list: [Gap] {
    let options = writing ? Gap.letters : Gap.topics
    return job ? options : Array(options.dropFirst()) + Array(options.prefix(1))
  }
  var body: some View {
    ScrollViewReader { proxy in
      Page {
        Picker("Konu", selection: $topic) {
          ForEach(list.indices, id: \.self) { i in Text(topicTitle(list[i].title)).tag(i) }
        }.id("topic").onChange(of: topic) { _, _ in reset() }
        ForEach(items) { item in slot(item) }
        Button(checked ? L("Yeniden dene") : L("Metni kontrol et")) {
          if checked {
            reset()
          } else {
            checked = true
            for item in items {
              store.book.recordRule(
                item.id, correct: item.matches(values[item.id] ?? ""), variant: item.variant)
            }
            store.feedback(items.allSatisfy { $0.matches(values[$0.id] ?? "") })
          }
          proxy.scrollTo("topic", anchor: .top)
        }.primaryAction().disabled(items.isEmpty)
        if writing {
          Text("Her boşluğa önerilen kalıbı yaz. Başka geçerli ifadeler de olabilir.").font(
            .footnote)
        }
      }
    }.navigationTitle(L(writing ? PracticeMode.writing.rawValue : PracticeMode.prep.rawValue))
      .onAppear { if items.isEmpty { reset() } }
  }

  private func slot(_ item: GapExercise) -> some View {
    let value = values[item.id] ?? ""
    return VStack(alignment: .leading, spacing: 12) {
      Text(item.prompt.replacingOccurrences(of: "___", with: value.isEmpty ? "___" : "[\(value)]"))
        .font(.headline)
      if checked {
        let ok = item.matches(value)
        Label(
          item.prompt.replacingOccurrences(of: "___", with: item.answer),
          systemImage: ok ? "checkmark.circle.fill" : "xmark.circle.fill"
        )
        .foregroundStyle(ok ? Color.green : Color.red)
        if writing && item.alternative != item.answer {
          Text("Alternatif").font(.caption.bold())
          StudyText(text: item.prompt.replacingOccurrences(of: "___", with: item.alternative))
        }
        DisclosureGroup("Röntgeni aç") {
          XRay(rule: item.rule, variant: item.variant, input: item.prompt)
        }
      } else if writing {
        TextField(
          "Redemittel", text: Binding(get: { values[item.id] ?? "" }, set: { values[item.id] = $0 })
        ).textFieldStyle(.roundedBorder)
        Button(hints.contains(item.id) ? item.rule.explanation(language) : L("İpucu")) {
          hints.insert(item.id)
        }
      } else {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 62))]) {
          ForEach(Gap.pills, id: \.self) { p in
            Button(p) { values[item.id] = p }.buttonStyle(.bordered).tint(
              value == p ? Color.indigo : Color.secondary)
          }
        }
      }
    }.panel()
  }
  private func reset() {
    items = list[topic].draw(avoiding: items)
    values = [:]
    checked = false
    hints = []
  }
}
