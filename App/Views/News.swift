import SwiftUI
import WebKit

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
  @State private var publisher: PublisherSite?
  @State private var source = ""
  @State private var title = ""
  @State private var text = ""
  @State private var summary = ""
  @State private var busy = false
  @State private var problem = ""
  @State private var editing = false
  @State private var revision = UUID()
  var body: some View {
    Page {
      Text("Günün haberlerinden birini açıp “Metni al”a dokun.").font(.callout)
      ForEach(PublisherSite.allCases) { site in
        Button {
          publisher = site
        } label: {
          HStack {
            Image(systemName: site == .daily ? "tv" : "newspaper")
            Text(site.rawValue).font(.headline)
            Spacer()
            Image(systemName: "arrow.up.right")
          }.panel()
        }
      }
      DisclosureGroup("Metin yapıştır veya düzenle", isExpanded: $editing) {
        TextField("Almanca haber", text: $text, axis: .vertical).lineLimit(4...12).textFieldStyle(
          .roundedBorder
        )
        .onChange(of: text) { _, _ in
          if editing {
            source = ""
            title = ""
            summary = ""
            revision = UUID()
          }
        }
        Button("Okumaya geç") { editing = false }
      }
      if !text.isEmpty && !editing {
        if let url = URL(string: source), url.scheme == "https" { Link(title, destination: url) }
        if let reason = LumiAssistant.unavailable {
          Text(reason).font(.footnote)
        } else {
          Button("\(track.level.rawValue) düzeyinde özetle") { summarize() }.primaryAction()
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
      .sheet(item: $publisher) { site in
        NewsBrowser(site: site) { heading, link, article in
          editing = false
          title = heading
          source = link
          text = article
          revision = UUID()
          summary = ""
          problem = ""
          publisher = nil
        }
      }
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

private struct NewsBrowser: View {
  let site: PublisherSite
  let receive: (String, String, String) -> Void
  @Environment(\.dismiss) private var dismiss
  @State private var web = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
  @State private var problem = ""
  var body: some View {
    NavigationStack {
      VStack {
        if !problem.isEmpty { Text(problem).font(.footnote).padding(.horizontal) }
        if let url = site.url { ArticlePage(web: web, url: url) }
        HStack {
          Button("Geri") { web.goBack() }
          Spacer()
          Button("Metni al") { extract() }.primaryAction()
        }.padding(.horizontal)
      }.navigationTitle(site.rawValue).navigationBarTitleDisplayMode(.inline)
        .toolbar { Button("Kapat") { dismiss() } }
    }
  }
  private func extract() {
    // Only the visible article or explicitly selected text is sent back to Swift.
    let script = """
      (() => {
        const area = document.querySelector("article") || document.querySelector("main");
        const selected = window.getSelection().toString().trim();
        const p = area ? [...area.querySelectorAll("p")].filter(el=>el.offsetWidth && !el.closest("nav,aside,footer")).map(el=>el.innerText.trim()).filter(s=>s.length>30) : [];
        return [document.title, location.href, (selected || p.join("\\n\\n")).slice(0,20000)];
      })()
      """
    web.evaluateJavaScript(script) { result, _ in
      guard let parts = result as? [String], parts.count == 3, parts[2].count > 30,
        let url = web.url, url.scheme == "https", url == URL(string: parts[1]), let host = url.host,
        ["tagesschau.de", "nachrichtenleicht.de"].contains(where: {
          host == $0 || host.hasSuffix("." + $0)
        })
      else {
        problem = "Haberi aç ve metni seç. Olmazsa kopyalayıp önceki ekrana yapıştır."
        return
      }
      receive(parts[0], parts[1], parts[2])
    }
  }
}
private struct ArticlePage: UIViewRepresentable {
  let web: WKWebView
  let url: URL
  func makeUIView(context: Context) -> WKWebView {
    web.load(URLRequest(url: url))
    return web
  }
  func updateUIView(_ uiView: WKWebView, context: Context) {}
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
          ? "Almanca bir kelime, cümle veya sınav sorusu sor." : "Haber hakkında neyi merak ettin?")
      if let reason = LumiAssistant.unavailable {
        Text(reason).foregroundStyle(.secondary)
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
