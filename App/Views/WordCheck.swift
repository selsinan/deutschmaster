import NaturalLanguage
import SwiftUI

/// The device dictionary is a spelling aid. It cannot infer an article reliably.
@MainActor
enum WordCheck {
  enum Result {
    case unavailable, rejected(String?), lemma(String), accepted
  }
  static func inspect(_ input: String) -> Result {
    guard !input.isEmpty, input.count <= 70, input.contains(where: \.isLetter),
      input.allSatisfy({ $0.isLetter || " -'’".contains($0) })
    else { return .rejected(nil) }
    guard let language = UITextChecker.availableLanguages.first(where: { $0.hasPrefix("de") })
    else { return .unavailable }
    let checker = UITextChecker()
    let range = checker.rangeOfMisspelledWord(
      in: input, range: NSRange(input.startIndex..., in: input), startingAt: 0, wrap: false,
      language: language)
    if range.location != NSNotFound {
      let guess = checker.guesses(forWordRange: range, in: input, language: language)?.first
      return .rejected(guess.map { (input as NSString).replacingCharacters(in: range, with: $0) })
    }
    if !input.contains(" ") {
      let tagger = NLTagger(tagSchemes: [.lemma])
      tagger.string = input
      tagger.setLanguage(.german, range: input.startIndex..<input.endIndex)
      if let base = tagger.tag(at: input.startIndex, unit: .word, scheme: .lemma).0?.rawValue,
        base.lowercased() != input.lowercased(), !base.isEmpty
      {
        return .lemma(base)
      }
    }
    return .accepted
  }
}

struct ManualCard: View {
  let word: String
  let accept: (Card) -> Void
  @State private var article = ""
  @State private var forms = ""
  @State private var fields = Array(repeating: "", count: 11)
  private let prompts = [
    "field.Türkisch", "field.Englisch", "field.Einfaches Deutsch", "Satz 1", "field.Türkisch 1",
    "field.Englisch 1",
    "field.Einfaches Deutsch 1", "Satz 2", "field.Türkisch 2", "field.Englisch 2",
    "field.Einfaches Deutsch 2",
  ]
  private var needsArticle: Bool { word.first?.isUppercase == true && !word.contains(" ") }
  private var complete: Bool {
    (!needsArticle || !article.isEmpty)
      && !forms.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && fields[3] != fields[7]
      && fields.allSatisfy { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
  }
  var body: some View {
    DisclosureGroup("Kendi örneklerimi yazacağım") {
      VStack(alignment: .leading, spacing: 10) {
        Text("Yazım denetlendi. Anlamı ve grameri sen kontrol et.").font(.caption)
        if needsArticle {
          Picker("Tanımlık", selection: $article) {
            ForEach(["", "der", "die", "das"], id: \.self) { value in
              Text(value.isEmpty ? "–" : value).tag(value)
            }
          }.pickerStyle(.segmented)
        }
        TextField("Genitiv · Plural / Präsens · Präteritum · Perfekt", text: $forms)
        ForEach(fields.indices, id: \.self) { i in
          TextField(L(prompts[i]), text: $fields[i], axis: .vertical)
        }
        Button("Önizle") {
          let examples = [3, 7].map {
            Usage(de: fields[$0], tr: fields[$0 + 1], en: fields[$0 + 2], easy: fields[$0 + 3])
          }
          accept(
            Card(
              word: needsArticle ? article + " " + word : word, tr: fields[0], en: fields[1],
              de: fields[2], example: fields[3], forms: forms, sentences: examples))
        }.disabled(!complete)
      }.textFieldStyle(.roundedBorder)
    }
  }
}
