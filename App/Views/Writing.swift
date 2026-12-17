import SwiftUI

struct WritingStudio: View {
  let track: Track
  @EnvironmentObject private var store: StudyStore
  @AppStorage("translation") private var lang = "TR"
  @State private var index = 0
  @State private var appeared = false
  @State private var feedback = ""
  @State private var busy = false
  private var tasks: [(String, String, String)] {
    let course = Lesson.course(track).map { ($0.title, $0.write, "envelope.fill") }
    let easy = track.level == .A1 || track.level == .A2
    if easy {
      return course + [
        (
          "Einladung", "Lade einen Freund zum Essen ein. Nenne Ort, Datum und Uhrzeit.",
          "fork.knife"
        ),
        (
          "Termin", "Bitte die Praxis um einen neuen Termin. Nenne deinen Namen und einen Tag.",
          "calendar"
        ),
      ]
    }
    return course + [
      (
        "Reklamation",
        "Ihre Waschmaschine ist nach zwei Wochen defekt. Beschreiben Sie das Problem, nennen Sie den Kaufzeitpunkt und bitten Sie um Ersatz.",
        "washer.fill"
      ),
      (
        "Homeoffice",
        "Verfassen Sie einen Forumsbeitrag über zwei Homeoffice-Tage pro Woche. Nennen Sie Vor- und Nachteile und machen Sie einen Vorschlag.",
        "laptopcomputer"
      ),
      (
        "Eine Bitte",
        "Schreiben Sie Ihrer Nachbarin. Sie sind im Urlaub und erwarten ein Paket. Bitten Sie sie, es anzunehmen und schlagen Sie eine Abholzeit vor.",
        "shippingbox.fill"
      ),
    ]
  }
  var body: some View {
    Page {
      Picker("Thema", selection: $index) {
        ForEach(tasks.indices, id: \.self) { i in Text(tasks[i].0).tag(i) }
      }.pickerStyle(.menu)
      let item = tasks[index]
      let draft = store.book.drafts[item.0] ?? ""
      VStack(alignment: .leading, spacing: 14) {
        Image(systemName: item.2).font(.system(size: 44)).symbolRenderingMode(.hierarchical)
          .foregroundStyle(.indigo)
        Text(item.0).font(.title2.bold())
        StudyText(text: item.1)
      }.panel()
      NavigationLink("Kalıp tamamlama · Redemittel") { Completion(writing: true, job: track.job) }
      TextField(
        "Almanca yaz…",
        text: Binding(
          get: { store.book.drafts[item.0] ?? "" },
          set: {
            store.book.drafts[item.0] = $0
            feedback = ""
          }), axis: .vertical
      )
      .autocorrectionDisabled().lineLimit(6...35).panel()
      Text(L("{0} kelime · Kaydedildi", draft.split(whereSeparator: \.isWhitespace).count)).font(
        .caption)
      let issue = WritingCheck.issue(draft, level: track.level)
      if let reason = LumiAssistant.unavailable {
        Text(L(reason)).font(.footnote)
      } else {
        Button("Lumi ile kontrol et") {
          busy = true
          Task {
            defer { busy = false }
            do {
              let report = try await LumiAssistant.respond(
                "Evaluate this German learner's letter for CEFR \(track.level.rawValue), giving a practice score from 0 to 5 for each of task fulfilment, cohesion, vocabulary range and grammatical accuracy, explaining each in \(lang). Provide two concrete corrections and alternative German wording. Never claim an official score.",
                input: item.1 + "\n" + draft)
              if store.book.drafts[item.0] == draft && tasks[index].0 == item.0 {
                feedback = report
              }
            } catch { feedback = error.localizedDescription }
          }
        }.disabled(busy || issue != nil || draft.count > 3600).primaryAction()
        if busy { ProgressView() }
        if draft.count > 3600 { Text("Kontrol için metni 3600 karaktere kısalt.") }
        if !feedback.isEmpty {
          Text("Tahmini çalışma değerlendirmesi").bold()
          StudyText(text: feedback).panel()
        }
      }
      Text("Öz değerlendirme").font(.headline)
      ForEach(
        [
          "Görevdeki her maddeyi yanıtladım.", "Cümleleri bağlaçlarla birleştirdim.",
          "Farklı kelimeler kullandım.", "Fiil konumlarını ve artikelleri kontrol ettim.",
        ], id: \.self
      ) { criterion in
        let key = item.0 + "|" + criterion
        Toggle(
          L(criterion),
          isOn: Binding(
            get: { store.book.drafts[key] == "1" }, set: { store.book.drafts[key] = $0 ? "1" : nil }
          ))
      }
      if let issue {
        Label(issue, systemImage: "pencil.line").font(.callout).foregroundStyle(.secondary)
      } else {
        Text("Bu kontrol yalnızca uzunluğu, tekrarları ve Almanca kelimeleri denetler.").font(
          .footnote)
      }
      Button("Çalışmayı bitir") {
        store.book.tasks.insert(Skill.write.rawValue)
        store.react(.happy, "Yazma çalışması kaydedildi.")
      }.disabled(issue != nil || busy)
    }.navigationTitle("Schreiben").onAppear {
      if !appeared {
        appeared = true
        index =
          Lesson.course(track).indices.contains(store.book.lessonIndex) ? store.book.lessonIndex : 0
      }
    }.onChange(of: index) { _, _ in feedback = "" }
  }
}
