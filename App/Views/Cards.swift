import SwiftUI

struct Library: View {
  @EnvironmentObject var store: StudyStore
  @AppStorage("translation") private var lang = "TR"
  @State private var draft: Card?
  @State private var query = ""
  @State private var filter = "Tümü"
  var visible: [Card] {
    store.cards.filter { card in
      (filter == "Tümü"
        || (filter == "Kendi"
          ? store.book.personal.contains(card) : store.book.learned.contains(card.id)))
        && (query.isEmpty || card.word.localizedCaseInsensitiveContains(query)
          || card.tr.localizedCaseInsensitiveContains(query))
    }
  }
  var body: some View {
    List {
      Picker("Anlam dili", selection: $lang) {
        ForEach(["TR", "EN", "DE"], id: \.self) { Text($0) }
      }.pickerStyle(.segmented)
      Picker("Deste", selection: $filter) {
        ForEach(["Tümü", "Kendi", "Öğrenilen"], id: \.self) { Text($0) }
      }.pickerStyle(.segmented)
      ForEach(visible) { card in
        VStack(alignment: .leading, spacing: 8) {
          HStack {
            Text(card.word).font(.title3.bold())
            Spacer()
            Button {
              store.say(card.word)
            } label: {
              Label("Dinle", systemImage: "speaker.wave.2.fill").labelStyle(.iconOnly)
            }
          }
          Text(card.meaning(lang))
          if !card.example.isEmpty { Text(card.example).foregroundStyle(.secondary) }
          Menu("Kart işlemleri") {
            Button("Düzenle") { draft = card }
            if store.book.learned.contains(card.id) {
              Button("Tekrara al") {
                store.book.learned.remove(card.id)
                store.book.reviews[card.id] = nil
              }
            }
            ForEach(store.contacts) { contact in
              Button("\(contact.nick) ile paylaş") {
                Task {
                  do {
                    try await store.api.send(card, to: contact.id)
                    store.react(.playful, "Kart gönderildi.")
                  } catch { store.react(.sleepy, error.localizedDescription) }
                }
              }
            }
          }
        }.buttonStyle(.borderless).padding(.vertical, 6)
      }
    }.navigationTitle("Kartlar").searchable(text: $query)
      .toolbar {
        Button {
          draft = Card(word: "", tr: "")
        } label: {
          Label("Kart ekle", systemImage: "plus")
        }
      }
      .sheet(item: $draft) { CardEditor(draft: $0) }
  }
}

struct CardEditor: View {
  @EnvironmentObject var store: StudyStore
  @Environment(\.dismiss) var dismiss
  @State var draft: Card
  let original: Card
  init(draft: Card) {
    original = draft
    _draft = State(initialValue: draft)
  }
  var body: some View {
    NavigationStack {
      Form {
        Section("Almanca") {
          TextField("Kelime veya söz öbeği", text: $draft.word).autocorrectionDisabled()
          if let suggestion = Lexicon.suggest(draft.word), suggestion != draft {
            Button("Öneriyi uygula · " + suggestion.word) {
              let context = original.tr.isEmpty ? original.example : ""
              draft = suggestion
              if !context.isEmpty { draft.example = context }
            }
          }
          Button("Dinle") { store.say(draft.word) }
        }
        Section("Anlam") {
          TextField("Türkçe", text: $draft.tr)
          TextField("English", text: $draft.en)
          TextField("Deutsch", text: $draft.de)
        }
        Section("Kullanım") {
          TextField("Örnek / bağlam", text: $draft.example, axis: .vertical)
          TextField("Çekim veya kullanım", text: $draft.forms)
        }
      }.navigationTitle("Kelime kartı").navigationBarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .cancellationAction) { Button("İptal") { dismiss() } }
          ToolbarItem(placement: .confirmationAction) {
            Button("Kaydet") {
              draft.word = Lexicon.clean(draft.word)
              if !original.tr.isEmpty && original.id != draft.id {
                store.book.personal.removeAll { $0.id == original.id }
              }
              store.save(draft)
              dismiss()
            }.disabled(
              Lexicon.clean(draft.word).isEmpty
                || draft.tr.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
          }
        }
    }
  }
}
