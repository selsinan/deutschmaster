import SwiftUI

struct RegionalNews: View {
  let track: Track
  @AppStorage("news.region") private var storedRegion = ""
  @EnvironmentObject private var store: StudyStore
  @EnvironmentObject private var weather: LocalWeather
  @State private var items: [Headline] = []
  @State private var busy = false
  @State private var failed = false
  @State private var summary = ""
  @State private var request: UUID?
  @State private var forceRefresh = false
  @State private var draft: Card?

  private var weatherRegion: String { GermanFeed.region(for: weather.place) }
  private var activeRegion: String {
    GermanFeed.regions.contains(storedRegion) ? storedRegion : weatherRegion
  }
  private var level: Level { track.level }

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      VStack(alignment: .leading, spacing: 12) {
        HStack {
          Label("Son 24 saat", systemImage: "newspaper.fill").font(.title2.bold())
          Spacer()
          Text(level.rawValue).font(.caption.bold()).padding(.horizontal, 9).padding(.vertical, 4)
            .background(.indigo.opacity(0.14), in: Capsule()).foregroundStyle(.indigo)
        }
        Picker("Bölge", selection: $storedRegion) {
          if weather.place != nil {
            Text(L("Şehrim · {0}", weatherRegion)).tag("")
          } else {
            Text("Otomatik · Almanya geneli").tag("")
          }
          ForEach(GermanFeed.regions, id: \.self) { name in
            Text(name == "Deutschland" ? L("Almanya geneli") : name).tag(name)
          }
        }.pickerStyle(.menu).onChange(of: activeRegion) { _, _ in
          store.stopSpeech()
          reset()
        }
        Text(
          "Özet yalnızca RSS başlıklarına dayanır. Haber metinleri saklanmaz."
        ).font(.footnote).foregroundStyle(.secondary)
        if weather.place == nil && storedRegion.isEmpty {
          Text("Hava durumunda şehir seçtiğinde bölgen otomatik ayarlanır.")
            .font(.caption).foregroundStyle(.secondary)
        }
        Button(items.isEmpty ? L("Gündemi getir") : L("Yenile")) {
          forceRefresh = !items.isEmpty
          reset()
          request = UUID()
        }.primaryAction().disabled(busy)
        if busy { ProgressView() }
        if failed {
          Text("Güncel haberler alınamadı. Kaynağı açabilir veya yeniden deneyebilirsin.")
            .foregroundStyle(.secondary)
        }
      }.panel()

      if !items.isEmpty {
        let digest =
          summary.isEmpty ? GermanFeed.overview(items, region: activeRegion, level: level) : summary
        VStack(alignment: .leading, spacing: 12) {
          Text(summary.isEmpty ? L("Konu özeti") : L("Başlıklardan özet") + " · " + level.rawValue)
            .font(.headline)
          StudyText(text: digest)
          Text("Almanca bir kelime seçip kartlarına ekleyebilirsin.").font(.caption)
            .foregroundStyle(.secondary)
          if !summary.isEmpty {
            Text("Yapay zekâ özeti hata içerebilir. Kaynakla karşılaştır.").font(.caption)
              .foregroundStyle(.secondary)
          }
          HStack(spacing: 12) {
            Button("Özeti dinle", systemImage: "speaker.wave.2") { store.say(digest) }
            Button("Durdur", systemImage: "stop") { store.stopSpeech() }
          }.buttonStyle(.bordered)
          if LumiAssistant.unavailable == nil {
            NavigationLink("Bu haberi Lumi’ye sor") { AssistantView(track: track, context: digest) }
          }
        }.panel()

        let words = GermanFeed.studyCards(items, vocabulary: store.vocabulary)
        if !words.isEmpty {
          VStack(alignment: .leading, spacing: 10) {
            Text("Bugünün kelimeleri").font(.headline)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 130))], spacing: 8) {
              ForEach(words) { card in
                Button {
                  draft = card
                } label: {
                  Text(verbatim: card.word).lineLimit(1).minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity, minHeight: 40)
                }.buttonStyle(.bordered).tint(.indigo)
              }
            }
          }.panel()
        }

        VStack(alignment: .leading, spacing: 12) {
          Text("Kaynaklar").font(.headline)
          Text("Sonuçlar başlıklarla sınırlı. Haberin tamamı için kaynağa dokun.").font(.caption)
            .foregroundStyle(.secondary)
          ForEach(items) { item in
            Link(destination: item.url) {
              HStack {
                VStack(alignment: .leading, spacing: 2) {
                  Text(verbatim: item.source).font(.subheadline.weight(.medium))
                  let subjects = GermanFeed.subjects(item.title)
                  if !subjects.isEmpty {
                    Text(verbatim: subjects.joined(separator: " · ")).font(.caption)
                      .foregroundStyle(.secondary)
                  }
                }
                Spacer()
                Text(item.date, style: .relative).font(.caption).foregroundStyle(.secondary)
                Image(systemName: "arrow.up.right").font(.caption).foregroundStyle(.secondary)
              }.frame(minHeight: 44)
            }
          }
        }.panel()
      }
    }
    .sheet(item: $draft) { CardEditor(draft: $0) }
    .task(id: request) {
      guard let token = request else { return }
      let region = activeRegion
      let bypass = forceRefresh
      forceRefresh = false
      busy = true
      defer { if token == request { busy = false } }
      do {
        let rows = try await GermanFeed.load(region: region, force: bypass)
        guard token == request, !Task.isCancelled else { return }
        items = rows
        guard LumiAssistant.unavailable == nil else { return }
        let instructions =
          "Write a single-page German news overview at CEFR \(level.rawValue), based only on the RSS headlines below. State clearly that these are media reports. Paraphrase completely in your own words without quoting headlines verbatim, keep uncertainties, do not invent facts or connect unrelated events. At most 90 words in 2 short paragraphs. "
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

  private func reset() {
    request = nil
    items = []
    summary = ""
    busy = false
    failed = false
  }
}
