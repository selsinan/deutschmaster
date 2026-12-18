import Foundation

#if canImport(FoundationXML)
  import FoundationXML
#endif
#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

struct Headline: Identifiable, Equatable {
  let title, source: String
  let url: URL
  let date: Date
  var id: URL { url }
}

enum GermanFeed {
  static let regions = [
    "Deutschland", "Baden-Württemberg", "Bayern", "Berlin", "Brandenburg", "Bremen", "Hamburg",
    "Hessen", "Mecklenburg-Vorpommern", "Niedersachsen", "Nordrhein-Westfalen", "Rheinland-Pfalz",
    "Saarland", "Sachsen", "Sachsen-Anhalt", "Schleswig-Holstein", "Thüringen",
  ]

  private static let regionAliases: [String: String] = [
    "baden-württemberg": "Baden-Württemberg",
    "baden-wuerttemberg": "Baden-Württemberg",
    "baden-wurttemberg": "Baden-Württemberg",
    "bayern": "Bayern",
    "bavaria": "Bayern",
    "bavyera": "Bayern",
    "berlin": "Berlin",
    "brandenburg": "Brandenburg",
    "bremen": "Bremen",
    "hamburg": "Hamburg",
    "hessen": "Hessen",
    "hesse": "Hessen",
    "mecklenburg-vorpommern": "Mecklenburg-Vorpommern",
    "mecklenburg-western pomerania": "Mecklenburg-Vorpommern",
    "niedersachsen": "Niedersachsen",
    "lower saxony": "Niedersachsen",
    "aşağı saksonya": "Niedersachsen",
    "asagi saksonya": "Niedersachsen",
    "nordrhein-westfalen": "Nordrhein-Westfalen",
    "north rhine-westphalia": "Nordrhein-Westfalen",
    "kuzey ren-vestfalya": "Nordrhein-Westfalen",
    "rheinland-pfalz": "Rheinland-Pfalz",
    "rhineland-palatinate": "Rheinland-Pfalz",
    "renanya-palatina": "Rheinland-Pfalz",
    "saarland": "Saarland",
    "sachsen": "Sachsen",
    "saxony": "Sachsen",
    "saksonya": "Sachsen",
    "sachsen-anhalt": "Sachsen-Anhalt",
    "saxony-anhalt": "Sachsen-Anhalt",
    "saksonya-anhalt": "Sachsen-Anhalt",
    "schleswig-holstein": "Schleswig-Holstein",
    "thüringen": "Thüringen",
    "thueringen": "Thüringen",
    "thuringia": "Thüringen",
    "türingiya": "Thüringen",
  ]

  /// Maps a saved German weather city to its matching Bundesland; defaults to Deutschland.
  static func region(for place: WeatherPlace?) -> String {
    guard let place else { return "Deutschland" }
    if let country = place.country?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
      !country.isEmpty,
      !["deutschland", "germany", "almanya", "de"].contains(country)
    {
      return "Deutschland"
    }
    for candidate in [place.admin1, place.name].compactMap({ $0 }) {
      let key = candidate.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
      if let matched = regionAliases[key] { return matched }
    }
    return "Deutschland"
  }

  static func url(region: String, rss: Bool = true) -> URL? {
    guard regions.contains(region) else { return nil }
    var parts = URLComponents(string: "https://news.google.com")
    let local = region != "Deutschland"
    parts?.path =
      (rss ? "/rss" : "") + (local ? "/search" : rss ? "/headlines/section/topic/NATION" : "/")
    var items = [
      URLQueryItem(name: "hl", value: "de"), URLQueryItem(name: "gl", value: "DE"),
      URLQueryItem(name: "ceid", value: "DE:de"),
    ]
    if local { items.append(URLQueryItem(name: "q", value: "\"" + region + "\" when:1d")) }
    parts?.queryItems = items
    return parts?.url
  }

  private static let cache = FeedCache()

  /// Fetches RSS headlines with a short in-memory TTL (never written to disk or cloud).
  static func load(region: String, force: Bool = false) async throws -> [Headline] {
    if !force, let cached = await cache.read(region: region) { return cached }
    guard let url = url(region: region) else { throw URLError(.badURL) }
    let configuration = URLSessionConfiguration.ephemeral
    configuration.httpCookieStorage = nil
    configuration.timeoutIntervalForRequest = 12
    let session = URLSession(configuration: configuration)
    defer { session.finishTasksAndInvalidate() }
    let (data, response) = try await session.data(from: url)
    guard (response as? HTTPURLResponse)?.statusCode == 200, response.url?.host == "news.google.com"
    else { throw URLError(.badServerResponse) }
    try Task.checkCancellation()
    let rows = try parse(data, now: Date())
    await cache.store(rows, for: region)
    return rows
  }

  static func parse(_ data: Data, now: Date) throws -> [Headline] {
    guard data.count <= 3_000_000, let xml = String(data: data, encoding: .utf8),
      !xml.contains("<!DOCTYPE"), !xml.contains("<!ENTITY")
    else { throw URLError(.cannotParseResponse) }
    let delegate = FeedParser()
    let parser = XMLParser(data: data)
    parser.shouldResolveExternalEntities = false
    parser.delegate = delegate
    guard parser.parse() else { throw URLError(.cannotParseResponse) }
    var links = Set<URL>()
    var titles = Set<String>()
    let rows = delegate.items.filter {
      now.timeIntervalSince($0.date) >= -300 && now.timeIntervalSince($0.date) <= 86400
    }
    .sorted { $0.date > $1.date }.filter {
      links.insert($0.url).inserted && titles.insert($0.title.lowercased()).inserted
    }
    guard !rows.isEmpty else { throw URLError(.resourceUnavailable) }
    return Array(rows.prefix(6))
  }

