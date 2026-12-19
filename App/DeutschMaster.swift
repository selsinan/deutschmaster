import SwiftUI
import WidgetKit

@main
struct DeutschMaster: App {
  @AppStorage("translation") private var language = "TR"
  @AppStorage("languageChosen") private var languageChosen = false
  @State private var completed = 0
  @StateObject private var weather = LocalWeather()
  @StateObject private var store = StudyStore()
  @Environment(\.scenePhase) private var phase
  private var snapshot: DailySnapshot {
    let ids = store.track == nil ? [] : store.book.drop.filter { !store.book.learned.contains($0) }
    let nouns = Lexicon.all.filter { $0.article != nil && $0.bare.count <= 12 }
    let selected = ids.first { id in nouns.contains { $0.id == id } }
      ?? nouns.first { store.track?.level.includes($0.level) == true && !store.book.learned.contains($0.id) }?.id
    return DailySnapshot(day: Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 1,
      wordID: selected, language: language)
  }
  var body: some Scene {
    WindowGroup {
      // Keep the startup task attached to a stable container across screen changes.
      ZStack {
        if !languageChosen {
          LanguageStart().launchCheckpoint("language")
        } else if store.starting {
          LumiStartup(completed: completed)
        } else if !store.active {
          Start().launchCheckpoint("intro")
        } else if let track = store.track {
          MainTabs(track: track).id(track.key).launchCheckpoint("dashboard")
        } else {
          Selector().launchCheckpoint("level")
        }
      }
      .studyChange(languageChosen)
      .studyChange(store.starting)
      .studyChange(store.active)
      .modifier(Reactions())
      .onChange(of: !languageChosen || store.starting ? nil : snapshot, initial: true) { _, value in
        guard let value else { return }
        if value.publish() { WidgetCenter.shared.reloadTimelines(ofKind: "MitKarteDailyArticle") }
      }
      .environment(\.locale, Locale(identifier: language.lowercased()))
      .task {
        // Retry on a subsequent launch if protected files are unavailable.
        await Task.detached(priority: .utility) { try? WordListFiles.shared.retirePublisherCache() }.value
      }
      .task(id: languageChosen) {
        guard languageChosen else { return }
        var papers = URL.documentsDirectory.appendingPathComponent("PracticePapers")
        if FileManager.default.fileExists(atPath: papers.path) {
          var metadata = URLResourceValues()
          metadata.isExcludedFromBackup = true
          try? papers.setResourceValues(metadata)
        }
        completed = 1
        guard !Task.isCancelled else { return }
        store.restoreLogin()
        weather.refresh()
      }
      .onOpenURL { url in
        store.restoreLogin()
        Task { await store.receive(url) }
      }
      .task(id: !languageChosen || store.starting ? nil : language) {
        guard languageChosen, !store.starting else { return }
        await DictionaryIndex.update(language: language)
      }
      .environmentObject(store).environmentObject(weather)
      .onChange(of: phase) { _, next in
        if next != .active { store.flushDraft(); OfflineGermanSpeech.release() }
        if next == .active && languageChosen && !store.starting {
          store.refresh()
          store.scheduleCloud()
          weather.refresh()
        }
      }
      .onReceive(
        NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)
      ) { _ in store.refresh() }
    }
  }
}

struct MainTabs: View {
  @EnvironmentObject var store: StudyStore
  @Environment(\.scenePhase) private var phase
  @StateObject private var duels = DuelSession()
  let track: Track
  var body: some View {
    TabView {
      NavigationStack { Dashboard(track: track) }.tabItem {
        Label("Bugün", systemImage: "sun.max.fill")
      }
      NavigationStack { StudyHub(track: track) }.tabItem {
        Label("Çalışma", systemImage: "book.closed.fill")
      }
      NavigationStack { GrammarHome() }.tabItem {
        Label("Röntgen", systemImage: "text.magnifyingglass")
      }
      NavigationStack { Games(track: track) }.tabItem {
        Label("Oyunlar", systemImage: "gamecontroller.fill")
      }.badge(duels.pending(in: store))
      NavigationStack { ProfileView(track: track) }.tabItem {
        Label("Profil", systemImage: "person.crop.circle")
      }.badge(store.mail.count + store.pending.count)
    }.environmentObject(duels)
      .task { await store.sync() }
      .task(id: phase == .active ? store.contacts.map(\.id) : []) {
        guard phase == .active, !store.contacts.isEmpty else { return }
        await duels.run(store)
      }
  }
}

