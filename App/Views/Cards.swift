import SwiftUI

struct Library: View {
  @EnvironmentObject var store: StudyStore
  @AppStorage("translation") private var lang = "TR"
  @State private var draft: Card?
  @State private var scan = false
  @State private var query = ""
  @State private var filter = "Tümü"
  var visible: [Card] {
    let pool = query.isEmpty ? store.cards : Lexicon.poolForSearch(store.cards)
    return pool.filter { card in
      (filter == "Tümü"
        || (filter == "Kendi"
          ? store.book.personal.contains(where: { $0.id == card.id })
          : store.book.learned.contains(card.id)))
        && (query.isEmpty || card.word.localizedCaseInsensitiveContains(query)
          || card.tr.localizedCaseInsensitiveContains(query)
          || card.en.localizedCaseInsensitiveContains(query)
          || card.de.localizedCaseInsensitiveContains(query))
    }
  }
  var body: some View {
    List {
      LanguagePicker()
      NavigationLink("Kelime listeleri") { WordListLibrary() }
      NavigationLink("Aktif tekrar") { RecallSession(daily: false) }
      NavigationLink("Eller serbest") { Commute() }
      Picker("Deste", selection: $filter) {
        ForEach(["Tümü", "Kendi", "Öğrenilen"], id: \.self) { Text(L($0)).tag($0) }
      }.pickerStyle(.segmented)
      ForEach(visible) { card in
        VStack(alignment: .leading, spacing: 8) {
          CardDetail(card: card)
          if !store.book.personal.contains(where: { $0.id == card.id }) {
            Button("Desteme ekle") { store.save(card) }
          }
          if let link = Support.mail(card: card, language: lang) {
            Link("Kartta hata bildir", destination: link).font(.caption)
          }
          Menu("Kart işlemleri") {
            Button("Düzenle") { draft = card }
            if store.book.learned.contains(card.id) {
              Button("Tekrara al") {
                store.book.learned.remove(card.id)
                store.book.reviews[card.id] = nil
              }
            }
            ForEach(store.contacts) { contact in
              Button(L("{0} ile paylaş", contact.nick)) {
                Task {
                  do {
                    try await store.api.send(card, to: contact.id)
                    store.react(.playful, "Kart gönderildi.")
                  } catch { store.react(.sleepy, error.localizedDescription) }
                }
              }
            }
          }
        }.buttonStyle(.borderless).cardStack().listRowBackground(Color.clear).listRowSeparator(
          .hidden
        )
        .listRowInsets(EdgeInsets(top: 8, leading: 1, bottom: 8, trailing: 1))
      }
    }.studyList().navigationTitle("Kartlar").searchable(text: $query)
      .sheet(isPresented: $scan) { NotebookScanner() }
      .toolbar {
        Button {
          scan = true
        } label: {
          Label("Defterden ekle", systemImage: "text.viewfinder")
        }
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
  @EnvironmentObject private var store: StudyStore
  @Environment(\.dismiss) private var dismiss
  @State private var input: String
  @State private var gloss: String
  @State private var example: String
  @State private var spelling: WordCheck.Result?
  @State private var generated: Card?
  @State private var approved: Card?
  @State private var busy = false
  @State private var issue = ""
  @State private var selectedLevel: Level?
  let original: Card
  @State private var scanReview: ScanReview?

  private let stage: ((Card) -> Void)?
  init(draft: Card, scanned: String? = nil, stage: ((Card) -> Void)? = nil) {
    self.stage = stage
    _scanReview = State(initialValue: scanned.map { ScanReview(original: $0) })
    original = draft
    _input = State(initialValue: draft.word)
    let simple = draft.usages.isEmpty
    _gloss = State(initialValue: simple ? draft.tr : "")
    _example = State(initialValue: simple ? draft.example : "")
    _selectedLevel = State(initialValue: draft.assignedLevel)
    if (!simple || draft.context != nil || draft.sentences != nil) && !draft.tr.isEmpty {
      _approved = State(initialValue: draft)
    }
  }
  private var clean: String { Lexicon.clean(input) }
  private var lookupResult: CardLookup {
    CardLookup(input, approved: approved, generated: generated, vocabulary: store.vocabulary)
  }
  private var ready: Card? { lookupResult.ready }

  private var savable: Card? {
    guard let card = lookupResult.cardToSave(meaning: gloss, example: example),
      scanReview == nil || scanReview?.confirmed == card.word
    else { return nil }
    return card
  }

  private func reviewControls(_ word: String, level: Level) -> some View {
    VStack(alignment: .leading) {
      if scanReview != nil {
        Toggle(
          L("Yazımı kontrol ettim · {0}", word),
          isOn: Binding(
            get: { scanReview?.confirmed == word },
            set: { on in
              if on { scanReview?.confirm(word) } else { scanReview?.reset() }
            }
          )
        ).tint(.indigo)
      }
      Picker(
        "Kart seviyesi",
        selection: Binding(
          get: { selectedLevel ?? level }, set: { selectedLevel = $0 })
      ) {
        ForEach(Level.allCases, id: \.self) { Text($0.rawValue).tag($0) }
      }
    }
  }

  @ViewBuilder private var quickEntry: some View {
    if !ScanReview.valid(clean) {
      Text("En fazla 70 karakter kullan. Harf, boşluk, tire ve kesme işareti girebilirsin.").font(
        .footnote)
    } else {
      VStack(alignment: .leading, spacing: 10) {
        Text("Kaydetmek için bir anlam yaz.").font(.subheadline)
        TextField("Anlam (istediğin dilde)", text: $gloss, axis: .vertical)
        TextField("Almanca örnek (isteğe bağlı)", text: $example, axis: .vertical)
        reviewControls(clean, level: store.track?.level ?? .A1)
      }.textFieldStyle(.roundedBorder)
      if let spelling {
        switch spelling {
        case .accepted:
          Label("Yazım denetlendi.", systemImage: "checkmark.circle").font(.footnote)
          ManualCard(word: clean) { card in
            approved = card
            input = card.word
          }.id(clean)
        case .lemma(let base):
          Button(L("Mastar veya kök · ") + base) { input = base }
        case .rejected(let proposed):
          if let proposed {
            Button(L("Bunu mu demek istedin? ") + proposed) { input = proposed }
          } else {
            Text("Yazımı kontrol et.").foregroundStyle(.secondary)
          }
        case .unavailable:
          Text("Almanca yazım denetimi için Almanca klavyeyi eklemeyi dene.").font(.caption)
        }
      } else {
        Button("iPhone sözlüğünde denetle") { spelling = WordCheck.inspect(clean) }
      }
      if LumiAssistant.unavailable == nil && gloss.isEmpty && example.isEmpty {
        Button("Lumi ile doğrula ve örnekleri hazırla") { lookup() }.disabled(busy)
      }
    }
  }

  var body: some View {
    NavigationStack {
      Page {
        LanguagePicker()
        if let review = scanReview {
          Label(L("Defterde okunan · {0}", review.original), systemImage: "doc.text.viewfinder")
          Text("El yazısı yanlış okunabilir. Önce yazımı düzelt, sonra kartın son halini onayla.")
            .font(.footnote)
        }
        TextField("Almanca kelime", text: $input).autocorrectionDisabled()
          .textInputAutocapitalization(.never).textFieldStyle(.roundedBorder)
          .onChange(of: input) { _, _ in
            scanReview?.reset()
            if clean.isEmpty {
              selectedLevel = nil
              gloss = ""
              example = ""
              approved = nil
            }
            generated = nil
            spelling = nil
            issue = ""
          }
          .task(id: clean) {
            let word = clean
            guard ScanReview.valid(word), ready == nil else { return }
            do { try await Task.sleep(for: .milliseconds(500)) } catch { return }
            guard !Task.isCancelled, clean == word, spelling == nil, ready == nil else { return }
            spelling = WordCheck.inspect(word)
          }
        if let suggestion = lookupResult.suggestion {
          Text("Bunu mu demek istedin?").font(.headline)
          Button(suggestion.word) {
            approved = suggestion
            input = suggestion.word
          }.primaryAction()
          CardDetail(card: preview(suggestion)).panel()
        }
        if ready == nil && !clean.isEmpty { quickEntry }
        if busy { ProgressView() }
        if !issue.isEmpty { Text(issue).foregroundStyle(.red) }
        if let card = ready {
          if clean != card.word {
            Label(card.word, systemImage: "arrow.triangle.2.circlepath").font(.subheadline)
          }
          CardDetail(card: preview(card)).panel()
          Group {
            reviewControls(
              card.word, level: Level(rawValue: card.level) ?? store.track?.level ?? .A1)
            if card.level.isEmpty {
              Text("Sözlükte seviye yok. Çalıştığın seviyeyi değiştirebilirsin.").font(.caption)
            }
            if let article = card.article, card.bare.hasSuffix("ung"), article == "die" {
              Text("Fiilden -ung ile türeyen isimlerin artikeli die olur.")
            }
            TextField("Türkçe anlam", text: meaning(card, \.tr)).textFieldStyle(.roundedBorder)
            TextField("İngilizce anlam", text: meaning(card, \.en)).textFieldStyle(.roundedBorder)
            TextField("Almanca açıklama", text: meaning(card, \.de)).textFieldStyle(.roundedBorder)
          }
        }
      }.navigationTitle("Kelime kartı").navigationBarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .cancellationAction) { Button("İptal") { dismiss() } }
          ToolbarItem(placement: .confirmationAction) {
            Button(stage == nil ? L("Kaydet") : L("Onayla")) {
              guard var card = savable else {
                return
              }
              if let context = original.context { card.context = context }
              if card.id == original.id && card.forms.isEmpty { card.forms = original.forms }
              if let selectedLevel { card.assignedLevel = selectedLevel }
              if let stage {
                stage(card)
                dismiss()
                return
              }
              if !original.tr.isEmpty && card.id != original.id {
                store.book.personal.removeAll { $0.id == original.id }
              }
              store.save(card)
              dismiss()
            }.disabled(savable == nil)
          }
        }
    }
  }
  private func preview(_ card: Card) -> Card {
    var copy = card
    if let selectedLevel { copy.assignedLevel = selectedLevel }
    return copy
  }
  private func meaning(_ card: Card, _ path: WritableKeyPath<Card, String>) -> Binding<String> {
    Binding(
      get: {
        if path == \.tr && card.context?.hasPrefix(WordList.a21.title) == true && card.en == card.tr
        {
          return ""
        }
        return card[keyPath: path]
      },
      set: { text in
        var copy = approved?.word == card.word ? approved ?? card : card
        if copy.context?.hasPrefix(WordList.a21.title) == true {
          if path == \.en && copy.en == copy.tr { copy.tr = text }
          if path == \.tr && text.isEmpty {
            copy.tr = copy.en
            approved = copy
            return
          }
        }
        copy[keyPath: path] = text
        approved = copy
      })
  }
  private func lookup() {
    let source = clean
    busy = true
    Task {
      defer { busy = false }
      do {
        let card = try await LumiAssistant.lookup(source, level: store.track?.level ?? .B2)
        if clean == source && gloss.isEmpty && example.isEmpty {
          if case .rejected(let proposal) = WordCheck.inspect(card.word) {
            spelling = .rejected(proposal)
            issue = L("Kelimenin yazımını doğrulayamadım.")
          } else {
            generated = card
          }
        }
      } catch { if clean == source { issue = error.localizedDescription } }
    }
  }
}
