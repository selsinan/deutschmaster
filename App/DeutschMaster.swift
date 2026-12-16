import SwiftUI

@main
struct DeutschMaster: App {
  @StateObject private var store = StudyStore()
  @Environment(\.scenePhase) private var phase
  var body: some Scene {
    WindowGroup {
      Group {
        if !store.active {
          AccountView()
        } else if let track = store.track {
          MainTabs(track: track).id(track.key)
        } else {
          Selector()
        }
      }
      .modifier(Reactions())
      .environmentObject(store)
      .onChange(of: phase) { _, next in if next == .active { store.refresh() } }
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
      NavigationStack { Library() }.tabItem {
        Label("Kartlar", systemImage: "rectangle.stack.fill")
      }
      NavigationStack { Games(track: track) }.tabItem {
        Label("Oyunlar", systemImage: "gamecontroller.fill")
      }
      NavigationStack { Inbox() }.tabItem { Label("Gelenler", systemImage: "tray.fill") }.badge(
        store.mail.count + store.pending.count)
    }.task { await store.sync() }
  }
}

struct Selector: View {
  @EnvironmentObject var store: StudyStore
  @State private var level: Level?
  var body: some View {
    NavigationStack {
      List {
        Section {
          Text(level == nil ? "Hangi seviyede çalışıyorsun?" : "Hangi sınava hazırlanıyorsun?")
            .font(.title2.bold())
          if let level {
            ForEach(level.exams, id: \.self) { exam in
              Button {
                store.choose(Track(level: level, exam: exam))
              } label: {
                Label(
                  exam, systemImage: exam == Track.beruf ? "briefcase.fill" : "graduationcap.fill")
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
                  if level == .B2 { Text("telc · DTB").font(.caption.bold()) }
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
      }.navigationTitle(level.map { "02   /   " + $0.rawValue } ?? "01   /   Seviye")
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
    }.background(Color(uiColor: .systemGroupedBackground))
  }
}

struct Dashboard: View {
  @State private var confirmDelete = false
  @EnvironmentObject var store: StudyStore
  let track: Track
  var body: some View {
    Page {
      let lessons = Lesson.course(track)
      let current = lessons.indices.contains(store.book.lessonIndex) ? store.book.lessonIndex : 0
      let lesson = lessons[current]
      VStack(alignment: .leading, spacing: 14) {
        Label(track.name, systemImage: track.job ? "briefcase.fill" : "graduationcap.fill").font(
          .headline)
        Text(lesson.title).font(.largeTitle.bold())
        if lessons.count > 1 {
          Menu {
            ForEach(lessons.indices, id: \.self) { i in
              Button(lessons[i].title) {
                if i != current {
                  store.book.lessonIndex = i
                  store.book.tasks = store.book.tasks.intersection(["daily"])
                }
              }
            }
          } label: {
            Label(
              "Senaryo \(current+1) / \(lessons.count) · Değiştir",
              systemImage: "chevron.down.circle")
          }.tint(.white)
        }
        Text("Günlük hedef   ·   \(store.book.tasks.count) / 5")
        ProgressView(value: Double(store.book.tasks.count), total: 5).tint(.mint)
        NavigationLink {
          Practice(mode: .daily)
        } label: {
          Label("Günün kartları (\(store.today.count))", systemImage: "play.fill")
        }.primaryAction().tint(.white).foregroundStyle(Color.indigo)
      }.padding(22).frame(maxWidth: .infinity, alignment: .leading)
        .foregroundStyle(.white)
        .background(
          LinearGradient(
            colors: [
              Color(red: 0.1, green: 0.13, blue: 0.36), Color(red: 0.24, green: 0.18, blue: 0.66),
            ], startPoint: .topLeading, endPoint: .bottomTrailing),
          in: RoundedRectangle(cornerRadius: 26))
      NavigationLink { ExamShelf(track: track) } label: {
        HStack {
          Label("Deneme sınavları", systemImage: "doc.text.magnifyingglass").font(.headline)
          Spacer()
          Image(systemName: "chevron.right")
        }.panel()
      }
      Text("Sınav çalışması").font(.title2.bold())
      ForEach(Skill.allCases, id: \.self) { skill in
        NavigationLink {
          TaskView(skill: skill, lesson: lesson)
        } label: {
          HStack(spacing: 16) {
            Image(systemName: skill.icon).font(.title2).foregroundStyle(.indigo).frame(
              width: 44, height: 44
            ).background(.indigo.opacity(0.12), in: Circle())
            VStack(alignment: .leading) {
              Text(skill.rawValue).font(.headline)
              Text(skill.info).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Image(
              systemName: store.book.tasks.contains(skill.rawValue)
                ? "checkmark.circle.fill" : "chevron.right")
          }.panel()
        }.buttonStyle(.plain)
      }
      let errors = store.book.missed.values.sorted { $0.id < $1.id }
      VStack(alignment: .leading, spacing: 10) {
        Text("Kart alıştırmaları").font(.headline)
        Text(
          "\(store.book.hits) doğru / \(store.book.attempts) yanıt · \(store.book.learned.count) öğrenildi"
        )
        if !errors.isEmpty {
          NavigationLink("Yanlışları tekrarla (\(errors.count))") { Practice(mode: .errors) }
        }
      }.panel()
    }.navigationTitle("Merhaba, \(store.person?.nick ?? "misafir")")
      .toolbar {
        Menu {
          if store.person != nil {
            Button("Hesabımı sil", role: .destructive) { confirmDelete = true }
          }
          Button("Sınav değiştir") { store.track = nil }
          Button("Çıkış", role: .destructive) { store.logout() }
        } label: {
          Label("Hesap", systemImage: "person.crop.circle")
        }
      }

      .confirmationDialog(
        "Hesap, arkadaşlıklar, paylaşımlar ve bu cihazdaki hesap ilerlemesi silinecek.",
        isPresented: $confirmDelete, titleVisibility: .visible
      ) {
        Button("Kalıcı olarak sil", role: .destructive) { Task { await store.deleteAccount() } }
        Button("Vazgeç", role: .cancel) {}
      }
  }
}
