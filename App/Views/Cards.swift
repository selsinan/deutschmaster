import SwiftUI
import Translation

struct Library: View {
  @EnvironmentObject var store: StudyStore
  @AppStorage("translation") private var lang = "TR"
  @State private var draft: Card?
  @State private var scan = false
  @State private var expandedID: String?
  @State private var query = ""
  @State private var filter = "Tümü"
  @State private var kind = "Tümü"
  @State private var level: Level?
  @State private var article: String?
  @State private var noteCard: Card?
  private var filtered: Bool { kind != "Tümü" || level != nil || article != nil }
  private var filters: some View {
    Menu {
      Picker("Kelime türü", selection: $kind) {
        ForEach(["Tümü", "İsim", "Fiil", "Diğer"], id: \.self) { Text(L($0)).tag($0) }
      }
      Picker("Artikel", selection: $article) {
        Text("Tümü").tag(String?.none)
        ForEach(["der", "die", "das"], id: \.self) { Text($0).tag(Optional($0)) }
      }
      Picker("Seviye", selection: $level) {
        Text("Tümü").tag(Level?.none)
        ForEach(Level.allCases, id: \.self) { Text($0.rawValue).tag(Optional($0)) }
      }
      Button("Filtreleri temizle") {
        kind = "Tümü"
        level = nil
        article = nil
      }
    } label: {
      Label(
        filtered
          ? [kind == "Tümü" ? nil : L(kind), article, level?.rawValue].compactMap { $0 }.joined(
            separator: " · ") : L("Filtreler"),
        systemImage: filtered
          ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
    }.onChange(of: article) { _, value in if value != nil { kind = "İsim" } }
  }
  private func move(_ card: Card, complete: Bool) {
    var book = store.book
    // A search may return a word above the current level. Keep it accessible.
    if !store.cards.contains(where: { $0.id == card.id }) { book.personal.append(card) }
    if complete { book.completeCard(card.id) } else { book.queueCard(card.id) }
    store.book = book
  }
  var visible: [Card] {
    let pool =
      query.isEmpty && filter != "Favoriler" ? store.cards : Lexicon.poolForSearch(store.cards)
    return pool.filter { card in
      if let level, card.level != level.rawValue { return false }
      if let article, card.article != article { return false }
      if kind != "Tümü" && card.libraryKind != kind { return false }
      let completed = store.book.learned.contains(card.id)
      let matches: Bool
      switch filter {
      case "Favoriler": matches = store.book.favorites?.contains(card.id) == true
      case "Tamamlananlar": matches = completed
      case "Tekrar": matches = !completed && store.book.repeatIDs?.contains(card.id) == true
      case "Kendi":
        matches = !completed && store.book.personal.contains(where: { $0.id == card.id })
      default: matches = !completed
      }
      return matches
        && (query.isEmpty || card.word.localizedCaseInsensitiveContains(query)
          || card.tr.localizedCaseInsensitiveContains(query)
          || card.en.localizedCaseInsensitiveContains(query)
          || card.de.localizedCaseInsensitiveContains(query))
    }
  }
  var body: some View {
    List {
      NavigationLink("Kelime listeleri") { WordListLibrary() }
      NavigationLink("Aktif tekrar") { RecallSession(daily: false) }
      NavigationLink("Eller serbest") { Commute() }
      Picker("Deste", selection: $filter) {
        ForEach(["Tümü", "Kendi", "Tekrar", "Tamamlananlar", "Favoriler"], id: \.self) {
          Text(L($0)).tag($0)
        }
      }.pickerStyle(.menu)
      filters
      if filter != "Tamamlananlar" && !store.book.learned.isEmpty {
        Button {
          query = ""
          filter = "Tamamlananlar"
        } label: {
          Label(
            L(
              "Tamamlananlar ({0})", store.cards.filter { store.book.learned.contains($0.id) }.count
            ),
            systemImage: "checkmark.circle")
        }.buttonStyle(.borderless)
      }
      Text("Sağa kaydırarak tamamla, sola kaydırarak tekrara al. Kart menüsünü de kullanabilirsin.")
        .font(.footnote).foregroundStyle(.secondary)
      if filter == "Tekrar" {
        NavigationLink("Tekrar destesini çalış") { RecallSession(daily: false, selectedOnly: true) }
          .disabled(store.book.repeatDeck(store.cards).isEmpty)
      }
      let rows = visible
      if rows.isEmpty { Text("Bu listede kart yok.").foregroundStyle(.secondary) }
      ForEach(rows) { card in cardRow(card) }
    }.studyList().navigationTitle("Kartlar").searchable(text: $query)
      .onChange(of: filter) { expandedID = nil }
      .onChange(of: query) { expandedID = nil }
      .onChange(of: kind) { _, value in if value != "İsim" { article = nil } }
      .sheet(item: $noteCard) { card in
        CardNote(card: card, owner: store.owner, key: (store.track?.key ?? "") + "/" + card.id)
      }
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
      .sheet(item: $draft) { card in
        CardEditor(draft: card, editing: store.book.personal.contains { $0.id == card.id })
      }
  }
  @ViewBuilder private func cardRow(_ card: Card) -> some View {
    let completed = store.book.learned.contains(card.id)
    let queued = store.book.repeatIDs?.contains(card.id) == true
    DisclosureGroup(
      isExpanded: Binding(
        get: { expandedID == card.id },
        set: { open in
          if open {
            expandedID = card.id
            if store.book.activity?[card.id]?.opened.map({ Calendar.current.isDateInToday($0) })
              != true
            {
              store.book.openCard(card.id)
            }
          } else if expandedID == card.id {
            expandedID = nil
          }
        }
      )
    ) {
      VStack(alignment: .leading, spacing: 12) {
        CardDetail(card: card, showsWord: false)
        Button {
          var ids = store.book.favorites ?? []
          if !ids.insert(card.id).inserted { ids.remove(card.id) }
          store.book.favorites = ids
        } label: {
          let saved = store.book.favorites?.contains(card.id) == true
          Label(
            saved ? L("Favorilerden çıkar") : L("Favorilere ekle"),
            systemImage: saved ? "star.fill" : "star")
        }.frame(minHeight: 44)
        Button {
          noteCard = card
        } label: {
          Label("Kişisel not", systemImage: "square.and.pencil")
        }.frame(minHeight: 44)
        if !store.book.personal.contains(where: { $0.id == card.id }) {
          Button("Desteme ekle") { store.save(card) }.frame(minHeight: 44)
        }
        Menu("Kart işlemleri") {
          Button("Düzenle") { draft = card }
          if !completed { Button("Tamamla") { move(card, complete: true) } }
          if queued {
            Button("Tekrar destesinden çıkar") { store.book.repeatIDs?.remove(card.id) }
          } else {
            Button(completed ? L("Desteye geri al") : L("Tekrara al")) {
              move(card, complete: false)
            }
          }
          ForEach(store.contacts) { contact in
            Button(L("{0} ile paylaş", store.displayName(contact))) {
              Task {
                do {
                  try await store.api.send(card, to: contact.id)
                  store.react(.playful, "Kart gönderildi.")
                } catch { store.react(.sleepy, error.localizedDescription) }
              }
            }
          }
        }.frame(minHeight: 44)
        if let link = Support.mail(card: card, language: lang) {
          Link("Kartta hata bildir", destination: link).font(.footnote).frame(minHeight: 44)
        }
      }.buttonStyle(.borderless).padding(.vertical, 8)
    } label: {
      VStack(alignment: .leading, spacing: 4) {
        HStack {
          Text(card.word).font(.headline)
          if store.book.favorites?.contains(card.id) == true {
            Image(systemName: "star.fill").foregroundStyle(.orange).accessibilityLabel("Favoriler")
          }
          Spacer()
          Text(card.level).font(.caption).foregroundStyle(.secondary)
        }
        if expandedID != card.id && !card.meaning(lang).isEmpty {
          Text(card.meaning(lang)).font(.subheadline).foregroundStyle(.secondary).lineLimit(2)
        }
        if queued {
          Label("Tekrar", systemImage: "arrow.clockwise").font(.caption.bold()).foregroundStyle(
            .indigo)
        }
      }.frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(Rectangle())
    }
    .swipeActions(edge: .leading) {
      if !completed {
        Button {
          move(card, complete: true)
        } label: {
          Label("Tamamla", systemImage: "checkmark.circle.fill")
        }.tint(.teal)
      }
    }
    .swipeActions(edge: .trailing) {
      Button {
        move(card, complete: false)
      } label: {
        Label(
          completed ? L("Desteye geri al") : L("Tekrara al"),
          systemImage: "arrow.counterclockwise")
      }.tint(.indigo)
    }
  }
}

struct CardEditor: View {
  @EnvironmentObject private var store: StudyStore
  @Environment(\.dismiss) private var dismiss
  @AppStorage("translation") private var language = "TR"
  @State private var input: String
  @State private var editedLanguages = Set<String>()
  @State private var translations = [String: String]()
  private var gloss: String { translations[language] ?? "" }
  @State private var example: String
  @State private var spelling: WordCheck.Result?
  @State private var generated: Card?
  @State private var approved: Card?
  @State private var busy = false
  @State private var issue = ""
  @State private var selectedLevel: Level?
  let original: Card
  @State private var review: ScanReview
  @State private var retry = 0
  private let scanned: String?
  private let editing: Bool

