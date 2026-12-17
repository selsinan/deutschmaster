import SwiftUI

enum Mode: String, CaseIterable {
  case wheel = "Glücksrad"
  case deck = "Fiil çekimleri"
  case prep = "Edatlar"
  case writing = "Schreiben"
  case article = "Artikel"
  case match = "Kelime & Anlam"
  case chunks = "Karışık hece"
  case synonym = "Synonyme & Deyimler"
  case daily = "Günlük tekrar"
  case errors = "Yanlışlar"
  var symbol: String {
    switch self {
    case .wheel: return "circle.hexagongrid.fill"
    case .deck: return "rectangle.stack.fill"
    case .prep: return "puzzlepiece.fill"
    case .writing: return "pencil.line"
    case .article: return "character.book.closed.fill"
    case .match: return "arrow.left.arrow.right"
    case .chunks: return "square.grid.3x3.fill"
    default: return "quote.bubble.fill"
    }
  }
}

struct Games: View {
  let track: Track
  var body: some View {
    Page {
      Text(track.name).font(.headline).foregroundStyle(.secondary)
      LazyVGrid(columns: [GridItem(.adaptive(minimum: 148), spacing: 14)], spacing: 14) {
        ForEach(Array(Mode.allCases.prefix(8)), id: \.self) { mode in
          NavigationLink {
            switch mode {
            case .wheel: Spinner()
            case .prep, .writing: Completion(writing: mode == .writing, job: track.job)
            default: Practice(mode: mode)
            }
          } label: {
            VStack(alignment: .leading, spacing: 20) {
              Image(systemName: mode.symbol).font(.title).foregroundStyle(.indigo)
              Text(LocalizedStringKey(mode.rawValue)).font(.headline).multilineTextAlignment(
                .leading
              ).fixedSize(
                horizontal: false, vertical: true)
            }.frame(minHeight: 110, alignment: .topLeading).panel()
          }.buttonStyle(.plain)
        }
      }
    }.navigationTitle("Oyunlar")
  }
}

struct Completion: View {
  @AppStorage("translation") private var language = "TR"
  let writing: Bool
  let job: Bool
  @State private var topic = 0
  @State private var values = ["", ""]
  @State private var checked = false
  @State private var hints = Set<Int>()
  @EnvironmentObject var store: StudyStore
  var list: [Gap] {
    let options = writing ? Gap.letters : Gap.topics
    return job ? options : Array(options.dropFirst()) + Array(options.prefix(1))
  }
  var gap: Gap { list[topic] }
  var body: some View {
    Page {
      Picker("Konu", selection: $topic) {
        ForEach(list.indices, id: \.self) { i in Text(list[i].title).tag(i) }
      }.onChange(of: topic) { _, _ in reset() }
      ForEach(gap.prompts.indices, id: \.self) { i in
        VStack(alignment: .leading, spacing: 12) {
          Text(
            "\(i+1). "
              + gap.prompts[i].replacingOccurrences(
                of: "___", with: values[i].isEmpty ? "___" : "[\(values[i])]")
          ).font(.headline)
          if checked {
            let ok = gap.matches(values[i], at: i)
            Label(
              gap.prompts[i].replacingOccurrences(of: "___", with: gap.answers[i]),
              systemImage: ok ? "checkmark.circle.fill" : "xmark.circle.fill"
            )
            .foregroundStyle(ok ? Color.green : Color.red)
            if writing && !ok {
              Text("Alternatif").font(.caption.bold())
              StudyText(
                text: gap.prompts[i].replacingOccurrences(of: "___", with: gap.alternatives[i]))
            }
            if let rule = gap.rule(at: i) {
              DisclosureGroup("Röntgeni aç") { XRay(rule: rule, variant: 0, input: gap.prompts[i]) }
            }
          } else if writing {
            TextField("Redemittel", text: $values[i]).textFieldStyle(.roundedBorder)
            Button(
              hints.contains(i)
                ? (gap.rule(at: i)?.explanation(language) ?? gap.tips[i]) : L("İpucu")
            ) { hints.insert(i) }
          } else {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 62))]) {
              ForEach(Gap.pills, id: \.self) { p in
                Button(p) { values[i] = p }.buttonStyle(.bordered).tint(
                  values[i] == p ? Color.indigo : Color.secondary)
              }
            }
          }
        }.panel()
      }
      Button(checked ? L("Yeniden dene") : L("Metni kontrol et")) {
        if checked {
          reset()
        } else {
          checked = true
          for i in values.indices {
            if let rule = gap.rule(at: i) {
              store.book.recordRule(rule.id, correct: gap.matches(values[i], at: i), variant: 0)
            }
          }
          store.feedback(values.indices.allSatisfy { gap.matches(values[$0], at: $0) })
        }
      }.primaryAction()
      if writing {
        Text("Her boşluk için iki örnek kalıp kabul edilir. Başka geçerli ifadeler de olabilir.")
          .font(.footnote)
      }
    }.navigationTitle(writing ? L("Schreiben") : L("Edatlar"))
  }
  func reset() {
    checked = false
    values = ["", ""]
    hints = []
  }
}
