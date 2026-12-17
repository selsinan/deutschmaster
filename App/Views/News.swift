import SwiftUI

enum PublisherSite: String, Identifiable, CaseIterable {
  case easy = "Nachrichtenleicht"
  case daily = "Tagesschau"
  var id: String { rawValue }
  var url: URL? {
    URL(
      string: self == .daily
        ? "https://www.tagesschau.de/tagesschau_in_einfacher_sprache"
        : "https://www.nachrichtenleicht.de/")
  }
}

struct News: View {
  let track: Track
  @EnvironmentObject private var store: StudyStore
  @State private var text = ""
  @State private var summary = ""
  @State private var busy = false
  @State private var problem = ""
  @State private var editing = false
  @State private var revision = UUID()
  var body: some View {
    Page {
      RegionalNews(level: track.level)
      Text("Kolay Almanca kaynakları").font(.headline)
      ForEach(PublisherSite.allCases) { site in
        if let url = site.url {
          Link(destination: url) { Label(site.rawValue, systemImage: "arrow.up.right.square") }
        }
      }
      DisclosureGroup("Metin yapıştır veya düzenle", isExpanded: $editing) {
        TextField("Almanca haber", text: $text, axis: .vertical).lineLimit(4...12).textFieldStyle(
          .roundedBorder
        )
        .onChange(of: text) { _, _ in
          if editing {
            summary = ""
            revision = UUID()
          }
        }
        Button("Okumaya geç") { editing = false }
      }
      if !text.isEmpty && !editing {
        if let reason = LumiAssistant.unavailable {
          Text(L(reason)).font(.footnote)
        } else {
          Button(L("{0} düzeyinde özetle", track.level.rawValue)) { summarize() }.primaryAction()
            .disabled(busy)
          if busy { ProgressView() }
          if !problem.isEmpty { Text(problem) }
          if text.count > 4100 {
            Text("Uzun haberin ilk 4100 karakteri kullanılacak.").font(.footnote)
          }
        }
        if !summary.isEmpty {
          VStack(alignment: .leading, spacing: 12) {
            Label("Lumi · \(track.level.rawValue)", systemImage: "sparkles").font(.headline)
            StudyText(text: summary)
            Button("Özeti dinle") { store.say(summary) }
            Text("Yapay zekâ özeti hata içerebilir. Kaynakla karşılaştır.").font(.caption)
          }.panel()
        }
        NavigationLink("Bu haberi Lumi’ye sor") { AssistantView(track: track, context: text) }
        HStack {
          Button("Dinle", systemImage: "speaker.wave.2") { store.say(text) }
          Button("Durdur", systemImage: "stop") { store.stopSpeech() }
        }
        StudyText(text: text).id(revision).panel()
        Text("Almanca bir kelime seçip kartlarına ekleyebilirsin.").font(.footnote)
      }
    }.navigationTitle("Nachrichten")
      .onDisappear { store.stopSpeech() }
  }
  private func summarize() {
    let token = revision
    let content = String(text.prefix(4100))
    busy = true
    problem = ""
    Task {
      defer { busy = false }
      do {
        let response = try await LumiAssistant.respond(
          "Summarize this news article in German for CEFR \(track.level.rawValue). Keep names, dates, numbers and attribution accurate. Do not invent facts. Use at most 120 words. "
            + LumiAssistant.levelGuide(track.level), input: content)
        if token == revision { summary = response }
      } catch { problem = error.localizedDescription }
    }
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
      Text(
        context.isEmpty
          ? L("Almanca bir kelime, cümle veya sınav sorusu sor.")
          : L("Haber hakkında neyi merak ettin?"))
      if let reason = LumiAssistant.unavailable {
        Text(L(reason)).foregroundStyle(.secondary)
        NavigationLink("Çevrimdışı gramer kartları") { GrammarHome() }
      } else {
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