struct Selector: View {
  @EnvironmentObject var store: StudyStore
  @EnvironmentObject var weather: LocalWeather
  @AppStorage("citySetupDone") private var citySetupDone = false
  @State private var level: Level?
  @State private var pendingTrack: Track?
  var body: some View {
    NavigationStack {
      List {
        if let pendingTrack {
          Section {
            Text("Hangi şehirdesin?").font(.title2.bold())
            CitySearchContent(showStatus: false, showClear: false) {
              citySetupDone = true
              store.choose(pendingTrack)
            }
            Button("Şimdilik geç") {
              citySetupDone = true
              store.choose(pendingTrack)
            }
            Button("Sınavı değiştir") { self.pendingTrack = nil }
          } footer: {
            Text(
              "İsteğe bağlı. Şehir adı ve şehir merkezi hava durumu için Open-Meteo’ya gönderilir. Şehir, Lumi’nin kıyafetini ve haber bölgeni belirler. GPS kullanılmaz."
            )
          }
        } else {
          Section {
            Text(
              LocalizedStringKey(
                level == nil ? "Hangi seviyede çalışıyorsun?" : "Hangi sınava hazırlanıyorsun?")
            )
            .font(.title2.bold())
            if let level {
              ForEach(level.exams, id: \.self) { exam in
                Button {
                  let chosen = Track(level: level, exam: exam)
                  if !citySetupDone && weather.city.isEmpty {
                    pendingTrack = chosen
                  } else {
                    store.choose(chosen)
                  }
                } label: {
                  Label(
                    exam,
                    systemImage: exam == Track.beruf ? "briefcase.fill" : "graduationcap.fill")
                }
              }
              Button("Seviyeyi değiştir") { self.level = nil }
            } else {
              ForEach(Level.allCases, id: \.self) { level in
                Button {
                  self.level = level
                } label: {
                  HStack {
                    Text(level.rawValue).font(.title2.bold())
                    Spacer()
                    Image(systemName: "chevron.right")
                  }.padding(.vertical, 6)
                }
              }
            }
          } footer: {
            Text(
              "Genel B2 ve DTB B2 için ayrı örnekler var. Diğer sınavlar seviyeye göre ortak içerik kullanıyor."
            )
          }
        }
      }.studyList().navigationTitle(
        pendingTrack != nil
          ? L("03   /   Şehir")
          : level.map { "02   /   " + $0.rawValue } ?? L("01   /   Seviye")
      )
      .toolbar { Button("Çıkış") { store.logout() } }
    }
  }
}

extension View {
  func panel() -> some View {
    frame(maxWidth: .infinity, alignment: .leading).padding(18)
      .background(
        Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 22))
  }
  @ViewBuilder func primaryAction() -> some View {
    if #available(iOS 26.0, *) {
      buttonStyle(.glassProminent).controlSize(.large).buttonBorderShape(.capsule)
    } else {
      buttonStyle(.borderedProminent).controlSize(.large).buttonBorderShape(.capsule)
    }
  }
}

struct Page<Content: View>: View {
  @ViewBuilder let content: () -> Content
  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 18) { content() }
        .frame(maxWidth: 640, alignment: .leading).padding()
    }.background(StudyBackground())
  }
}

// Defer offscreen Today sections, including the chart, until they approach the viewport.
private struct DashboardPage<Content: View>: View {
  @ViewBuilder let content: () -> Content
  var body: some View {
    ScrollView {
      LazyVStack(alignment: .leading, spacing: 18) { content() }
        .frame(maxWidth: 640, alignment: .leading).padding()
    }.background(StudyBackground())
  }
}

struct Dashboard: View {
  @Namespace private var goalSpace
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @Environment(\.locale) private var locale
  @EnvironmentObject var store: StudyStore
  let track: Track
  @State private var period = Calendar.Component.day
  @State private var selectedGoal: String?
  private var goalChecklist: some View {
    ViewThatFits(in: .horizontal) {
      HStack(spacing: 4) {
        ForEach(ProgressBook.dailyGoals, id: \.self) { key in
          taskButton(key, stacked: true)
        }
      }
      VStack(spacing: 5) {
        ForEach(ProgressBook.dailyGoals, id: \.self) { key in
          taskButton(key, stacked: false)
        }
      }
    }
  }

