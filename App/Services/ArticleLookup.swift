import Foundation

enum ArticleLookup {
  static func description(_ card: Card, language: String) -> String {
    [card.word, card.plural, card.meaning(language)].compactMap { $0 }.joined(separator: " · ")
  }
}

#if os(iOS) && canImport(AppIntents)
  import AppIntents
  import CoreSpotlight
  import UniformTypeIdentifiers

  struct ArticleIntent: AppIntent {
    static var title: LocalizedStringResource = "Almanca artikel bul"
    static var openAppWhenRun: Bool = false
    @Parameter(title: "Almanca isim", requestValueDialog: "Hangi kelime?")
    var noun: String
    func perform() async throws -> some IntentResult & ProvidesDialog {
      let language = UserDefaults.standard.string(forKey: "translation") ?? "TR"
      let output: String
      if let card = Lexicon.suggest(noun, fuzzy: false), card.article != nil {
        output = ArticleLookup.description(card, language: language)
      } else {
        output = L("Yerel sözlükte bu ismi bulamadım.")
      }
      return .result(dialog: "\(output)")
    }
  }

  struct StudyShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
      AppShortcut(
        intent: ArticleIntent(),
        phrases: [
          "\(.applicationName) ile artikel bul", "Artikel mit \(.applicationName) suchen",
          "Look up an article with \(.applicationName)",
        ], shortTitle: "Artikel bul", systemImageName: "text.magnifyingglass")
    }
  }

  enum DictionaryIndex {
    // Only public entries. Never place personal notes, conversations or readings in Spotlight.
    static func update(language: String) async {
      guard CSSearchableIndex.isIndexingAvailable() else { return }
      let items = Lexicon.all.filter { $0.article != nil }.map { card -> CSSearchableItem in
        let info = CSSearchableItemAttributeSet(contentType: .text)
        info.title = card.word
        info.contentDescription = ArticleLookup.description(card, language: language)
        info.keywords = [card.bare, card.tr, card.en]
        let item = CSSearchableItem(
          uniqueIdentifier: "word/" + card.id, domainIdentifier: "de.mitkarte.articles",
          attributeSet: info)
        item.expirationDate = .distantFuture
        return item
      }
      try? await CSSearchableIndex.default().indexSearchableItems(items)
    }
  }
#endif
