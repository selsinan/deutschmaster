import AVFoundation
import SwiftUI

struct Morning: View {
  let track: Track
  @EnvironmentObject private var store: StudyStore
  @EnvironmentObject private var weather: LocalWeather
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
  @Environment(\.colorScheme) private var colorScheme
  @State private var previewID: UUID?
  @State private var response = ""
  @State private var busy = false
  @State private var editing = false
  @State private var request: Task<Void, Never>?
  @FocusState private var typing: Bool
  private var expanded: Bool { editing }
  private var showingTurn: Bool { expanded || previewID != nil }
  private var animation: Animation? { reduceMotion ? nil : .spring(duration: 0.38, bounce: 0.1) }

  var body: some View {
    VStack(alignment: .leading, spacing: 15) {
      heading
      if showingTurn, let turn = store.morningTurn {
        reply(to: turn)
      }
      if expanded { composer }
      if expanded || store.morningPace != nil { plan(for: store.morningPace ?? .normal) }
      if !weather.city.isEmpty {
        HStack {
          WeatherStatus()
          Spacer()
          if weather.reading != nil, let url = URL(string: "https://open-meteo.com/") {
            Link("Open-Meteo", destination: url)
          }
        }.font(.caption).foregroundStyle(.secondary)
      }
    }.panel().onAppear { weather.refresh() }
      .task(id: previewID) {
        guard let id = previewID, !voiceOver, let turn = store.morningTurn else { return }
        let length = turn.reply.count + turn.correction.count
        try? await Task.sleep(for: .seconds(max(12, Double(length) / 11)))
        guard !Task.isCancelled, previewID == id, !voiceOver else { return }
        withAnimation(animation) { previewID = nil }
      }
      .onChange(of: store.morningPace) { _, value in
        if value == nil {
          response = ""
          previewID = nil
          editing = false
        }
      }
      .onDisappear {
        request?.cancel()
        previewID = nil
        busy = false
        editing = false
      }
  }

  private var heading: some View {
    Button {
      withAnimation(animation) {
        previewID = nil
        editing.toggle()
        typing = editing
      }
    } label: {
      HStack(spacing: 12) {
        Lumi(mood: .happy).frame(width: expanded ? 92 : 54, height: expanded ? 92 : 54)
        VStack(alignment: .leading, spacing: 3) {
          Text("LUMI").font(.caption2.weight(.heavy)).tracking(2).foregroundStyle(.indigo)
          Text(
            store.morningPace == nil
              ? L("Bugün nasılsın?") : L(expanded ? "Sohbete devam et" : "Lumi’ye yaz")
          )
          .font(.system(expanded ? .title3 : .headline, design: .rounded, weight: .bold))
          .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
        }
        Spacer(minLength: 0)
        Image(systemName: expanded ? "chevron.up" : "chevron.down")
          .font(.subheadline.bold()).frame(width: 32, height: 32)
          .background(.indigo.opacity(0.1), in: Circle()).foregroundStyle(.indigo)
      }.contentShape(Rectangle())
    }.buttonStyle(.plain).disabled(busy)
      .accessibilityHint(Text(expanded ? L("Daralt") : L("Sohbete devam et")))
  }