  private let stage: ((Card) -> Void)?
  init(draft: Card, editing: Bool = false, scanned: String? = nil, stage: ((Card) -> Void)? = nil) {
    self.stage = stage
    self.scanned = scanned
    self.editing = editing
    _review = State(initialValue: ScanReview(original: scanned ?? draft.word))
    original = draft
    _input = State(initialValue: draft.word)
    let simple = draft.usages.isEmpty
    _selectedLevel = State(initialValue: draft.assignedLevel)
    if (editing || !simple || draft.context != nil || draft.sentences != nil) && !draft.tr.isEmpty {
      _example = State(initialValue: "")
      _approved = State(initialValue: draft)
    } else {
      _translations = State(initialValue: ["TR": draft.tr, "EN": draft.en, "DE": draft.de])
      _example = State(initialValue: draft.example)
    }
  }
  private var clean: String { Lexicon.clean(input) }
  private var lookupResult: CardLookup {
    CardLookup(input, approved: approved, generated: generated,
      sourceExample: example.isEmpty ? nil : example)
  }
  private var ready: Card? { lookupResult.ready }

  private var duplicate: Bool {
    guard scanned == nil, let card = lookupResult.cardToSave(meaning: gloss, example: example),
      !editing || card.id != original.id
    else { return false }
    return store.book.personal.contains { $0.id == card.id }
  }

