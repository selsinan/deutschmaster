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
  static func fetch(city: String) async throws -> (String, SkyCondition) {
    struct Place: Decodable {
      let name: String
      let latitude, longitude: Double
    }
    struct Search: Decodable { let results: [Place]? }
    struct Current: Decodable { let weather_code: Int }
    struct Forecast: Decodable { let current: Current }
    var parts = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")
    parts?.queryItems = [
      URLQueryItem(name: "name", value: city), URLQueryItem(name: "count", value: "1"),
    ]
    guard let searchURL = parts?.url else { throw Notice("Şehir adını kontrol et.") }
    let (data, _) = try await URLSession.shared.data(from: searchURL)
    guard let place = try JSONDecoder().decode(Search.self, from: data).results?.first,
      let url = URL(
        string:
          "https://api.open-meteo.com/v1/forecast?latitude=\(place.latitude)&longitude=\(place.longitude)&current=weather_code"
      )
    else { throw Notice("Şehir bulunamadı.") }
    let (forecast, _) = try await URLSession.shared.data(from: url)
    let current = try JSONDecoder().decode(Forecast.self, from: forecast).current
    return (place.name, SkyCondition(code: current.weather_code))
  }
}
