import SwiftUI

struct LanguagePicker: View {
  @AppStorage("translation") private var lang = "TR"
  var body: some View {
    Picker("Uygulama dili", selection: $lang) {
      Text("Deutsch").tag("DE")
      Text("English").tag("EN")
      Text("Türkçe").tag("TR")
    }.pickerStyle(.segmented)
  }
}

struct CardDetail: View {
  let card: Card
  var showsWord = true
  @AppStorage("translation") private var lang = "TR"
  @EnvironmentObject private var store: StudyStore
  private var accent: Color {
    switch card.article {
    case "der": return .blue
    case "die": return .pink
    case "das": return .green
    default: return .indigo
    }
  }
  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        if let article = card.article {
          Text(article.uppercased()).font(.caption.bold()).padding(6).background(
            accent.opacity(0.18), in: Capsule())
        }
        Text(card.level.isEmpty ? store.track?.level.rawValue ?? "" : card.level).font(
          .caption.bold())
        Spacer()
        Button("0.82×") { store.say(card.word, slow: true) }.accessibilityLabel("Yavaş dinle")
        Button {
          store.say(card.word)
        } label: {
          Image(systemName: "speaker.wave.2.fill").frame(width: 44, height: 44)
        }.accessibilityLabel("Dinle")
      }
      if showsWord { Text(card.word).font(.title2.bold()).fixedSize(horizontal: false, vertical: true) }
      if let plural = card.pluralLabel {
        HStack {
          Text("PL").font(.caption.bold()).padding(5).background(
            .orange.opacity(0.2), in: Capsule())
          Text(plural)
        }
      } else if !card.forms.isEmpty {
        Text(card.forms).font(.subheadline)
      }
      if let pattern = card.pattern {
        Text(pattern).font(.subheadline.bold()).foregroundStyle(.indigo)
      }
      Text(card.meaning(lang)).font(.headline)
      if card.usages.isEmpty, !card.example.isEmpty { Text(card.example).italic() }
      ForEach(card.usages, id: \.de) { item in
        Divider()
        StudyText(text: item.de)
        if !item.translation(lang).isEmpty {
          Text("(\(item.translation(lang)))").font(.subheadline).foregroundStyle(.secondary)
        }
      }
      if let context = card.context, !context.isEmpty, !WordList.isPageReference(context) {
        if let idiom = ExpressionDeck.sourceIdiom(context, for: card) {
          Divider()
          Label("Cümledeki deyim", systemImage: "text.quote").font(.caption.bold()).foregroundStyle(.indigo)
          Text(verbatim: idiom.word).font(.headline)
          Text(verbatim: idiom.meaning(lang))
          Text(verbatim: context).font(.callout).foregroundStyle(.secondary)
        } else {
          DisclosureGroup("Kaynak cümle") { Text(context) }
        }
      }
    }.buttonStyle(.borderless)
  }
}

struct StudyText: View {
  let text: String
  var size: CGFloat? = nil
  var bold = false
  var exampleSource: String?
  @State private var draft: Card?
  var body: some View {
    Passage(text: text, size: size, bold: bold) { term in
      let source = exampleSource ?? text
      let sentence = CardLookup.sourceExample(source, word: term)
      draft = Card(word: term, tr: "", example: sentence ?? "", context: sentence ?? String(source.prefix(420)))
    }.sheet(item: $draft) { selection in
      CardEditor(draft: selection).presentationDetents([.medium, .large]).presentationDragIndicator(
        .visible)
    }
  }
}

extension View {
  func cardStack() -> some View {
    panel()
      .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(.indigo.opacity(0.13)))
      .background {
        ZStack {
          RoundedRectangle(cornerRadius: 22).fill(.indigo.opacity(0.26)).padding(.horizontal, 12)
            .offset(y: 13)
          RoundedRectangle(cornerRadius: 22).fill(Color(uiColor: .secondarySystemGroupedBackground))
            .overlay(RoundedRectangle(cornerRadius: 22).fill(.indigo.opacity(0.12)))
            .padding(.horizontal, 6).offset(y: 7)
        }.allowsHitTesting(false)
      }
      .shadow(color: .black.opacity(0.07), radius: 5, y: 3)
      .padding(.bottom, 15)
  }
}