  private var savable: Card? {
    guard !duplicate else { return nil }
    guard var result = lookupResult.reviewedCard(review, meaning: gloss, example: example) else { return nil }
    if ready == nil {
      if let tr = translations["TR"], !tr.isEmpty { result.tr = tr }
      result.en = translations["EN"] ?? ""
      result.de = translations["DE"] ?? ""
    }
    return result
  }

  private func replaceWord(_ text: String, accepting card: Card? = nil) {
    input = text
    review.reset()
    selectedLevel = nil
    approved = card
    generated = nil
    editedLanguages = []
    translations = [:]
    example = ""
    spelling = nil
    issue = ""
    busy = false
  }

  private func reviewControls(_ word: String, level: Level) -> some View {
    VStack(alignment: .leading) {
      Toggle(
        L("Yazımı kontrol ettim · {0}", word),
        isOn: Binding(
          get: { review.confirmed == word },
          set: { on in
            if on { review.confirm(word) } else { review.reset() }
          }
        )
      ).tint(.indigo)
      Picker(
        "Kart seviyesi",
        selection: Binding(
          get: { selectedLevel ?? level }, set: { selectedLevel = $0 })
      ) {
        ForEach(Level.allCases, id: \.self) { Text($0.rawValue).tag($0) }
      }
    }
  }

  private var canTranslate: Bool {
    guard lookupResult.suggestion == nil, review.confirmed == nil else { return false }
    switch spelling {
    case .accepted?, .unavailable?, .lemma?: return true
    default: return false
    }
  }
  @ViewBuilder private var quickEntry: some View {
    if !ScanReview.valid(clean) {
      Text("En fazla 70 karakter kullan. Harf, boşluk, tire ve kesme işareti girebilirsin.").font(
        .footnote)
    } else {
      VStack(alignment: .leading, spacing: 10) {
        if gloss.isEmpty && !busy && spelling != nil {
          Text("Anlam bulunamadı. Kendin ekleyebilirsin.").font(.subheadline)
        }
        if #available(iOS 18.0, *), language != "DE", canTranslate, gloss.isEmpty, !busy {
          let word = clean
          let target = language
          LocalGloss(word: word, target: target) { result in
            guard word == clean, language == target, ready == nil, review.confirmed == nil,
              gloss.isEmpty
            else { return }
            if !editedLanguages.contains(target) { translations[target] = result }
          }.id(target + word)
        }
        TextField("Anlam (istediğin dilde)", text: Binding(get: { gloss }, set: { editedLanguages.insert(language); translations[language] = $0 }), axis: .vertical)
        TextField("Almanca örnek (isteğe bağlı)", text: $example, axis: .vertical)
        reviewControls(clean, level: store.track?.level ?? .A1)
      }.textFieldStyle(.roundedBorder)
      if let spelling {
        switch spelling {
        case .accepted:
          Label("Yazım denetlendi.", systemImage: "checkmark.circle").font(.footnote)
          ManualCard(word: clean) { card in
            replaceWord(card.word, accepting: card)
          }.id(clean)
        case .lemma(let base):
          Button(L("Mastar veya kök · ") + base) { replaceWord(base) }
        case .rejected(let proposed):
          if let proposed {
            Button(L("Bunu mu demek istedin? ") + proposed) { replaceWord(proposed) }
          } else {
            Text("Yazımı kontrol et.").foregroundStyle(.secondary)
          }
        case .unavailable:
          Text("Almanca yazım denetimi için Almanca klavyeyi eklemeyi dene.").font(.caption)
        }
      } else {
        Button("iPhone sözlüğünde denetle") { spelling = WordCheck.inspect(clean) }
      }
      if LumiAssistant.unavailable == nil && gloss.isEmpty && example.isEmpty && !issue.isEmpty {
        Button("Lumi ile doğrula ve örnekleri hazırla") { retry += 1 }.disabled(busy)
      }
    }
  }

