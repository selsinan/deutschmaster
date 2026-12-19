import Foundation
import XCTest

@testable import StudyCore

final class UpdateTests: XCTestCase {
  func testGrammarDoesNotExitAfterAnAnswer() throws {
    let rules = GrammarRule.rules
    let selected = try XCTUnwrap(rules.last)
    var run = GrammarRun(start: selected.id, rules: rules)
    XCTAssertEqual(run.current?.id, selected.id)
    run.advance()
    XCTAssertEqual(run.index, 0)
    XCTAssertEqual(run.answer(selected.answer), true)
    XCTAssertNil(run.answer(selected.answer))
    XCTAssertEqual(run.current?.id, selected.id)
    run.advance()
    XCTAssertNil(run.response)
    XCTAssertEqual(run.current?.id, rules.first?.id)
    XCTAssertEqual(run.hits, 1)
    for _ in rules.dropFirst() {
      XCTAssertEqual(run.answer(""), false)
      run.advance()
    }
    XCTAssertNil(run.current)
    XCTAssertEqual(run.index, rules.count)
    XCTAssertEqual(run.hits, 1)
  }

  func testReviewQueueSurvivesSchedulingAndRemoval() throws {
    let rules = Array(GrammarRule.rules.prefix(2))
    var book = ProgressBook()
    let day = Date(timeIntervalSinceNow: -172800)
    for rule in rules { book.recordRule(rule.id, correct: false, variant: 1, now: day) }
    var run = GrammarRun(start: rules[0].id, rules: book.dueRules, reviews: book.rules)
    XCTAssertEqual(run.current?.variant, 2)
    XCTAssertEqual(run.answer(rules[0].answer), true)
    book.recordRule(rules[0].id, correct: true, variant: 2)
    XCTAssertEqual(book.dueRules.count, 1)
    run.advance()
    XCTAssertEqual(run.current?.id, rules[1].id)
    XCTAssertEqual(run.current?.variant, 2)
  }

  func testCityLookup() throws {
    XCTAssertThrowsError(try WeatherAPI.searchURL("  ", language: "TR"))
    let url = try WeatherAPI.searchURL("  Bad  Tölz \n", language: "DE")
    let query = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
    XCTAssertEqual(query.first { $0.name == "name" }?.value, "Bad Tölz")
    XCTAssertEqual(query.first { $0.name == "language" }?.value, "de")
    let data = Data(
      """
      {"results":[{"name":"Berlin","admin1":"Berlin","country":"Deutschland","latitude":52.5,"longitude":13.4},
      {"name":"Berlin","latitude":52.5,"longitude":13.4},{"name":"Berlin","country":"USA","latitude":41,"longitude":-72},
      {"name":"Invalid","latitude":101,"longitude":23}]}
      """.utf8)
    let matches = try WeatherAPI.places(data)
    XCTAssertEqual(matches.count, 2)
    XCTAssertEqual(matches[0].label, "Berlin, Deutschland")
    XCTAssertEqual(
      try JSONDecoder().decode(WeatherPlace.self, from: JSONEncoder().encode(matches[1])),
      matches[1])
    XCTAssertThrowsError(try WeatherAPI.places(Data("{}".utf8)))
  }

  func testWeatherSelectionSurvivesRelaunchAndCanBeDisabled() throws {
    let suite = "WeatherTests-" + UUID().uuidString
    let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
    defer { defaults.removePersistentDomain(forName: suite) }
    defaults.set("Berlin", forKey: "weather.city")
    let preferences = WeatherPreferences(defaults: defaults)
    XCTAssertEqual(preferences.city, "Berlin")
    XCTAssertNil(preferences.place)
    let selected = WeatherPlace(
      name: "Berlin", admin1: "Connecticut", country: "USA",
      latitude: 41.62, longitude: -72.75)
    preferences.save(selected)
    let reopened = WeatherPreferences(defaults: try XCTUnwrap(UserDefaults(suiteName: suite)))
    XCTAssertEqual(reopened.place, selected)
    reopened.save(nil)
    XCTAssertNil(preferences.place)
    XCTAssertTrue(preferences.city.isEmpty)
  }

