import SwiftUI

struct Start: View {
  @EnvironmentObject private var store: StudyStore
  @AppStorage("learningGoal") private var goal = "exam"
  @AppStorage("introFinished") private var finished = false
  @State private var login = false
  @State private var step = 0
  private let words = ["die Karte", "das Brötchen", "bezahlen"]
  var body: some View {
    if finished && UserDefaults.standard.bool(forKey: "resumeGuest") {
      LumiStartup(completed: WordList.allCases.count + 1).onAppear { store.enter() }
    } else if login || finished || store.recoveryLink != nil {
      AccountView()
    } else {
      NavigationStack {
        Page {
          HStack {
            Lumi(mood: step == 0 ? .playful : .happy).frame(width: 76, height: 76)
            VStack(alignment: .leading) {
              Text("MitKarte").font(.largeTitle.bold())
              Text("Mit Karte, bitte!").foregroundStyle(.secondary)
            }
          }
          if step > 0 {
            HStack(spacing: 16) {
              Button { step -= 1 } label: {
                Label("Geri", systemImage: "chevron.backward").frame(minHeight: 44)
              }
              ProgressView(value: Double(step), total: 6) {
                Text(L("Adım {0} / {1}", step, 6)).font(.subheadline).monospacedDigit()
              }.tint(.indigo)
            }
          }
          if step == 0 {
            Text("Neden Almanca?").font(.title2.bold())
            Picker("Hedef", selection: $goal) {
              Text("Günlük hayat").tag("life")
              Text("Sınav hazırlığı").tag("exam")
              Text("Temel gramer").tag("grammar")
            }.pickerStyle(.inline).labelsHidden()
            Button("İlk destemi dene") { step = 1 }.primaryAction()
            Button("Doğrudan seviyemi seç") { start() }
            Button("Hesabımla giriş yap") { login = true }
          } else if step <= 3 {
            if let card = Lexicon.suggest(words[step - 1]) { CardDetail(card: card).cardStack() }
            Button("Devam") { step += 1 }.primaryAction()
          } else if step == 4 {
            Text("Ich komme mit den Bus.").font(.title2)
            if let rule = GrammarRule.find("A2_DAT") {
              DisclosureGroup("Röntgeni aç") { XRay(rule: rule, variant: 0) }.panel()
            }
            Button("Kasaya geç") { step += 1 }.primaryAction()
          } else if step == 5 {
            StudyText(text: "Zwei Brötchen, bitte. Mit Karte, bitte!")
            Button("Dinle") { store.say("Zwei Brötchen, bitte. Mit Karte, bitte!") }
            Button("Tekrar ettim") { step += 1 }.primaryAction()
            Button("Sessiz devam et") { step += 1 }
          } else {
            Stamp(title: "Mit Karte, bitte!")
            Button("Ücretsiz devam et") { start() }.primaryAction()
            Button("Giriş veya kayıt") { login = true }
          }
        }.sensoryFeedback(.success, trigger: step == 6)
      }
    }
  }
  func start() { store.enter() }
}

struct Decks: View {
  let track: Track
  @EnvironmentObject private var store: StudyStore
  var body: some View {
    List {
      Section("Çalışma") {
        NavigationLink("Kelime kartları") { Library() }
        NavigationLink("Kalıp cümleler") { PhraseLibrary(track: track) }
        NavigationLink("Oyunlar") { Games(track: track) }
        NavigationLink("Nachrichten") { News(track: track) }
      }
      Section(track.name) {
        NavigationLink("Deneme sınavları") { ExamShelf(track: track) }
        NavigationLink("Sprachbausteine") { SprachTrainer() }
        NavigationLink("Lesen") { TaskView(skill: .read, track: track) }
        NavigationLink("Hören") { TaskView(skill: .listen, track: track) }
        NavigationLink("Schreiben") { WritingStudio(track: track) }
        NavigationLink("Sprechen") { SpeakingStudio(track: track) }
        if let plan = Mission.all.last {
          NavigationLink("Gemeinsam etwas planen") { MissionView(mission: plan) }
        }
        if track.level == .A1 { NavigationLink("Start Deutsch · A1") { BasicExam() } }
      }
      Section("Alltags-Karten") {
        ForEach(Mission.all.dropLast()) { mission in
          NavigationLink {
            MissionView(mission: mission)
          } label: {
            HStack {
              Label(topicTitle(mission.title), systemImage: mission.icon)
              if store.book.stamps?[mission.id] != nil {
                Image(systemName: "checkmark.seal.fill").foregroundStyle(.teal)
              }
            }
          }
        }
      }
    }.studyList().navigationTitle("Hayat ve Sınav")
  }
}

struct BasicExam: View {
  @State private var values: [String: String] = [:]
  @State private var symbol = "cup.and.saucer.fill"
  var body: some View {
    Page {
      Text("Sich vorstellen").font(.title2.bold())
      StudyText(text: "Wie heißen Sie? Wo wohnen Sie? Welche Sprachen sprechen Sie?")
      Text("Formular").font(.headline)
      ForEach(["Familienname", "Vorname", "Wohnort", "Geburtsdatum"], id: \.self) { key in
        TextField(L(key), text: Binding(get: { values[key] ?? "" }, set: { values[key] = $0 }))
          .textFieldStyle(.roundedBorder)
      }
      Text("Bitten Sie um etwas.").font(.headline)
      Image(systemName: symbol).font(.system(size: 72)).foregroundStyle(.indigo).panel()
      Button("Yeni resim") {
        symbol =
          ["book", "key.fill", "cup.and.saucer.fill", "pencil", "waterbottle.fill"].filter {
            $0 != symbol
          }.randomElement() ?? "book"
      }
      DisclosureGroup("İpucu") { Text("Könnten Sie mir bitte … geben?") }
    }.navigationTitle("Start Deutsch · A1")
  }
}
