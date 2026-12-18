import SwiftUI

@MainActor
final class LocalWeather: ObservableObject {
  @Published private(set) var place: WeatherPlace?
  @Published private(set) var reading: WeatherReading?
  @Published private(set) var failed = false
  @Published private(set) var loading = false
  private var lastFetch: Date?
  private var pending: Task<Void, Never>?
  private let preferences = WeatherPreferences(defaults: .standard)
  var city: String { place?.name ?? preferences.city }
  init() { place = preferences.place }
  func select(_ value: WeatherPlace?) {
    pending?.cancel()
    place = value
    preferences.save(value)
    reading = nil
    lastFetch = nil
    failed = false
    loading = false
    refresh()
  }
  func refresh(force: Bool = false) {
    guard !city.isEmpty, !loading, force || (lastFetch?.timeIntervalSinceNow ?? -3600) < -900 else {
      return
    }
    loading = true
    failed = false
    pending = Task {
      do {
        if place == nil {
          // Migrate the name-only preference from version 0.2.
          let matches = try await WeatherAPI.search(
            city, language: preferences.defaults.string(forKey: "translation") ?? "TR")
          try Task.checkCancellation()
          if let first = matches.first {
            select(first)
            return
          }
        }
        guard let place else {
          loading = false
          return
        }
        let result = try await WeatherAPI.forecast(place)
        try Task.checkCancellation()
        reading = result
        lastFetch = Date()
      } catch {
        if Task.isCancelled { return }
        failed = true
        reading = nil
      }
      loading = false
    }
  }
}

struct WeatherStatus: View {
  @EnvironmentObject private var weather: LocalWeather
  var body: some View {
    if !weather.city.isEmpty {
      if let current = weather.reading {
        Label(weather.city + " · " + current.temperature, systemImage: current.sky.rawValue)
          .symbolRenderingMode(.multicolor)
      } else if weather.failed {
        Text("Hava bilgisi alınamadı.")
        Button("Yeniden dene") { weather.refresh(force: true) }.buttonStyle(.borderless)
      } else {
        ProgressView().controlSize(.small)
      }
    }
  }
}

struct CitySearchContent: View {
  @EnvironmentObject private var weather: LocalWeather
  @AppStorage("translation") private var language = "TR"
  var showStatus = true
  var showClear = true
  var onSelect: (() -> Void)? = nil
  @State private var query = ""
  @State private var results: [WeatherPlace] = []
  @State private var issue = ""
  @State private var busy = false
  @State private var task: Task<Void, Never>?
  @FocusState private var focused: Bool

  var body: some View {
    if showStatus && !weather.city.isEmpty {
      Label(weather.place?.label ?? weather.city, systemImage: "checkmark.circle.fill")
        .foregroundStyle(.primary)
      WeatherStatus()
    }
    TextField("Şehir", text: $query).autocorrectionDisabled().focused($focused)
      .submitLabel(.search).onSubmit { search() }
      .onChange(of: query) { _, _ in cancel() }
      .onDisappear { cancel() }
    Button("Şehir ara") { search() }.disabled(
      busy || query.trimmingCharacters(in: .whitespacesAndNewlines).count < 2)
    if busy { ProgressView() }
    if !issue.isEmpty { Text(issue).foregroundStyle(.secondary) }
    if !results.isEmpty {
      Text("Kaydetmek için şehrini seç.").font(.footnote)
      ForEach(results) { place in
        Button(place.label) {
          weather.select(place)
          cancel()
          query = ""
          onSelect?()
        }
      }
    }
    if showClear && !weather.city.isEmpty {
      Button("Hava durumunu kapat") {
        cancel()
        weather.select(nil)
        query = ""
      }
    }
  }
  private func cancel() {
    task?.cancel()
    busy = false
    results = []
    issue = ""
  }
  private func search() {
    cancel()
    focused = false
    busy = true
    task = Task {
      do {
        let matches = try await WeatherAPI.search(query, language: language)
        try Task.checkCancellation()
        results = matches
      } catch {
        if Task.isCancelled { return }
        issue =
          error is Notice ? error.localizedDescription : L("Servise ulaşılamadı. Tekrar dene.")
      }
      busy = false
    }
  }
}

struct WeatherSettings: View {
  @EnvironmentObject private var weather: LocalWeather
  var body: some View {
    Section {
      CitySearchContent()
    } header: {
      Text("Hava durumu")
    } footer: {
      VStack(alignment: .leading) {
        Text(
          "İsteğe bağlı. Şehir adı ve bulunan şehir merkezi Open-Meteo’ya gönderilir. GPS kullanılmaz."
        )
        if let url = URL(string: "https://open-meteo.com/") { Link("Open-Meteo", destination: url) }
      }
    }.onAppear { weather.refresh() }
  }
}
