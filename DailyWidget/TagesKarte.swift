import AppIntents
import SwiftUI
import WidgetKit

private let dailyArticleKind = "MitKarteDailyArticle"

struct FlipArticle: AppIntent {
  static var title: LocalizedStringResource = "Kartı çevir"
  static var openAppWhenRun: Bool = false
  static var isDiscoverable: Bool = false
  @Parameter(title: "Gün") var day: Int
  init() {}
  init(day: Int) { self.day = day }
  func perform() async throws -> some IntentResult {
    let defaults = UserDefaults.standard
    defaults.set(defaults.integer(forKey: "shown") == day ? -1 : day, forKey: "shown")
    WidgetCenter.shared.reloadTimelines(ofKind: dailyArticleKind)
    return .result()
  }
}

struct DailyArticle: TimelineEntry {
  let date: Date
  let day: Int
  let card: Card
  let revealed: Bool
  let language: String?
  init(date: Date) {
    self.date = date
    let index = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 1
    day = index
    let words = Lexicon.all.filter { $0.article != nil && $0.bare.count <= 12 }
    let snapshot = DailySnapshot.read()
    language = snapshot?.language
    let selected = snapshot?.day == index ? words.first { $0.id == snapshot?.wordID } : nil
    card = selected ?? (words.isEmpty ? Card(word: "die Karte", tr: "kart") : words[index % words.count])
    revealed = UserDefaults.standard.integer(forKey: "shown") == index
  }
}

struct DailyArticleProvider: TimelineProvider {
  func placeholder(in context: Context) -> DailyArticle { DailyArticle(date: Date()) }
  func getSnapshot(in context: Context, completion: @escaping (DailyArticle) -> Void) {
    completion(placeholder(in: context))
  }
  func getTimeline(in context: Context, completion: @escaping (Timeline<DailyArticle>) -> Void) {
    let today = Date()
    let tomorrow =
      Calendar.current.dateInterval(of: .day, for: today)?.end ?? today.addingTimeInterval(86400)
    completion(
      Timeline(entries: [DailyArticle(date: today), DailyArticle(date: tomorrow)], policy: .atEnd))
  }
}

struct ArticleFace: View {
  let entry: DailyArticle
  @Environment(\.locale) private var locale
  @Environment(\.widgetFamily) private var family
  private var accent: Color {
    switch entry.card.article {
    case "der": return .blue
    case "die": return .pink
    default: return .green
    }
  }
  var body: some View {
    Button(intent: FlipArticle(day: entry.day)) {
      VStack(alignment: .leading, spacing: 4) {
        if family != .accessoryRectangular {
          Label("MitKarte", systemImage: "rectangle.stack").font(.caption.bold()).foregroundStyle(
            .secondary)
          Spacer(minLength: 0)
        }
        Text(entry.revealed ? entry.card.word : "___ " + entry.card.bare)
          .font(.headline).foregroundStyle(entry.revealed ? accent : Color.primary)
          .lineLimit(1).minimumScaleFactor(0.65)
        if entry.revealed {
          Text(entry.card.plural ?? "").font(.caption).lineLimit(1).minimumScaleFactor(0.7)
          Text(entry.card.meaning(entry.language ?? locale.language.languageCode?.identifier.uppercased() ?? "TR"))
            .font(.caption).lineLimit(1)
        } else {
          Label("der · die · das", systemImage: "arrow.triangle.2.circlepath").font(.caption)
        }
      }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
    }.buttonStyle(.plain).accessibilityHint("Kartı çevir")
      .containerBackground(for: .widget) { Color.indigo.opacity(0.09) }
  }
}

@main
struct TagesKarte: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: dailyArticleKind, provider: DailyArticleProvider()) { entry in
      ArticleFace(entry: entry)
    }
    .configurationDisplayName("Tages-Karte")
    .description("Her gün bir isim. Artikeli görmek için dokun.")
    .supportedFamilies([.accessoryRectangular, .systemSmall, .systemMedium])
  }
}