  var body: some View {
    NavigationStack {
      Page {
        if let scanned {
          Label(L("Defterde okunan · {0}", scanned), systemImage: "doc.text.viewfinder")
          Text("El yazısı yanlış okunabilir. Önce yazımı düzelt, sonra kartın son halini onayla.")
            .font(.footnote)
        }
        TextField("Almanca kelime", text: Binding(get: { input }, set: { replaceWord($0) }))
          .autocorrectionDisabled()
          .textInputAutocapitalization(.never).textFieldStyle(.roundedBorder)
          .task(id: "\(retry):\(input)") {
            let word = clean
            guard ScanReview.valid(word) else { return }
            do { try await Task.sleep(for: .milliseconds(650)) } catch { return }
            guard !Task.isCancelled, clean == word else { return }
            if ready == nil && spelling == nil { spelling = WordCheck.inspect(word) }
            if ready == nil, lookupResult.suggestion == nil, review.confirmed == nil,
              LumiAssistant.unavailable != nil || !gloss.isEmpty
            {
              let match = await Task.detached { CardLookup.firstExample(word) }.value
              if !Task.isCancelled, clean == word, example.isEmpty, review.confirmed == nil,
                let match
              {
                example = match
              }
            }
            guard LumiAssistant.unavailable == nil, !editing || clean != original.word,
              generated == nil, editedLanguages.isEmpty,
              lookupResult.suggestion == nil, review.confirmed == nil,
              gloss.isEmpty, example.isEmpty || ready == nil
            else { return }
            if let card = ready,
              (!card.example.isEmpty || !card.usages.isEmpty) && !card.en.isEmpty
                && !card.de.isEmpty
            {
              return
            }
            await lookup()
          }
        Picker("Anlam dili", selection: $language) {
          ForEach(["TR", "EN", "DE"], id: \.self) { Text(verbatim: $0).tag($0) }
        }.pickerStyle(.segmented)
        if let suggestion = lookupResult.suggestion {
          Text("Bunu mu demek istedin?").font(.headline)
          Button(suggestion.word) {
            replaceWord(suggestion.word, accepting: suggestion)
          }.primaryAction()
          CardDetail(card: preview(suggestion)).panel()
        }
        if ready == nil && !clean.isEmpty { quickEntry }
        if duplicate {
          Text("Bu kelime kartlarında var. Değişiklik yapmak için Kartlar’dan düzenle.")
            .foregroundStyle(.secondary)
        }
        if busy { ProgressView("Kart bilgileri hazırlanıyor…") }
        if !issue.isEmpty { Text(issue).foregroundStyle(.red) }
        if let card = ready {
          if clean != card.word {
            Label(card.word, systemImage: "arrow.triangle.2.circlepath").font(.subheadline)
          }
          meaningField(card, language)
          DisclosureGroup("Diğer diller") {
            ForEach(["TR", "EN", "DE"].filter { $0 != language }, id: \.self) { meaningField(card, $0) }
          }
          CardDetail(card: preview(card)).panel()
          Group {
            reviewControls(
              card.word, level: Level(rawValue: card.level) ?? store.track?.level ?? .A1)
            if generated != nil {
              Text("Lumi’nin önerdiği bilgileri kontrol et. Seviye yaklaşık olabilir.").font(
                .caption)
            }
            if card.level.isEmpty {
              Text("Sözlükte seviye yok. Çalıştığın seviyeyi değiştirebilirsin.").font(.caption)
            }
            if let article = card.article, card.bare.hasSuffix("ung"), article == "die" {
              Text("Fiilden -ung ile türeyen isimlerin artikeli die olur.")
            }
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
              if let context = original.context, clean == original.word || original.id == card.id {
                card.context = context
              }
              if card.id == original.id && card.forms.isEmpty { card.forms = original.forms }
              if let selectedLevel { card.assignedLevel = selectedLevel }
              if let stage {
                stage(card)
                dismiss()
                return
              }
              if editing && card.id != original.id {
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
    if clean == original.word, let context = original.context { copy.context = context }
    if let selectedLevel { copy.assignedLevel = selectedLevel }
    return copy
  }
  private func meaningField(_ card: Card, _ code: String) -> some View {
    let path: WritableKeyPath<Card, String> = code == "TR" ? \.tr : code == "EN" ? \.en : \.de
    let title = code == "TR" ? L("Türkçe anlam") : code == "EN" ? L("İngilizce anlam") : L("Almanca açıklama")
    let field = meaning(card, path)
    return VStack(alignment: .leading) {
      Text(title).font(.caption)
      TextField(title, text: field, axis: .vertical).textFieldStyle(.roundedBorder)
      if #available(iOS 18.0, *), code != "DE", field.wrappedValue.isEmpty, !editedLanguages.contains(code), !busy {
        LocalGloss(word: card.word, target: code) { value in
          if let current = ready, current.id == card.id, !editedLanguages.contains(code),
            meaning(current, path).wrappedValue.isEmpty {
            meaning(current, path).wrappedValue = value
          }
        }.id(code + card.id)
      }
    }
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
        editedLanguages.insert(path == \.tr ? "TR" : path == \.en ? "EN" : "DE")
        generated = nil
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
  private func lookup() async {
    let source = clean
    busy = true
    issue = ""
    let prior = approved
    let priorExample = example
    defer { if !Task.isCancelled { busy = false } }
    do {
      var card = try await LumiAssistant.lookup(source, level: store.track?.level ?? .B2)
      if !Task.isCancelled, clean == source, review.confirmed == nil, prior == approved,
        gloss.isEmpty, editedLanguages.isEmpty, example == priorExample
      {
        if !priorExample.isEmpty {
          card.example = priorExample
          card.sentences = []
        }
        if case .rejected(let proposal) = WordCheck.inspect(card.word), ready == nil {
          spelling = .rejected(proposal)
          issue = L("Kelimenin yazımını doğrulayamadım.")
        } else {
          if let existing = ready {
            guard existing.id == card.id else { return }
            approved =
              CardLookup(source, approved: existing, generated: card)
              .ready
          }
          generated = card
        }
      }
    } catch {
      if !Task.isCancelled && clean == source && ready == nil && review.confirmed == nil {
        issue = error.localizedDescription
      }
    }
  }
}

/// Use installed language packs only. Typing a word must not start a download.
@available(iOS 18.0, *)
private struct LocalGloss: View {
  let word: String
  let target: String
  let apply: (String) -> Void
  var body: some View {
    let source = Locale.Language(identifier: "de")
    let language = Locale.Language(identifier: target.lowercased())
    Color.clear.frame(height: 0).translationTask(source: source, target: language) { session in
      guard case .installed = await LanguageAvailability().status(from: source, to: language),
        !Task.isCancelled, let text = try? await session.translate(word).targetText,
        !Task.isCancelled, !text.isEmpty, text.lowercased() != word.lowercased()
      else { return }
      await MainActor.run { apply(text) }
    }
  }
}

private struct CardNote: View {
  let card: Card
  let owner: String
  let key: String
  @State private var failed = false
  @Environment(\.dismiss) private var dismiss
  @State private var note = ""
  var body: some View {
    NavigationStack {
      Form {
        Section {
          TextField("Kişisel not", text: $note, axis: .vertical).lineLimit(4...12)
            .autocorrectionDisabled()
        } header: {
          Text(card.word)
        } footer: {
          Text("Yalnızca bu cihazda saklanır. Kartla paylaşılmaz.")
        }
      }.navigationTitle("Kişisel not")
        .onAppear {
          do { note = try LocalCardNotes.shared.read(owner)[key] ?? "" } catch { failed = true }
        }
        .alert("Not dosyasına erişilemedi.", isPresented: $failed) { Button("Tamam") {} }
        .toolbar {
          ToolbarItem(placement: .cancellationAction) { Button("Vazgeç") { dismiss() } }
          ToolbarItem(placement: .confirmationAction) {
            Button("Kaydet") {
              do {
                try LocalCardNotes.shared.save(note, owner: owner, key: key)
                dismiss()
              } catch { failed = true }
            }
          }
        }
    }
  }
}
