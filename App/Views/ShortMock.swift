import Combine
import SwiftUI

/// Original drills for immediate offline practice.
struct ShortMock: View {
  let track: Track
  var edition: DailyCourse? = nil
  @StateObject private var player = DialoguePlayer()
  private var playsAllowed: Int { edition == nil ? 1 : ListeningFormat(track: track).repetitions }
  @EnvironmentObject var store: StudyStore
  @State private var deadline: Date?
  @State private var seconds = 480
  @State private var answers = [Int: Int]()
  @State private var done = false
  @State private var plays = 0
  @State private var draft = ""
  @State private var confirm = false

  struct Question {
    let text: String
    let options: [String]
    let correct: Int
    let note: String
    init(_ text: String, _ options: [String], _ correct: Int, _ note: String) {
      self.text = text
      self.options = options
      self.correct = correct
      self.note = note
    }
  }

  var passage: String {
    if let edition { return edition.lesson.text }
    return track.job
      ? "Ab Juni können Beschäftigte an zwei Tagen pro Woche mobil arbeiten. Voraussetzung ist, dass die Vertretung im Büro gesichert ist. An den monatlichen Inventurtagen gilt weiterhin Anwesenheitspflicht. Anträge sind spätestens am Donnerstag der Vorwoche einzureichen."
      : "Wegen Bauarbeiten bleibt der Lesesaal bis Ende Juli geschlossen. Bücher lassen sich weiterhin online vorbestellen und am Seiteneingang abholen. Wer seine Leihfrist verlängern möchte, muss dies vor Ablauf der Frist beantragen. Bereits reservierte Bücher sind davon ausgenommen."
  }
  var audio: String {
    track.job
      ? "Hallo, hier ist Herr Wagner. Die Inventur findet doch nicht am Freitag statt, sondern bereits am Donnerstag. Könnten Sie bitte bis Mittwochmittag die Bestandsliste an Frau Kurz weiterleiten? Ich übernehme die Vertretungsplanung."
      : "Hier ist die Stadtbibliothek. Ihre Bestellung liegt ab morgen zur Abholung bereit. Bitte bringen Sie neben Ihrem Ausweis die Benachrichtigung mit. Aufgrund des Umbaus schließen wir diese Woche um siebzehn statt um neunzehn Uhr."
  }
  var questions: [Question] {
    if let edition {
      let evidence = edition.examEvidence
      let reading = edition.examReading.map {
        Question($0.prompt, $0.options, $0.answer, evidence[$0.evidence - 1])
      }
      let dialogue = edition.examAudio
      return reading
        + dialogue.questions.map {
          Question($0.prompt, $0.options, $0.answer, dialogue.evidence(for: $0))
        }
    }
    if track.job {
      return [
        Question(
          "Wer kann mobil arbeiten?",
          ["Alle ohne Antrag", "Wer eine Vertretung im Büro hat", "Nur die Teamleitung"], 1,
          "Voraussetzung, ön koşul demek."),
        Question(
          "Was gilt am Inventurtag?",
          ["Alle müssen vor Ort sein.", "Ein Antrag reicht aus.", "Das Büro bleibt zu."], 0,
          "Anwesenheitspflicht, işyerinde bulunma zorunluluğudur."),
        Question(
          "Ich bin ___ die Planung zuständig.", ["auf", "mit", "für"], 2,
          "zuständig für + Akkusativ"),
        Question(
          "Wann ist die Inventur?", ["Mittwoch", "Donnerstag", "Freitag"], 1,
          "„Sondern“ ile düzeltilen tarihi dinle."),
        Question(
          "Wer soll die Liste erhalten?", ["Frau Kurz", "Herr Wagner", "Die Personalabteilung"], 0,
          "„An Frau Kurz weiterleiten“ alıcıyı belirtir."),
      ]
    }
    return [
      Question(
        "Was ist trotz der Bauarbeiten möglich?",
        ["Im Lesesaal arbeiten", "Bücher abholen", "Alle Fristen verlängern"], 1,
        "„Weiterhin“ işlemin sürdüğünü gösterir."),
      Question(
        "Welche Bücher sind von der Verlängerung ausgeschlossen?",
        ["Vorbestellte Bücher anderer Leser", "Alle Sachbücher", "Nur neue Titel"], 0,
        "„Davon ausgenommen“ istisnaya işaret eder."),
      Question(
        "Ich erkundige mich ___ den Öffnungszeiten.", ["mit", "für", "nach"], 2,
        "sich erkundigen nach + Dativ"),
      Question(
        "Wann schließt die Bibliothek diese Woche?", ["Um 17 Uhr", "Um 19 Uhr", "Um 18 Uhr"], 0,
        "„Statt“ olağan saatle geçici saati ayırır."),
      Question(
        "Was braucht man zusätzlich zum Ausweis?",
        ["Eine Quittung", "Die Benachrichtigung", "Ein Foto"], 1,
        "„Neben“ burada ek bir belge gerektiğini anlatır."),
    ]
  }
  private var writingPrompt: String {
          edition?.examWriting
            ?? (track.job
              ? "Schreiben Sie Frau Kurz. Nennen Sie den neuen Termin, kündigen Sie die Liste an und bitten Sie um Bestätigung."
              : "Schreiben Sie der Bibliothek. Erklären Sie Ihr Problem und bitten Sie um eine alternative Abholzeit.")
  }
  var body: some View {
    Page {
      if deadline == nil {
        Text(edition?.examTitle ?? (track.job ? "Mobiles Arbeiten" : "Umbau in der Bibliothek"))
          .font(.title2.bold())
        Text(
          L(
            "{0} soru ve kısa yazma · Dinleme hakkı {1}. Çıkınca deneme kapanır. Sonuç resmî sınav puanı değildir.",
            questions.count, playsAllowed))
        Button("8 dakikayı başlat") { deadline = Date().addingTimeInterval(480) }.primaryAction()
      } else {
        let questions = self.questions
        if done {
          Text(
            L(
              "Doğru · {0} / {1}",
              questions.indices.filter { answers[$0] == questions[$0].correct }.count,
              questions.count)
          ).font(.title.bold())
        }
        Text("Lesen").font(.headline)
        Text(passage).panel()
        ForEach(questions.indices, id: \.self) { i in
          let item = questions[i]
          if i == (edition?.examReading.count ?? 3) {
            Text("Hören").font(.headline)
            if edition != nil { Text(ListeningFormat(track: track).instruction) }
            if done {
              Text(edition?.examAudio.turns.joined(separator: "\n") ?? audio).panel()
            } else {
              Button("Kaydı dinle", systemImage: "waveform") {
                if store.isSilent {
                  store.say(audio)
                  return
                }
                if let edition {
                  player.play(edition.examAudio) { plays += 1 }
                } else {
                  store.say(audio)
                  plays += 1
                }
              }.disabled(player.playing || plays >= playsAllowed)
              if player.missingVoice { Text("Almanca ses bulunamadı.") }
            }
          }
          VStack(alignment: .leading, spacing: 10) {
            Text("\(i+1). " + item.text).font(.headline)
            ForEach(item.options.indices, id: \.self) { n in
              Button {
                if let deadline, Date() < deadline { answers[i] = n }
              } label: {
                Label(
                  item.options[n],
                  systemImage: answers[i] == n ? "largecircle.fill.circle" : "circle")
              }.disabled(done || (i >= (edition?.examReading.count ?? 3) && plays == 0))
            }
            if done {
              Label(
                item.options[item.correct],
                systemImage: answers[i] == item.correct ? "checkmark.circle" : "xmark.circle")
              Text(edition == nil ? L(item.note) : item.note).font(.subheadline)
            }
          }.panel()
        }
        Text("Schreiben").font(.headline)
        Text(verbatim: writingPrompt).font(.headline)
        TextField("Yanıtın", text: $draft, axis: .vertical).lineLimit(5...12).panel().disabled(
          done)
        if done {
          WritingFeedback(prompt: writingPrompt, draft: draft, level: track.level)
          Button("Tekrar dene") {
            answers = [:]
            draft = ""
            plays = 0
            done = false
            seconds = 480
            deadline = nil
          }
        } else {
          Button("Teslim et") { confirm = true }.primaryAction()
        }
      }
    }.navigationTitle("Kısa deneme").navigationBarTitleDisplayMode(.inline)
      .toolbar {
        if deadline != nil && !done {
          Text(String(format: "%02d:%02d", seconds / 60, seconds % 60)).monospacedDigit()
        }
      }
      .confirmationDialog("Yanıtlar kilitlensin mi?", isPresented: $confirm) {
        Button("Teslim et") {
          done = true
          player.stop()
          store.stopSpeech()
        }
      }
      .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { now in
        guard let deadline, !done else { return }
        seconds = max(0, Int(ceil(deadline.timeIntervalSince(now))))
        if seconds == 0 {
          confirm = false
          done = true
          player.stop()
          store.stopSpeech()
        }
      }.onDisappear {
        player.stop()
        store.stopSpeech()
      }
  }
}

struct WritingFeedback: View {
  let prompt: String
  let draft: String
  let level: Level
  var body: some View {
    let result = WritingAssessment(prompt: prompt, draft: draft, level: level)
    VStack(alignment: .leading, spacing: 10) {
      Text(L("Yazma geri bildirimi · {0} kelime", result.count)).font(.headline)
      if let issue = result.issue { Label(issue, systemImage: "pencil.line") }
      if result.needsPunctuation { Text("Cümle sonlarına noktalama işareti ekle.") }
      ForEach(result.signals, id: \.error) { fix in
        Text(verbatim: fix.error + " → " + fix.correction).bold()
      }
      if !result.found.isEmpty {
        Text("Metinde bulunan ipuçları").bold()
        Text(verbatim: result.found.joined(separator: " · "))
      }
      if !result.missing.isEmpty {
        Text("Eksik olabilecek noktalar ve örnekler").bold()
        ForEach(result.missing, id: \.self) { Text(verbatim: $0) }
      }
      Text("Bu kontrol sözcükleri ve bazı dil bilgisi kalıplarını tarar. İçeriğin doğruluğunu ölçmez ve sınav puanına katılmaz.").font(.footnote).foregroundStyle(.secondary)
    }.panel()
  }
}
