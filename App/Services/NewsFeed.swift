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

  static func load(region: String) async throws -> [Headline] {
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
    return try parse(data, now: Date())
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

  // Keep the non-generative overview limited to observable headline topics.
  static func subjects(_ title: String) -> [String] {
    let topics = [
      ("Politik", ["bundestag", "regierung", "wahl", "kanzler", "minister", "partei"]),
      (
        "Wirtschaft", ["wirtschaft", "preise", "inflation", "arbeitsmarkt", "börse", "unternehmen"]
      ),
      ("Verkehr", ["verkehr", "bahn", "flughafen", "autobahn", "zugausfall"]),
      ("Wetter", ["wetter", "sturm", "hitze", "regen", "schnee"]),
      ("Bildung", ["schule", "schüler", "unterricht", "universität", "ausbildung"]),
      ("Gesundheit", ["krankenhaus", "gesundheit", "pflege", "klinik"]),
      ("Sport", ["sport", "fußball", "bundesliga", "meisterschaft"]),
    ]
    let lower = title.lowercased()
    return topics.compactMap { topic, words in words.contains(where: lower.contains) ? topic : nil }
  }

  static func overview(_ items: [Headline], region: String, level: Level) -> String {
    let count = items.count
    let reports = count == 1 ? "eine Meldung" : "\(count) Meldungen"
    let simple = level == .A1 || level == .A2
    let intro =
      simple
      ? "Nachrichten für \(region). Es gibt \(reports)."
      : "Der Überblick für \(region) umfasst \(reports) der letzten 24 Stunden."
    let topics = Dictionary(grouping: items.flatMap { subjects($0.title) }, by: { $0 })
    let sentences = topics.keys.sorted().prefix(3).map { topic -> String in
      let n = topics[topic]?.count ?? 0
      if simple {
        return n == 1
          ? "Eine Meldung ist zum Thema \(topic)." : "\(n) Meldungen sind zum Thema \(topic)."
      }
      return n == 1
        ? "Eine Schlagzeile bezieht sich auf das Thema \(topic)."
        : "\(n) Schlagzeilen beziehen sich auf das Thema \(topic)."
    }
    return ([intro] + sentences).joined(separator: " ")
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
