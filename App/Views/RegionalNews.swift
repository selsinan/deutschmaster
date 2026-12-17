import SwiftUI

struct RegionalNews: View {
  let level: Level
  @AppStorage("news.region") private var region = "Deutschland"
  @EnvironmentObject private var store: StudyStore
  @State private var items: [Headline] = []
  @State private var busy = false
  @State private var failed = false
  @State private var summary = ""
  @State private var request: UUID?

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      Label("Son 24 saat", systemImage: "newspaper.fill").font(.title2.bold())
      Picker("Bölge", selection: $region) {
        ForEach(GermanFeed.regions, id: \.self) { name in
          Text(name == "Deutschland" ? L("Almanya geneli") : name).tag(name)
        }
      }.pickerStyle(.menu).onChange(of: region) { _, _ in
        store.stopSpeech()
        reset()
      }
      Text(
        "Google News’e yalnız seçtiğin bölgeyle istek gönderilir. Özet, haber başlıklarına dayanır."
      ).font(.footnote).foregroundStyle(.secondary)
      Button(items.isEmpty ? L("Gündemi getir") : L("Yenile")) {
        reset()
        request = UUID()
      }.primaryAction().disabled(busy)
      if busy { ProgressView() }
      if failed { Text("Güncel haberler alınamadı. Kaynağı açabilir veya yeniden deneyebilirsin.") }
      if !items.isEmpty {
        let digest =
          summary.isEmpty ? GermanFeed.overview(items, region: region, level: level) : summary
        Text(summary.isEmpty ? L("Konu özeti") : L("Başlıklardan özet") + " · " + level.rawValue)
          .font(.headline)
        StudyText(text: digest)
        if !summary.isEmpty {
          Text("Yapay zekâ özeti hata içerebilir. Kaynakla karşılaştır.").font(.caption)
        }
        HStack {
          Button("Özeti dinle") { store.say(digest) }
          Button("Durdur") { store.stopSpeech() }
        }
        Text("Sonuçlar başlıklarla sınırlı. Haberin tamamı için kaynağa dokun.").font(.caption)
        ForEach(items) { item in
          NewsLink(destination: item.url) {
            HStack {
              VStack(alignment: .leading) {
                Text(verbatim: item.source)
                let subjects = GermanFeed.subjects(item.title)
                if !subjects.isEmpty {
                  Text(verbatim: subjects.joined(separator: " · ")).font(.caption).foregroundStyle(
                    .secondary)
                }
              }
              Spacer()
              Text(item.date, style: .relative).font(.caption)
              Image(systemName: "arrow.up.right")
            }
          }
        }
      }
      if let url = GermanFeed.url(region: region, rss: false) {
        NewsLink(destination: url) { Text("Google News") }
      }
    }.panel()
      .task(id: request) {
        guard let token = request else { return }
        busy = true
        defer { if token == request { busy = false } }
        do {
          let rows = try await GermanFeed.load(region: region)
          guard token == request, !Task.isCancelled else { return }
          items = rows
          guard LumiAssistant.unavailable == nil else { return }
          let instructions =
            "Write a short German news overview at CEFR \(level.rawValue), based only on the headlines below. State that these are media reports. Paraphrase, keep uncertainties, do not invent facts or connect unrelated events. At most 65 words. "
            + LumiAssistant.levelGuide(level)
          let result = try? await LumiAssistant.respond(
            instructions, input: rows.map { $0.source + " — " + $0.title }.joined(separator: "\n"))
          if token == request && !Task.isCancelled { summary = result ?? "" }
        } catch { if token == request && !Task.isCancelled { failed = true } }
      }
      .onDisappear {
        store.stopSpeech()
        if busy {
          request = nil
          busy = false
        }
      }
  }
  func reset() {
    request = nil
    items = []
    summary = ""
    busy = false
    failed = false
  }
}
