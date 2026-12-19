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
  let track: Track
  var body: some View {
    TabView {
      NavigationStack { Dashboard(track: track) }.tabItem {
        Label("Bugün", systemImage: "sun.max.fill")
      }
      NavigationStack { Decks(track: track) }.tabItem {
        Label("Hayat ve Sınav", systemImage: "square.stack.3d.up")
      }
      NavigationStack { GrammarHome() }.tabItem {
        Label("Röntgen", systemImage: "text.magnifyingglass")
      }
      NavigationStack { ProfileView(track: track) }.tabItem {
        Label("Profil", systemImage: "person.crop.circle")
      }.badge(store.mail.count + store.pending.count)
    }.task { await store.sync() }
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
  func primaryAction() -> some View {
    buttonStyle(.borderedProminent).controlSize(.large).buttonBorderShape(.capsule)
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
  @Environment(\.dynamicTypeSize) private var typeSize
  @Environment(\.locale) private var locale
  @AppStorage("learningGoal") private var goal = "exam"
  @EnvironmentObject var store: StudyStore
  let track: Track
  @State private var period = Calendar.Component.day
  @State private var selectedGoal: String?
  @ViewBuilder private func destination(_ key: String) -> some View {
    if let skill = Skill(rawValue: key) {
      if skill == .write {
        WritingStudio(track: track)
      } else if skill == .speak {
        SpeakingStudio(track: track)
      } else {
        TaskView(skill: skill, track: track)
      }
    } else {
      RecallSession()
    }
  }
  private var goalChecklist: some View {
    let items: [(key: String, label: Text)] =
      [("daily", Text("Kartlar"))]
      + Skill.allCases.map { ($0.rawValue, Text(verbatim: $0.rawValue)) }
    let columns = typeSize.isAccessibilitySize
      ? [GridItem(.flexible())]
      : [GridItem(.adaptive(minimum: typeSize >= .xLarge ? 112 : 76), spacing: 6)]
    return LazyVGrid(columns: columns) {
      ForEach(items, id: \.key) { item in
        let done = store.book.tasks.contains(item.key)
        Button {
          selectedGoal = item.key
        } label: {
          VStack(spacing: 3) {
            Image(systemName: done ? "checkmark.circle.fill" : "circle").font(.subheadline)
            item.label.font(.caption).fixedSize(horizontal: false, vertical: true)
          }.frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle()).foregroundStyle(
            done ? Color.mint : Color.white.opacity(0.75)
          )
          .accessibilityElement(children: .combine)
          .accessibilityAddTraits(done ? .isSelected : [])
        }.buttonStyle(.plain)
      }
    }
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
        Text(
          L("Günlük görevler · {0} / 5", store.book.tasks.count.formatted(.number.locale(locale))))
        ProgressView(value: Double(store.book.tasks.count), total: 5).tint(.mint)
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
      LumiPlan(track: track)
      if goal == "life",
        let first = Mission.all.dropLast().first(where: { store.book.stamps?[$0.id] == nil })
          ?? Mission.all.first
      {
        NavigationLink(L("Günün görevi · ") + topicTitle(first.title)) {
          MissionView(mission: first)
        }
      } else if goal == "grammar" {
        NavigationLink {
          LevelRuleCards(level: track.level)
        } label: {
          Label(
            L("Gramer kartları") + " · " + track.level.rawValue, systemImage: "rectangle.stack.fill"
          ).font(.headline).panel()
        }
      }
      NavigationLink {
        ExamShelf(track: track)
      } label: {
        HStack {
          Label("Deneme sınavları", systemImage: "doc.text.magnifyingglass").font(.headline)
          Spacer()
          Image(systemName: "chevron.right")
        }.panel()
      }
      HStack {
        NavigationLink {
          Library()
        } label: {
          Label("Kartlar", systemImage: "rectangle.stack").panel()
        }
        NavigationLink {
          News(track: track)
        } label: {
          Label("Nachrichten", systemImage: "newspaper").panel()
        }
      }
      HStack {
        NavigationLink {
          PhraseLibrary(track: track)
        } label: {
          Label("Kalıp cümleler", systemImage: "quote.bubble.fill").panel()
        }
        NavigationLink {
          SprachTrainer()
        } label: {
          Label("Sprachbausteine", systemImage: "puzzlepiece.extension.fill").panel()
        }
      }
      Text("Sınav çalışması").font(.title2.bold())
      ForEach(Skill.allCases, id: \.self) { skill in
        NavigationLink {
          destination(skill.rawValue)
        } label: {
          HStack(spacing: 16) {
            Image(systemName: skill.icon).font(.title2).foregroundStyle(.indigo).frame(
              width: 44, height: 44
            ).background(.indigo.opacity(0.12), in: Circle())
            VStack(alignment: .leading) {
              Text(LocalizedStringKey(skill.rawValue)).font(.headline)
              Text(LocalizedStringKey(skill.info)).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Image(
              systemName: store.book.tasks.contains(skill.rawValue)
                ? "checkmark.circle.fill" : "chevron.right")
          }.panel()
        }.buttonStyle(.plain)
      }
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
        destination(key)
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