  private func taskButton(_ key: String, stacked: Bool) -> some View {
    let skill = Skill(rawValue: key)
    let done = store.book.tasks.contains(key)
    let layout = stacked ? AnyLayout(VStackLayout(spacing: 4)) : AnyLayout(HStackLayout(spacing: 10))
    return Button {
      selectedGoal = key
    } label: {
      layout {
        Image(systemName: done ? "checkmark.circle.fill" : skill?.icon ?? "rectangle.stack.fill")
          .foregroundStyle(done ? Color.mint : Color.white)
        Text(LocalizedStringKey(skill?.rawValue ?? "Kartlar"))
          .font(stacked ? .caption : .body).fixedSize(horizontal: stacked, vertical: true)
      }
      .frame(minWidth: 44, maxWidth: .infinity, minHeight: 50)
      .background(.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
      .contentShape(Rectangle())
    }.buttonStyle(StudyPressStyle())
      .accessibilityLabel(Text(LocalizedStringKey(skill?.rawValue ?? "Günün kartları")))
      .accessibilityValue(done ? Text("Tamamlandı") : Text(""))
  }

  @ViewBuilder private func scenarioMenu(_ lessons: [Lesson], current: Int) -> some View {
    let day = store.book.publication
    let daily = store.book.recommendsNewExercise
    let title =
      daily
      ? DailyCourse(track: track, number: DailyCourse.starterCount + day - 1).title
      : lessons[current].title
    Text(verbatim: title).font(.largeTitle.bold())
    Menu {
      if day > 0 {
        Button("Bugünün yeni alıştırması") { store.book.manualScenario = false }
      }
      ForEach(lessons.indices, id: \.self) { i in
        Button(lessons[i].title) {
          store.book.manualScenario = true
          if i != current {
            store.book.lessonIndex = i
          }
        }
      }
    } label: {
      Label(
        daily
          ? L("Bugünün yeni alıştırması")
          : L("Senaryo {0} / {1} · Değiştir", current + 1, lessons.count),
        systemImage: "chevron.down.circle"
      ).tint(.white)
    }
  }

  var body: some View {
    DashboardPage {
      Morning(track: track)
      CountdownBanner(track: track)
      let lessons = Lesson.course(track)
      let current = lessons.indices.contains(store.book.lessonIndex) ? store.book.lessonIndex : 0
      VStack(alignment: .leading, spacing: 14) {
        Label(track.name, systemImage: track.job ? "briefcase.fill" : "graduationcap.fill").font(
          .headline)
        scenarioMenu(lessons, current: current)
        let completed = store.book.completedGoalCount
        Text(L("Günlük görevler · {0} / 5", completed.formatted(.number.locale(locale))))
          .monospacedDigit().contentTransition(.numericText()).studyChange(completed)
        ProgressView(value: Double(completed), total: Double(ProgressBook.dailyGoals.count))
          .tint(.mint).studyChange(completed)
        if let key = store.book.nextGoal {
          Button {
            selectedGoal = key
          } label: {
            Label(
              key == "daily"
                ? L("Günün kartları ({0})", store.today.count) : L("Sıradaki · {0}", L(key)),
              systemImage: "play.fill")
          }.primaryAction().tint(.white).foregroundStyle(Color.indigo)
        } else {
          Label("Günlük hedef tamamlandı", systemImage: "checkmark.seal.fill").font(.headline)
        }
        goalChecklist
      }.padding(22).frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(.white)
        .background(
          LinearGradient(
            colors: [
              Color(red: 0.1, green: 0.13, blue: 0.36), Color(red: 0.24, green: 0.18, blue: 0.66),
            ], startPoint: .topLeading, endPoint: .bottomTrailing),
          in: RoundedRectangle(cornerRadius: 26))
        .goalSource(in: goalSpace)
      LumiPlan(track: track)
      VStack(alignment: .leading, spacing: 10) {
        Text("Kart alıştırmaları").font(.headline)
        Picker("Dönem", selection: $period) {
          Text("Bugün").tag(Calendar.Component.day)
          Text("Bu hafta").tag(Calendar.Component.weekOfYear)
          Text("Bu ay").tag(Calendar.Component.month)
        }.pickerStyle(.segmented)
        let totals = store.book.counts(period)
        Group {
          LabeledContent("Açılan kart", value: String(totals.opened))
          LabeledContent("Tekrar edilen kart", value: String(totals.reviewed))
          LabeledContent("Tamamlanan kart", value: String(totals.completed))
        }.monospacedDigit()
        Text("Her kart satır başına bir kez sayılır. Tekrar için kartı yanıtlaman gerekir.")
          .font(.footnote).foregroundStyle(.secondary)
        Divider()
        ReviewHistory()
      }.panel()
    }.navigationTitle("MitKarte").navigationBarTitleDisplayMode(.inline)
      .navigationDestination(item: $selectedGoal) { key in
        Group {
          if let skill = Skill(rawValue: key) {
            SkillDestination(skill: skill, track: track)
          } else {
            RecallSession()
          }
        }.goalTransition(in: goalSpace, reduceMotion: reduceMotion)
      }
      .toolbar {
        ToolbarItem(placement: .topBarLeading) {
          NavigationLink {
            List { VoiceSettings() }
              .studyList().navigationTitle("Almanca ses")
              .onDisappear { store.stopSpeech() }
          } label: {
            Label("Almanca ses", systemImage: "speaker.wave.2.fill")
              .symbolRenderingMode(.hierarchical)
          }
        }
        ToolbarItem(placement: .topBarTrailing) {
          NavigationLink {
            AssistantView(track: track)
          } label: {
            Label("Lumi", systemImage: "bubble.left.and.bubble.right")
          }
        }
      }
  }
}

private extension View {
  // Opt-in smoke test for signed devices. Record only the visible route, never account data.
  @ViewBuilder func launchCheckpoint(_ route: String) -> some View {
    #if DEBUG
    if ProcessInfo.processInfo.arguments.contains("-MitKarteLaunchCheck") {
      self.task {
        // The first window may become active after the view task starts.
        for _ in 0..<150 {
          do { try await Task.sleep(for: .milliseconds(100)) } catch { return }
          guard UIApplication.shared.applicationState == .active,
            UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene })
              .contains(where: { $0.keyWindow?.isHidden == false }) else { continue }
          let url = URL.cachesDirectory.appendingPathComponent("MitKarteLaunchCheck.txt")
          try? Data("\(ProcessInfo.processInfo.processIdentifier) \(route)".utf8).write(to: url, options: .atomic)
          return
        }
      }
    } else {
      self
    }
    #else
    self
    #endif
  }
}