  func testWeatherReading() throws {
    let reading = try WeatherAPI.reading(
      Data(#"{"current":{"temperature_2m":-1.6,"weather_code":71}}"#.utf8))
    XCTAssertEqual(reading.sky, .snow)
    XCTAssertEqual(reading.temperature, "-2 °C")
    XCTAssertThrowsError(try WeatherAPI.reading(Data(#"{"error":true}"#.utf8)))
  }

  func testNewsRegions() throws {
    XCTAssertEqual(GermanFeed.regions.count, 17)
    let url = try XCTUnwrap(GermanFeed.url(region: "Deutschland"))
    XCTAssertEqual(url.host, "news.google.com")
    XCTAssertEqual(url.lastPathComponent, "NATION")
    let regional = try XCTUnwrap(GermanFeed.url(region: "Baden-Württemberg"))
    XCTAssertTrue(regional.absoluteString.contains("Baden-W%C3%BCrttemberg"))
    XCTAssertNil(GermanFeed.url(region: "Invalid"))
    XCTAssertEqual(GermanFeed.region(for: nil), "Deutschland")
    XCTAssertEqual(
      GermanFeed.region(
        for: WeatherPlace(
          name: "Munich", admin1: "Bavaria", country: "Germany", latitude: 48.13, longitude: 11.58)
      ), "Bayern")
    XCTAssertEqual(
      GermanFeed.region(
        for: WeatherPlace(
          name: "Köln", admin1: "Kuzey Ren-Vestfalya", country: "Almanya", latitude: 50.94,
          longitude: 6.96)), "Nordrhein-Westfalen")
    XCTAssertEqual(
      GermanFeed.region(
        for: WeatherPlace(
          name: "Berlin", admin1: "Berlin", country: "Deutschland", latitude: 52.52,
          longitude: 13.40)), "Berlin")
    XCTAssertEqual(
      GermanFeed.region(
        for: WeatherPlace(
          name: "Berlin", admin1: "New Hampshire", country: "United States", latitude: 44.47,
          longitude: -71.18)), "Deutschland")
    XCTAssertEqual(
      GermanFeed.region(
        for: WeatherPlace(
          name: "Istanbul", admin1: "Istanbul", country: "Turkey", latitude: 41.01, longitude: 28.98
        )), "Deutschland")
  }

  func testNewsFeedDiscardsHTMLDuplicatesOldAndForeignLinks() throws {
    let now = Date(timeIntervalSince1970: 1_735_732_800)
    let item = """
      <item><title><![CDATA[Neue Bahn und Hoffnung in Berlin - Zeitung]]></title>
      <link>https://news.google.com/rss/articles/abc</link>
      <source url="https://example.org">Zeitung</source>
      <description>Ignored full text</description><pubDate>Wed, 01 Jan 2025 11:52:00 GMT</pubDate></item>
      """
    let wrong = item.replacingOccurrences(of: "news.google.com", with: "elsewhere.example")
    let old = item.replacingOccurrences(of: "Wed, 01 Jan 2025", with: "Mon, 30 Dec 2024")
    let items = try GermanFeed.parse(
      Data("<rss><channel>\(item)\(item)\(wrong)\(old)</channel></rss>".utf8), now: now)
    XCTAssertEqual(items.count, 1)
    XCTAssertEqual(items.first?.title, "Neue Bahn und Hoffnung in Berlin")
    XCTAssertEqual(items.first?.source, "Zeitung")
    let other = Headline(
      title: "Wetter", source: "Radio",
      url: try XCTUnwrap(URL(string: "https://example.org/weather")), date: now)
    let rows = items + [other]
    let summary = GermanFeed.summaries("1|Regen.\n0|Bahn in Berlin.\n3|Invalid", for: rows)
    XCTAssertEqual(summary[items[0].url], "Bahn in Berlin.")
    XCTAssertEqual(summary[other.url], "Regen.")
    XCTAssertTrue(GermanFeed.summaries("0|One\n0|Two\ninvalid", for: rows).isEmpty)
    XCTAssertFalse(items[0].title.contains("Ignored full text"))
    XCTAssertTrue(GermanFeed.studyCards(items).contains { $0.word == "die Hoffnung" })
    for source in [wrong, old, "<html></html>", "<!DOCTYPE rss><rss/>", "<rss>"] {
      XCTAssertThrowsError(try GermanFeed.parse(Data(source.utf8), now: now))
    }
  }

  func testLanguageCatalog() throws {
    let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
      .deletingLastPathComponent()
    struct Catalog: Decodable {
      struct Text: Decodable {
        struct Entry: Decodable {
          struct Unit: Decodable { let value: String }
          let stringUnit: Unit
        }
        let localizations: [String: Entry]
      }
      let strings: [String: Text]
    }
    let raw = try Data(contentsOf: root.appendingPathComponent("App/Localizable.xcstrings"))
    let catalogue = try JSONDecoder().decode(Catalog.self, from: raw).strings
    for (key, value) in catalogue {
      XCTAssertEqual(Set(value.localizations.keys), Set(["tr", "en", "de"]), key)
      for entry in value.localizations.values {
        XCTAssertFalse(entry.stringUnit.value.isEmpty, key)
        for i in 0...3 {
          XCTAssertEqual(key.contains("{\(i)}"), entry.stringUnit.value.contains("{\(i)}"), key)
        }
      }
    }
    for key in ["Uygulama dili", "Arka plan", "Gramer kartları", "Gündemi getir", "Şehir ara"]
      + Mission.all.flatMap(\.goals) + (DTBResult.writing + DTBResult.speaking).map(\.id)
    {
      XCTAssertNotNil(catalogue[key], key)
    }
    let navigation = ["Bugün", "Çalışma", "Röntgen", "Oyunlar", "Profil"]
    for locale in ["tr", "en", "de"] {
      let titles = navigation.compactMap { catalogue[$0]?.localizations[locale]?.stringUnit.value }
      XCTAssertEqual(Set(titles).count, navigation.count, locale)
    }
    for key in ["Kartlar", "Kalıp cümleler", "Günlük Almanca", "Günlük diyaloglar", "Nachrichten",
                "Deneme sınavları", "Tamamlandı", "Sınav çalışması", "Gemeinsam etwas planen",
                "Start Deutsch · A1"] + Skill.allCases.map(\.rawValue) + Skill.allCases.map(\.info) {
      XCTAssertNotNil(catalogue[key], key)
    }
    for group in PracticeMode.Category.allCases {
      XCTAssertNotNil(catalogue[group.rawValue])
      for mode in group.games {
        XCTAssertNotNil(catalogue[mode.rawValue], mode.rawValue)
        let hint = try XCTUnwrap(mode.game?.hint)
        XCTAssertNotNil(catalogue[hint], hint)
      }
    }
    let synonym = catalogue["Eş anlamlılar ve deyimler"]?.localizations
    XCTAssertEqual(synonym?["tr"]?.stringUnit.value, "Eş anlamlılar ve deyimler")
    XCTAssertEqual(synonym?["en"]?.stringUnit.value, "Synonyms and idioms")
    XCTAssertEqual(synonym?["de"]?.stringUnit.value, "Synonyme und Redewendungen")
    for exam in MockExam.allCases {
      for key in exam.groups.map(\.title) + exam.stages.map(\.title) {
        XCTAssertNotNil(catalogue[key], key)
      }
    }
    var keys =
      Mission.all.map(\.title) + (Gap.topics + Gap.letters).map(\.title)
      + ClozeText.texts.map(\.title)
      + Level.allCases.flatMap { ClozeText.workplace($0).map(\.title) }
    for level in Level.allCases {
      for exam in level.exams {
        let track = Track(level: level, exam: exam)
        keys += Lesson.course(track).map(\.title)
        keys += DailyCourse.subjects(track)
        XCTAssertNotNil(catalogue[ListeningFormat(track: track).instruction])
        keys += ListeningDialogue.course(track).map(\.title)
        keys += SpeakingTopic.list(for: track).flatMap { [$0.part, $0.title, $0.move.focus] }
      }
    }
    keys += ["Alltag", "Eine Bitte", "Termin"]
    for title in Set(keys) {
      XCTAssertEqual(
        catalogue["topic." + title]?.localizations["de"]?.stringUnit.value, title, title)
    }
    XCTAssertEqual(topicTitle("Unknown · 7"), "Unknown · 7")
    XCTAssertEqual(L("Test {1} {0}", "{1}", 5), "Test 5 {1}")
  }
}
