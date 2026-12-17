import Foundation

#if canImport(FoundationNetworking)
  import FoundationNetworking
#endif

enum SkyCondition: String {
  case sun = "sun.max.fill"
  case snow = "snowflake"
  case rain = "cloud.rain.fill"
  case cloud = "cloud.fill"
  init(code: Int) {
    switch code {
    case 0, 1: self = .sun
    case 71...77, 85, 86: self = .snow
    case 51...69, 80...82, 95...99: self = .rain
    default: self = .cloud
    }
  }
}

struct WeatherPlace: Codable, Identifiable, Equatable {
  let name: String
  let admin1, country: String?
  let latitude, longitude: Double
  var id: String { "\(latitude),\(longitude)" }
  var label: String {
    var seen = Set<String>()
    return [name, admin1, country].compactMap { $0 }.filter {
      !$0.isEmpty && seen.insert($0).inserted
    }.joined(separator: ", ")
  }
  var valid: Bool {
    !name.isEmpty && (-90...90).contains(latitude) && (-180...180).contains(longitude)
  }
}

struct WeatherPreferences {
  let defaults: UserDefaults

  // Keep the old city name until we resolve it to a specific place.
  var city: String { defaults.string(forKey: "weather.city") ?? "" }
  var place: WeatherPlace? {
    guard let data = defaults.data(forKey: "weather.place"),
      let saved = try? JSONDecoder().decode(WeatherPlace.self, from: data),
      saved.valid
    else { return nil }
    return saved
  }
  func save(_ value: WeatherPlace?) {
    guard let value else {
      defaults.removeObject(forKey: "weather.place")
      defaults.removeObject(forKey: "weather.city")
      return
    }
    guard value.valid, let data = try? JSONEncoder().encode(value) else { return }
    defaults.set(value.name, forKey: "weather.city")
    defaults.set(data, forKey: "weather.place")
  }
}

struct WeatherReading: Decodable {
  let temperature_2m: Double
  let weather_code: Int
  var sky: SkyCondition { SkyCondition(code: weather_code) }
  var temperature: String { "\(Int(temperature_2m.rounded())) °C" }
}

enum WeatherAPI {
  static func searchURL(_ query: String, language: String) throws -> URL {
    let name = query.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    guard name.count >= 2 else { throw Notice("En az iki harf gir.") }
    var parts = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")
    parts?.queryItems = [
      URLQueryItem(name: "name", value: name), URLQueryItem(name: "count", value: "8"),
      URLQueryItem(name: "language", value: language.lowercased()),
    ]
    guard let url = parts?.url else { throw Notice("Şehir adını kontrol et.") }
    return url
  }
  static func places(_ data: Data) throws -> [WeatherPlace] {
    struct Search: Decodable { let results: [WeatherPlace]? }
    var ids = Set<String>()
    let rows = try JSONDecoder().decode(Search.self, from: data).results ?? []
    let places = rows.filter { $0.valid && ids.insert($0.id).inserted }
    guard !places.isEmpty else { throw Notice("Şehir bulunamadı.") }
    return places
  }
  static func reading(_ data: Data) throws -> WeatherReading {
    struct Forecast: Decodable { let current: WeatherReading }
    let current = try JSONDecoder().decode(Forecast.self, from: data).current
    guard (-150...100).contains(current.temperature_2m) else {
      throw Notice("Hava bilgisi alınamadı.")
    }
    return current
  }
  static func request(_ url: URL) async throws -> Data {
    let (data, response) = try await URLSession.shared.data(
      for: URLRequest(url: url, timeoutInterval: 12))
    guard (response as? HTTPURLResponse)?.statusCode == 200 else {
      throw Notice("Servise ulaşılamadı. Tekrar dene.")
    }
    return data
  }
  static func search(_ query: String, language: String) async throws -> [WeatherPlace] {
    try await places(request(searchURL(query, language: language)))
  }
  static func forecast(_ place: WeatherPlace) async throws -> WeatherReading {
    guard place.valid,
      let url = URL(
        string:
          "https://api.open-meteo.com/v1/forecast?latitude=\(place.latitude)&longitude=\(place.longitude)&current=temperature_2m,weather_code"
      )
    else { throw Notice("Şehir adını kontrol et.") }
    return try await reading(request(url))
  }
}

enum LumiOutfit: Int {
  case sweater, shirt, umbrella, scarf
  init(_ reading: WeatherReading?) {
    guard let reading else {
      self = .sweater
      return
    }
    switch reading.sky {
    case .snow: self = .scarf
    case .rain: self = .umbrella
    default:
      self = reading.temperature_2m <= 6 ? .scarf : reading.temperature_2m >= 21 ? .shirt : .sweater
    }
  }
}