  @ViewBuilder private func reply(to turn: DailyChat) -> some View {
    if turn.original != turn.correction {
      VStack(alignment: .leading, spacing: 6) {
        Label("Düzeltme", systemImage: "pencil.line").font(.caption.bold()).foregroundStyle(
          .secondary)
        Text(marked(turn)).font(.body).fixedSize(horizontal: false, vertical: true)
          .accessibilityLabel(Text(turn.correction))
      }.frame(maxWidth: .infinity, alignment: .leading).padding(12)
        .background(.secondary.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
    }
    HStack(alignment: .top, spacing: 8) {
      Text(turn.reply).fixedSize(horizontal: false, vertical: true).lineSpacing(3)
      Spacer(minLength: 0)
      Button {
        store.say(turn.reply)
      } label: {
        Image(systemName: "speaker.wave.2.fill").frame(width: 44, height: 44)
          .background(.indigo.opacity(0.1), in: Circle())
      }.tint(.indigo).accessibilityLabel("Dinle")
    }
  }

  private var composer: some View {
    HStack(alignment: .bottom, spacing: 8) {
      TextField(
        store.morningPace == nil ? "Ich fühle mich …" : "Hast du einen Plan?", text: $response,
        axis: .vertical
      )
      .focused($typing).lineLimit(1...5).autocorrectionDisabled().padding(.vertical, 11)
      .onChange(of: response) { _, value in
        if value.count > 350 { response = String(value.prefix(350)) }
      }.disabled(busy)
      Button(action: checkIn) {
        Group {
          if busy {
            ProgressView().tint(.white)
          } else {
            Image(systemName: "arrow.up").font(.headline.bold())
          }
        }.foregroundStyle(.white).frame(width: 44, height: 44).background(.indigo, in: Circle())
      }.accessibilityLabel("Lumi’ye söyle")
        .disabled(busy || response.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }.padding(6).padding(.leading, 10)
      .background(.indigo.opacity(0.08), in: RoundedRectangle(cornerRadius: 25))
      .transition(.move(edge: .top).combined(with: .opacity))
  }

  private func plan(for pace: Energy) -> some View {
    HStack {
      Group {
        switch pace {
        case .light: NavigationLink("5 dk · Günün kartlarını dinle") { Commute() }
        case .normal: NavigationLink("15 dk · Kartlarla başla") { RecallSession() }
        case .strong: NavigationLink("25 dk · Sınav ve dil bilgisi") { SprachTrainer() }
        }
      }.font(.subheadline.bold())
      Spacer()
      Menu {
        Picker("Enerji", selection: Binding(get: { pace }, set: { store.setPace($0) })) {
          ForEach(Energy.allCases, id: \.rawValue) { Text(L($0.rawValue)).tag($0) }
        }
      } label: {
        Image(systemName: "slider.horizontal.3").frame(width: 44, height: 44)
      }
      .accessibilityLabel("Temponu değiştir")
    }.tint(.indigo)
  }

  private func marked(_ turn: DailyChat) -> AttributedString {
    var output = AttributedString()
    for change in turn.edits {
      switch change {
      case .same(let word): output += AttributedString(word)
      case .remove(let word):
        var part = AttributedString(word)
        part.foregroundColor =
          colorScheme == .dark
          ? Color(red: 1, green: 0.57, blue: 0.55) : Color(red: 0.68, green: 0.09, blue: 0.13)
        part.strikethroughStyle = .single
        output += part
        if word.last?.isWhitespace == false { output += AttributedString(" ") }
      case .insert(let word):
        var part = AttributedString(word)
        part.foregroundColor =
          colorScheme == .dark ? Color.mint : Color(red: 0, green: 0.39, blue: 0.27)
        part.underlineStyle = .single
        part.font = Font.body.bold()
        output += part
      }
    }
    return output
  }
  private func checkIn() {
    typing = false
    busy = true
    let day = Date()
    request = Task {
      let turn = await DailyChat.answer(
        response, last: store.morningTurn, pace: store.morningPace, track: track, tone: store.tone)
      guard !Task.isCancelled else { return }
      busy = false
      guard Calendar.current.isDateInToday(day) else { return }
      withAnimation(animation) {
        previewID = UUID()
        store.book.noteGrammar(in: response)
        store.morningTurn = turn
        store.setPace(turn.pace)
        response = ""
        editing = false
      }
    }
  }
}

struct VoiceSettings: View {
  @EnvironmentObject private var store: StudyStore
  @AppStorage("germanVoice") private var voice = ""
  @Environment(\.scenePhase) private var phase
  @AppStorage("voiceSpeed") private var speed = 1.0
  @State private var voices: [AVSpeechSynthesisVoice] = []
  private func reloadVoices() {
    voices = StudyStore.germanVoices
    if !voices.contains(where: { $0.identifier == voice }) { voice = "" }
  }
  var body: some View {
    Section("Almanca ses") {
      Picker("Ses", selection: $voice) {
        Text("Otomatik").tag("")
        ForEach(voices, id: \.identifier) { item in
          Text(
            verbatim: item.name
              + (item.quality == .premium
                ? " · Premium" : item.quality == .enhanced ? " · Enhanced" : "")
          ).tag(item.identifier)
        }
      }
      HStack {
        Image(systemName: "tortoise")
        Slider(value: $speed, in: 0.85...1.15, step: 0.05) { Text("Konuşma hızı") }
        Text(speed, format: .percent.precision(.fractionLength(0))).monospacedDigit()
      }
      Button("Sesi dene") {
        store.say("Wie geht es dir heute? Hast du Lust, zusammen Deutsch zu üben?")
      }
      if let current = StudyStore.preferredVoice(voices, language: "de-DE") {
        Text(L("Etkin ses · {0}", current.name)).font(.footnote).foregroundStyle(.secondary)
        if current.quality == .default {
          Text("Daha doğal bir ses için iPhone’un Erişilebilirlik ayarından yüksek kaliteli bir Almanca ses indir.")
            .font(.footnote)
        }
      } else {
        Text("Almanca ses bulunamadı.").font(.footnote)
      }
      Text("Mikrofon izni ilk ses kaydında istenir.").font(.footnote)
    }.onAppear { reloadVoices() }
      .onChange(of: phase) { _, value in if value == .active { reloadVoices() } }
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
      if store.person != nil {
        CloudSettings()
      } else {
        Section("Bulut eşitlemesi") {
          Label(L("misafir").capitalized, systemImage: "person.crop.circle")
          Button("Giriş ve kayıt") { store.logout() }
        }
      }
      Section {
        Picker("Günlük kart sayısı", selection: $store.dailyLimit) {
          ForEach(DailyCardLimit.allCases, id: \.self) { limit in
            Text(verbatim: String(limit.rawValue)).tag(limit)
          }
        }.pickerStyle(.segmented)
      } header: {
        Text("Günlük kart sayısı")
      } footer: {
        Text("Bugünden itibaren geçerli. Yeterli kart yoksa mevcut kartlarla çalışırsın.")
      }
      ExamDateSettings()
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
        NavigationLink("Deneme sınavları") { ExamShelf(track: track) }
      }
      Section {
        NavigationLink {
          Inbox()
        } label: {
          Label("Arkadaşlar ve kart paylaşımı", systemImage: "person.2")
        }.badge(store.pending.count + store.mail.count)
      }
      Section("Ayarlar") {
        NavigationLink {
          List {
            Section("Görünüm") {
              Text("Uygulama dili").font(.subheadline)
              LanguagePicker()
              BackgroundPicker()
            }
            WeatherSettings()
          }.studyList().navigationTitle("Görünüm")
        } label: {
          Label("Görünüm ve hava durumu", systemImage: "paintpalette")
        }
        NavigationLink {
          List {
            Section("Lumi") {
              Picker("Konuşma tonu", selection: $tone) {
                ForEach(CompanionTone.allCases, id: \.rawValue) { item in
                  Text(L(item.rawValue)).tag(item.rawValue)
                }
              }
              Text(L(LumiAssistant.unavailable ?? "Apple Intelligence hazır")).font(.footnote)
            }
            VoiceSettings()
          }.studyList().navigationTitle("Lumi ve ses")
        } label: {
          Label("Lumi ve ses", systemImage: "waveform")
        }
      }
      if let history = store.book.dialogues, !history.isEmpty {
        Section("Son diyaloglar") {
          ForEach(history.keys.sorted(), id: \.self) { name in
            NavigationLink(topicTitle(name)) {
              Page {
                StudyText(text: history[name] ?? "")
                ShareLink(item: history[name] ?? "")
              }.navigationTitle(topicTitle(name))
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
      if store.person != nil {
        Section {
          NavigationLink {
            ChangePasswordView()
          } label: {
            Label("Parolamı değiştir", systemImage: "key")
          }
          Button("Çıkış") { store.logout() }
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

struct ExamDateSettings: View {
  @EnvironmentObject private var store: StudyStore
  @State private var removing = false
  var body: some View {
    Section("Sınav tarihi") {
      if let plan = store.book.countdown, let date = plan.date() {
        DatePicker(
          "Sınav günü",
          selection: Binding(
            get: { date },
            set: {
              store.book.countdown = ExamCountdown($0, visible: plan.visible)
            }), in: min(date, Calendar.current.startOfDay(for: Date()))...,
          displayedComponents: .date)
        Toggle(
          "Bugün ekranında göster",
          isOn: Binding(get: { plan.visible }, set: { store.book.countdown?.visible = $0 }))
        Button("Tarihi kaldır", role: .destructive) { removing = true }
          .confirmationDialog(
            "Sınav tarihi kaldırılsın mı?", isPresented: $removing, titleVisibility: .visible
          ) {
            Button("Tarihi kaldır", role: .destructive) { store.book.countdown = nil }
          }
      } else {
        Button("Sınav tarihi ekle", systemImage: "calendar.badge.plus") {
          candidate = Date()
          adding = true
        }
      }
    }.sheet(isPresented: $adding) {
      NavigationStack {
        DatePicker(
          "Sınav günü", selection: $candidate, in: Calendar.current.startOfDay(for: Date())...,
          displayedComponents: .date
        )
        .datePickerStyle(.graphical).padding().navigationTitle("Sınav tarihi")
        .toolbar {
          ToolbarItem(placement: .cancellationAction) { Button("İptal") { adding = false } }
          ToolbarItem(placement: .confirmationAction) {
            Button("Kaydet") {
              store.book.countdown = ExamCountdown(candidate)
              adding = false
            }
          }
        }
      }.presentationDetents([.large])
    }
  }
  @State private var adding = false
  @State private var candidate = Date()
}

struct CountdownBanner: View {
  let track: Track
  @EnvironmentObject private var store: StudyStore
  @Environment(\.locale) private var locale
  var body: some View {
    if let plan = store.book.countdown, plan.visible, let date = plan.date() {
      TimelineView(.everyMinute) { context in
        if let days = plan.remaining(at: context.date), days >= 0 {
          HStack(spacing: 12) {
            Image(systemName: "calendar.badge.clock").font(.title2).foregroundStyle(.indigo)
            VStack(alignment: .leading, spacing: 4) {
              Text(
                days == 0
                  ? L("Sınavın bugün!")
                  : days == 1 ? L("Sınavın yarın!") : L("Sınava {0} gün kaldı", days)
              ).font(.headline)
              Text(
                track.name + " · "
                  + date.formatted(.dateTime.day().month(.wide).year().locale(locale))
              ).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button {
              store.book.countdown?.visible = false
            } label: {
              Image(systemName: "eye.slash").frame(width: 44, height: 44)
            }.accessibilityLabel("Geri sayımı gizle")
          }.panel()
        }
      }
    }
  }
}
