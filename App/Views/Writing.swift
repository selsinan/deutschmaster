import SwiftUI

struct WritingStudio: View {
  let track: Track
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
    ScrollViewReader { proxy in
      Page {
        let items = tasks
        ExerciseShelf(track: track, area: .writing, originals: items.map { $0.0 }, scroll: proxy) {
          i in
          if items.indices.contains(i) {
            WritingExercise(track: track, item: items[i])
          } else {
            let lesson = DailyCourse(track: track, number: i - items.count).lesson
            WritingExercise(track: track, item: (lesson.title, lesson.write, "envelope.fill"))
          }
        }
      }
    }.navigationTitle("Schreiben")
  }
}

private struct WritingExercise: View {
  let track: Track
  let item: (String, String, String)
  @EnvironmentObject private var store: StudyStore
  @AppStorage("translation") private var lang = "TR"
  @State private var finished = false
  @State private var feedback = ""
  @State private var busy = false
  private var previous: String { item.0 + "|previous" }
  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      let draft = store.book.drafts[item.0] ?? ""
      VStack(alignment: .leading, spacing: 14) {
        Image(systemName: item.2).font(.system(size: 44)).symbolRenderingMode(.hierarchical)
          .foregroundStyle(.indigo)
        StudyText(text: item.1)
      }.panel()
      NavigationLink("Kalıp tamamlama · Redemittel") { Completion(writing: true, job: track.job) }
      TextField(
        "Almanca yaz…",
        text: Binding(
          get: { store.book.drafts[item.0] ?? "" },
          set: {
            store.editDraft(item.0, text: $0)
            finished = false
            feedback = ""
          }), axis: .vertical
      )
      .autocorrectionDisabled().lineLimit(6...35).panel()
      .onDisappear { store.flushDraft() }
      Text(L(store.savingDraft ? "{0} kelime" : "{0} kelime · Kaydedildi", draft.split(whereSeparator: \.isWhitespace).count)).font(
        .caption)
      if let old = store.book.drafts[previous] {
        DisclosureGroup("Önceki taslak") {
          StudyText(text: old)
          if draft.isEmpty { Button("Geri al") { store.book.drafts[item.0] = old } }
        }
      }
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
              if store.book.drafts[item.0] == draft {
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
        store.book.noteGrammar(in: draft)
        store.book.practiced(.writing, item.0)
        store.book.tasks.insert(Skill.write.rawValue)
        finished = true
        store.react(.happy, "Yazma çalışması kaydedildi.")
      }.disabled(issue != nil || busy)
      if finished { NextSkill(after: .write) }
    }
  }
}