  // Keep the non-generative overview limited to observable headline topics and factual attribution.
  static func subjects(_ title: String) -> [String] {
    let topics = [
      ("Politik", ["bundestag", "regierung", "wahl", "kanzler", "minister", "partei", "gesetz"]),
      (
        "Wirtschaft",
        ["wirtschaft", "preise", "inflation", "arbeitsmarkt", "börse", "unternehmen", "tarif"]
      ),
      ("Verkehr", ["verkehr", "bahn", "flughafen", "autobahn", "zugausfall", "streik", "bus"]),
      ("Wetter", ["wetter", "sturm", "hitze", "regen", "schnee", "unwetter", "frost"]),
      ("Bildung", ["schule", "schüler", "unterricht", "universität", "ausbildung", "kita"]),
      ("Gesundheit", ["krankenhaus", "gesundheit", "pflege", "klinik", "arzt", "medizin"]),
      ("Sport", ["sport", "fußball", "bundesliga", "meisterschaft", "spiel", "verein"]),
      ("Kultur", ["kultur", "museum", "theater", "konzert", "festival", "film"]),
    ]
    let lower = title.lowercased()
    return topics.compactMap { topic, words in words.contains(where: lower.contains) ? topic : nil }
  }

  /// Copyright-safe single-page German brief synthesized strictly from RSS metadata without reprinting publisher text.
  static func overview(_ items: [Headline], region: String, level: Level) -> String {
    let count = items.count
    let reports = count == 1 ? "eine Meldung" : "\(count) Meldungen"
    let simple = level == .A1 || level == .A2
    let intro =
      simple
      ? "Nachrichten für \(region). Heute gibt es \(reports) aus den letzten 24 Stunden."
      : "Der Tagesüberblick für \(region) fasst \(reports) aus den letzten 24 Stunden zusammen."
    let topics = Dictionary(grouping: items.flatMap { subjects($0.title) }, by: { $0 })
    let sentences = topics.keys.sorted().prefix(4).map { topic -> String in
      let n = topics[topic]?.count ?? 0
      if simple {
        return n == 1
          ? "Eine Meldung ist zum Thema \(topic)." : "\(n) Meldungen sind zum Thema \(topic)."
      }
      return n == 1
        ? "Laut Medienberichten betrifft eine Meldung das Thema \(topic)."
        : "Laut Medienberichten betreffen \(n) Meldungen das Thema \(topic)."
    }
    var seenSources = Set<String>()
    let sources = items.map(\.source).filter { seenSources.insert($0).inserted }.prefix(3)
    var paragraphs = [([intro] + sentences).joined(separator: " ")]
    if !sources.isEmpty {
      let list = sources.joined(separator: ", ")
      paragraphs.append(
        simple
          ? "Die Berichte kommen von \(list). Für den ganzen Text öffne bitte die Quelle."
          : "Die Meldungen stammen unter anderem von \(list). Für vollständige Hintergründe und Zitate findest du unten die direkten Links zu den Quellen."
      )
    }
    return paragraphs.joined(separator: "\n\n")
  }

  /// Extracts matching local dictionary cards from RSS headline tokens without copying publisher prose.
  static func studyCards(_ items: [Headline], vocabulary: WordCollection = WordCollection())
    -> [Card]
  {
    var seen = Set<String>()
    var found: [Card] = []
    for item in items {
      let tokens = item.title.split { !$0.isLetter && $0 != "-" }.map(String.init)
      for token in tokens where token.count >= 4 {
        guard let card = Lexicon.canonical(token) ?? vocabulary.lookup(token),
          seen.insert(card.id).inserted
        else { continue }
        found.append(card)
        if found.count == 6 { return found }
      }
    }
    return found
  }

}

private actor FeedCache {
  private var entries: [String: (fetched: Date, items: [Headline])] = [:]
  func read(region: String, ttl: TimeInterval = 900) -> [Headline]? {
    guard let entry = entries[region], Date().timeIntervalSince(entry.fetched) < ttl else {
      return nil
    }
    return entry.items
  }
  func store(_ items: [Headline], for region: String) {
    entries[region] = (Date(), items)
  }
}

private final class FeedParser: NSObject, XMLParserDelegate {
  private var fields: [String: String]?
  private var key: String?
  var items: [Headline] = []
  private let formatter: DateFormatter = {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "EEE, dd MMM yyyy HH:mm:ss zzz"
    return f
  }()
  func parser(
    _ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?,
    qualifiedName: String?, attributes: [String: String]
  ) {
    if elementName == "item" { fields = [:] }
    key = ["title", "source", "link", "pubDate"].contains(elementName) ? elementName : nil
  }
  func parser(_ parser: XMLParser, foundCharacters string: String) {
    if let key { fields?[key, default: ""] += string }
  }
  func parser(_ parser: XMLParser, foundCDATA data: Data) {
    self.parser(parser, foundCharacters: String(decoding: data, as: UTF8.self))
  }
  func parser(
    _ parser: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?
  ) {
    key = nil
    guard name == "item" else { return }
    defer { fields = nil }
    guard let fields, let raw = fields["title"],
      let source = fields["source"]?.trimmingCharacters(in: .whitespacesAndNewlines),
      !source.isEmpty, source.count <= 140,
      let link = fields["link"]?.trimmingCharacters(in: .whitespacesAndNewlines),
      let url = URL(string: link), url.scheme == "https", url.host == "news.google.com",
      url.user == nil,
      let date = formatter.date(
        from: fields["pubDate"]?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "")
    else { return }
    let suffix = " - " + source
    let clean = raw.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    let title = clean.hasSuffix(suffix) ? String(clean.dropLast(suffix.count)) : clean
    guard !title.isEmpty, title.count <= 450 else { return }
    items.append(Headline(title: title, source: source, url: url, date: date))
  }
}
