import SwiftUI

struct WordListLibrary: View {
  @AppStorage("translation") private var language = "TR"
  @EnvironmentObject private var store: StudyStore
  @State private var draft: Card?
  @State private var query = ""

  var body: some View {
    List {
      ForEach(Level.allCases, id: \.self) { level in
        let cards = Lexicon.all.filter {
          $0.level == level.rawValue && (query.isEmpty || $0.word.localizedCaseInsensitiveContains(query)
            || $0.meaning(language).localizedCaseInsensitiveContains(query))
        }
        if !cards.isEmpty {
          Section(level.rawValue) {
            ForEach(cards) { card in
              HStack {
                Button {
                  draft = store.book.personal.first { $0.id == card.id }.map(CardLookup.fillingBlanks) ?? card
                } label: {
                  VStack(alignment: .leading) {
                    Text(verbatim: card.word).font(.headline)
                    Text(verbatim: card.meaning(language)).foregroundStyle(.secondary)
                  }.frame(maxWidth: .infinity, alignment: .leading)
                }.buttonStyle(.plain)
                Button { store.say(card.word) } label: {
                  Image(systemName: "speaker.wave.2").frame(width: 44, height: 44)
                }.buttonStyle(.borderless).accessibilityLabel("Dinle")
              }
            }
          }
        }
      }
    }
    .sheet(item: $draft) { card in
      CardEditor(draft: card, editing: store.book.personal.contains { $0.id == card.id })
    }
    .searchable(text: $query)
    .studyList()
    .navigationTitle("Kelime listeleri")
  }
}
