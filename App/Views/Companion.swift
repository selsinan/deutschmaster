import SwiftUI

struct Morning: View {
  let track: Track
  @EnvironmentObject private var store: StudyStore
  @EnvironmentObject private var weather: LocalWeather
  @AppStorage("translation") private var lang = "TR"
  @State private var response = ""
  @State private var reply = ""
  @State private var busy = false
  @State private var selected = Energy.normal
  @State private var editing = false
  private var today: Bool {
    guard let day = store.book.checkInDay else { return false }
    return Calendar.current.isDateInToday(day)
  }
  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack(spacing: 16) {
        Lumi(
          mood: busy ? .curious : today && !editing ? .happy : .playful,
          weather: weather.reading?.sky
        )
        .frame(width: 82, height: 82)
        VStack(alignment: .leading, spacing: 5) {
          Text(today && !editing ? L("Dein Tagesplan") : "Wie geht’s dir heute?").font(
            .title3.bold())
          WeatherStatus().font(.footnote)
          if !today || editing { Text("Bugün nasılsın?").foregroundStyle(.secondary) }
        }
      }
      if !today || editing {
        if reply.isEmpty {
          TextField("Mir geht es …", text: $response, axis: .vertical).textFieldStyle(
            .roundedBorder
          )
          .autocorrectionDisabled().lineLimit(1...4)
          HStack {
            Button("Lumi’ye söyle") { checkIn() }.buttonStyle(.borderedProminent)
              .disabled(busy || response.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            if busy {
              ProgressView()
            } else {
              Button("Geç") { reply = "Bugünkü temponu seçebilirsin." }
            }
          }
        } else {
          Text(L(reply))
          Text("Nasıl çalışalım?").font(.headline)
          Picker("Enerji", selection: $selected) {
            ForEach(Energy.allCases, id: \.rawValue) { mode in
              Text(LocalizedStringKey(mode.rawValue)).tag(mode)
            }
          }.pickerStyle(.menu)
          Button("Planımı göster") {
            store.book.energy = selected.rawValue
            store.book.checkInDay = Date()
            editing = false
          }.primaryAction()
        }
      } else {
        let pace = Energy(rawValue: store.book.energy ?? "") ?? .normal
        switch pace {
        case .light:
          NavigationLink("5 dk · Günün kartlarını dinle") { Commute() }
        case .normal:
          NavigationLink("15 dk · Kartlarla başla") { RecallSession() }
        case .strong:
          NavigationLink("25 dk · Sınav ve dil bilgisi") { SprachTrainer() }
        }
        Button("Temponu değiştir") {
          editing = true
          reply = ""
          response = ""
        }.font(.footnote)
      }
      if weather.reading != nil, let url = URL(string: "https://open-meteo.com/") {
        Link("Open-Meteo", destination: url).font(.caption2)
      }
    }.panel().onAppear { weather.refresh() }
  }
  func checkIn() {
    let input = response
    selected = Energy.suggest(input)
    busy = true
    let instructions =
      "You are Lumi, a kind German tutor at \(track.level.rawValue). \(store.tone.instruction) Answer how the learner feels in one encouraging German sentence. Only if there is an error, gently offer one corrected German version with a short \(lang) explanation. Do not invent mistakes."
    Task {
      defer { busy = false }
      reply =
        (try? await LumiAssistant.respond(instructions, input: String(input.prefix(350))))
        ?? Energy.localCorrection(input)
    }
  }
}

struct ProfileView: View {
  @AppStorage("translation") private var language = "TR"
  let track: Track
  @EnvironmentObject private var store: StudyStore
  @AppStorage("tone") private var tone = CompanionTone.friendly.rawValue
  @State private var confirmDelete = false
  var body: some View {
    List {
      Section(track.name) {
        Text(L("{0} doğru / {1} yanıt", store.book.hits, store.book.attempts))
        Text(
          L(
            "Bu hafta {0} damga",
            (store.book.stamps ?? [:]).values.filter {
              Calendar.current.isDate($0, equalTo: Date(), toGranularity: .weekOfYear)
            }.count)
        )
        Button("Sınav değiştir") { store.track = nil }
        NavigationLink {
          Inbox()
        } label: {
          Label("Gelenler", systemImage: "tray")
        }.badge(store.pending.count + store.mail.count)
        NavigationLink("Cihazdaki kitapçıklar") { ExamShelf(track: track) }
      }
      Section("Görünüm") {
        LanguagePicker()
        BackgroundPicker()
      }
      Section("Lumi") {
        Picker("Konuşma tonu", selection: $tone) {
          ForEach(CompanionTone.allCases, id: \.rawValue) { item in
            Text(L(item.rawValue)).tag(item.rawValue)
          }
        }
        QuietButton()
        Text(L(LumiAssistant.unavailable ?? "Apple Intelligence hazır")).font(.footnote)
      }
      WeatherSettings()
      if let history = store.book.dialogues, !history.isEmpty {
        Section("Son diyaloglar") {
          ForEach(history.keys.sorted(), id: \.self) { name in
            NavigationLink(name) {
              Page {
                StudyText(text: history[name] ?? "")
                ShareLink(item: history[name] ?? "")
              }.navigationTitle(name)
            }
          }
        }
      }
      ReviewBackupSection(track: track)
      Section("Destek") {
        Text("Test sürümü ücretsizdir. Otomatik ödeme yoktur.")
        if let mail = Support.mail(language: language) { Link("Bize ulaşın", destination: mail) }
        if let url = URL(string: "https://www.instagram.com/mitkartebitte_deutsch/") {
          Link("@mitkartebitte_deutsch", destination: url)
        }
        if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
          Link("Apple aboneliklerini yönet", destination: url)
        }
      }
      Section {
        Button(store.person == nil ? L("Giriş ve kayıt") : L("Çıkış")) { store.logout() }
        if store.person != nil {
          Button("Hesabımı sil", role: .destructive) { confirmDelete = true }
        }
      }
    }.studyList().navigationTitle("Profil")
      .confirmationDialog(
        "Hesap, arkadaşlıklar, paylaşımlar ve bu cihazdaki hesap ilerlemesi silinecek.",
        isPresented: $confirmDelete, titleVisibility: .visible
      ) {
        Button("Kalıcı olarak sil", role: .destructive) { Task { await store.deleteAccount() } }
        Button("Vazgeç", role: .cancel) {}
      }
  }
}

enum Support {
  static func mail(card: Card? = nil, language: String = "TR") -> URL? {
    var url = URLComponents(string: "mailto:mitkartebittedeutsch@gmail.com")
    url?.queryItems = [
      URLQueryItem(
        name: "subject", value: "MitKarte · " + (card?.id ?? L("Destek")) + " · " + language)
    ]
    return url?.url
  }
}
