import SwiftUI

struct News: View {
  let track: Track
  @EnvironmentObject private var store: StudyStore
  var body: some View {
    Page {
      RegionalNews(track: track)
    }.navigationTitle("Nachrichten")
      .onDisappear { store.stopSpeech() }
  }
}

struct AssistantView: View {
  let track: Track
  var context = ""
  @EnvironmentObject private var store: StudyStore
  @State private var question = ""
  @State private var output = ""
  @State private var errorText = ""
  @State private var busy = false
  var body: some View {
    Page {
      Lumi(mood: busy ? .curious : .happy).frame(width: 86, height: 86)
      if let reason = LumiAssistant.unavailable {
        OfflineLumi(level: track.level)
        Text(L(reason)).font(.footnote).foregroundStyle(.secondary)
      } else {
        Text(
          context.isEmpty
            ? L("Almanca bir kelime, cümle veya sınav sorusu sor.")
            : L("Haber hakkında neyi merak ettin?"))
        TextField("Örneğin, burada neden Dativ kullanıldı?", text: $question, axis: .vertical)
          .lineLimit(2...6).textFieldStyle(.roundedBorder)
        Button("Lumi’ye sor") { ask() }.primaryAction().disabled(
          busy || question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        if busy { ProgressView() }
        if !errorText.isEmpty { Text(errorText) }
        if !output.isEmpty {
          StudyText(text: output).panel()
          Button("Dinle") { store.say(output, language: store.explanationVoice) }
          Text("Cihaz içi model hata yapabilir.").font(.caption)
        }
      }
    }.navigationTitle("Lumi").onDisappear { store.stopSpeech() }
  }
  private func ask() {
    busy = true
    errorText = ""
    output = ""
    let lang = UserDefaults.standard.string(forKey: "translation") ?? "TR"
    let style = store.tone.instruction
    Task {
      defer { busy = false }
      do {
        output = try await LumiAssistant.respond(
          "You are a German tutor. Give a brief explanation in \(lang), with a German example for \(track.level.rawValue). \(style) When source material is provided, base news claims only on that material. If unknown, say so.",
          input: "Question: \(question.prefix(450))\nSource: \(context.prefix(3400))")
      } catch { errorText = error.localizedDescription }
    }
  }
}

private struct OfflineLumi: View {
  let level: Level
  @AppStorage("translation") private var language = "TR"
  @EnvironmentObject private var store: StudyStore
  @State private var input = ""
  @State private var result: LumiSearch?
  @FocusState private var editing: Bool

  var body: some View {
    Text("Çevrimdışı kelime ve gramer araması").font(.headline)
    HStack {
      TextField("Kelime veya konu yaz", text: Binding(get: { input }, set: { input = $0; result = nil }))
        .textFieldStyle(.roundedBorder).focused($editing)
        .submitLabel(.search).onSubmit { search(input) }
      Button("Ara", systemImage: "magnifyingglass") { search(input) }
        .labelStyle(.iconOnly).buttonStyle(.borderedProminent)
        .disabled(Lexicon.clean(input).isEmpty)
    }
    if let result {
      if let card = result.card { CardDetail(card: card).panel() }
      ForEach(result.topics) { topic in
        VStack(alignment: .leading, spacing: 12) {
          Text(verbatim: String(topic.id.prefix(2)) + " · " + topic.title).font(.headline)
          GrammarOverview(rule: topic.rule)
          XRay(showHint: false, rule: topic.rule, variant: 0)
          Button("Dinle", systemImage: "speaker.wave.2") { store.say(topic.exercises[0].sentence) }
        }.panel()
      }
      if result.card == nil && result.topics.isEmpty {
        Text("Eşleşme bulunamadı. Tek kelime veya konu adı dene.").foregroundStyle(.secondary)
      }
    }
    ViewThatFits(in: .horizontal) {
      HStack { suggestions }
      VStack(alignment: .leading) { suggestions }
    }.buttonStyle(.bordered)
    NavigationLink("Çevrimdışı gramer kartları") { GrammarHome() }
    NavigationLink("Kelime listeleri") { WordListLibrary() }
  }

  private var suggestions: some View {
    ForEach(["Unfall", "Dativ", "indem"], id: \.self) { example in
      Button(example) { search(example) }
    }
  }

  private func search(_ word: String) {
    editing = false
    input = word
    result = LumiSearch(word, level: level, language: language, personal: store.book.personal)
  }
}
