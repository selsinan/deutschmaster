import PDFKit
import SwiftUI
import UniformTypeIdentifiers

struct WordListLibrary: View {
  @EnvironmentObject private var store: StudyStore
  @State private var active: WordList?
  @State private var failed = Set<WordList>()
  @State private var picking = false
  @State private var unmatched = false
  @State private var finished = 0
  @State private var total = 0
  var body: some View {
    List {
      Section {
        Button("Tüm listeleri indir", systemImage: "arrow.down.circle") {
          run(WordList.allCases.map { ($0, nil) })
        }.disabled(active != nil)
        Button("Dosyalar’dan PDF seç", systemImage: "folder") { picking = true }.disabled(
          active != nil)
        if let active {
          ProgressView(value: Double(finished), total: Double(total)) {
            Text("\(min(total,finished + 1))/\(total) · \(active.title)")
          }
        }
        if unmatched { Text("PDF adını değiştirmeden seç.").foregroundStyle(.orange) }
      } footer: {
        Text(
          "Listeler bu cihazda saklanır. Kaynak dilindeki anlamı olan kartlar seviyene göre desteye katılır. Eksik anlamları kendin ekleyebilirsin."
        )
      }
      ForEach(["A1", "A2", "B1", "B2", "DTZ · A2–B1"], id: \.self) { section in
        Section(section) {
          ForEach(
            WordList.allCases.filter { ($0 == .dtz ? "DTZ · A2–B1" : $0.level.rawValue) == section }
          ) { source in
            if let entries = store.vocabulary.rows[source] {
              NavigationLink {
                WordListDetail(source: source, entries: entries)
              } label: {
                HStack {
                  Label(source.title, systemImage: "checkmark.circle.fill")
                  Spacer()
                  Text("\(source.language) · \(entries.count)").foregroundStyle(.secondary)
                }
              }
            } else {
              Button {
                run([(source, nil)])
              } label: {
                HStack {
                  Text(source.title)
                  Spacer()
                  Text(source.language).foregroundStyle(.secondary)
                  if active == source {
                    ProgressView()
                  } else {
                    Image(systemName: "arrow.down.circle")
                  }
                }
              }.disabled(active != nil)
            }
            if failed.contains(source) {
              Link("Aktarılamadı. Kaynak PDF’yi aç", destination: source.url).font(.footnote)
            }
          }
        }
      }
    }.navigationTitle("Kelime listeleri")
      .fileImporter(
        isPresented: $picking, allowedContentTypes: [.pdf], allowsMultipleSelection: true
      ) { result in
        guard case let .success(urls) = result else { return }
        let jobs = urls.compactMap { url -> (WordList, URL?)? in
          guard
            let source = WordList.allCases.first(where: {
              $0.url.lastPathComponent == url.lastPathComponent
            })
          else { return nil }
          return (source, url)
        }
        run(jobs)
        unmatched = jobs.count != urls.count
      }
  }

  private func run(_ jobs: [(WordList, URL?)]) {
    guard active == nil, let first = jobs.first else { return }
    total = jobs.count
    finished = 0
    active = first.0
    unmatched = false
    Task {
      defer { active = nil }
      for (source, file) in jobs {
        active = source
        failed.remove(source)
        do {
          if let file {
            try await Task.detached { try WordListFiles.shared.ingest(file, source: source) }.value
          } else {
            try await WordListFiles.shared.download(source)
          }
        } catch { failed.insert(source) }
        finished += 1
      }
      await store.loadVocabulary()
    }
  }
}

private struct WordListDetail: View {
  let source: WordList
  let entries: [WordEntry]
  @EnvironmentObject private var store: StudyStore
  @State private var query = ""
  @State private var draft: Card?
  var body: some View {
    List {
      NavigationLink("PDF") { VocabularyPDF(source: source) }
      ForEach(
        entries.indices.filter { i in
          query.isEmpty || entries[i].word.localizedCaseInsensitiveContains(query)
            || entries[i].gloss.localizedCaseInsensitiveContains(query)
        }, id: \.self
      ) { i in
        let entry = entries[i]
        HStack {
          Button {
            let personal = store.book.personal.first { $0.id == entry.word.lowercased() }
            draft =
              personal.map(CardLookup.fillingBlanks) ?? entry.card(source)
              ?? Card(
                word: entry.word, tr: "", forms: entry.forms,
                assignedLevel: source == .dtz ? store.track?.level : source.level)
          } label: {
            VStack(alignment: .leading, spacing: 4) {
              Text(entry.word).font(.headline)
              if !entry.forms.isEmpty { Text(entry.forms).font(.caption) }
              if !entry.gloss.isEmpty { Text(entry.gloss).foregroundStyle(.secondary) }
            }.frame(maxWidth: .infinity, alignment: .leading)
          }.buttonStyle(.plain)
          Button {
            store.say(entry.word)
          } label: {
            Image(systemName: "speaker.wave.2").frame(width: 44, height: 44)
          }
          .buttonStyle(.borderless).accessibilityLabel("Dinle")
        }
      }
    }.searchable(text: $query).navigationTitle(source.title)
      .sheet(item: $draft) { card in
        CardEditor(draft: card, editing: store.book.personal.contains { $0.id == card.id })
      }
  }
}

private struct VocabularyPDF: UIViewRepresentable {
  let source: WordList
  func makeUIView(context: Context) -> PDFView {
    let view = PDFView()
    view.document = PDFDocument(url: WordListFiles.shared.pdf(source))
    view.autoScales = true
    return view
  }
  func updateUIView(_ uiView: PDFView, context: Context) {}
}
