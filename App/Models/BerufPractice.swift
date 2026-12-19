import Foundation

protocol PracticeEdition {
  var track: Track { get }
  var examTitle: String { get }
  var examAudio: ListeningDialogue { get }
  var dialogue: ListeningDialogue { get }
  var speaking: SpeakingTopic { get }
  func passage(for module: ExamModule) -> String
  func questions(for module: ExamModule, language: String) -> [ModuleQuestion]
  func writing(for module: ExamModule) -> String?
}

extension DailyCourse: PracticeEdition {
  func passage(for module: ExamModule) -> String { lesson.text }
}

/// Original compact practice sets. Only closed questions contribute to the score.
struct BerufPractice: PracticeEdition {
  let track = Track(level: .B2, exam: Track.beruf)
  let examTitle: String
  let notice: String
  let reading: [ModuleQuestion]
  let complaint: String
  let reply: String
  let examAudio: ListeningDialogue
  let dialogue: ListeningDialogue
  let note: String
  let gaps: [ModuleQuestion]
  let forum: String
  let speaking: SpeakingTopic

  func passage(for module: ExamModule) -> String { module == .readWrite ? complaint : notice }

  func questions(for module: ExamModule, language: String) -> [ModuleQuestion] {
    switch module {
    case .read: return reading
    case .listen:
      return examAudio.questions.map {
        ModuleQuestion(text: $0.prompt, choices: $0.options, correct: $0.answer,
                       explanation: examAudio.evidence(for: $0))
      }
    case .languageWrite: return gaps
    default: return []
    }
  }

  func writing(for module: ExamModule) -> String? {
    switch module {
    case .readWrite: return reply
    case .listenWrite: return note
    case .languageWrite: return forum
    default: return nil
    }
  }

  static let sets = [
    BerufPractice(
      examTitle: "Fahrradservice im Betrieb",
      notice: """
        Aus dem Betriebsrat · Ab Mai prüft eine mobile Werkstatt jeden zweiten Dienstag die Fahrräder unserer Beschäftigten. Die Firma übernimmt die Inspektion, sofern Sie sich bis Freitag der Vorwoche im Intranet anmelden. Ersatzteile bezahlen Sie selbst. Erst nach Ihrer schriftlichen Freigabe darf die Werkstatt Teile austauschen. Wer im Nachtdienst arbeitet, kann das Rad bereits am Vorabend beim Pförtner abgeben. Die Abholung erfolgt für alle direkt am Werkstattwagen.
        """,
      reading: [
        .init(text: "Auch bei rechtzeitiger Anmeldung können Kosten entstehen.",
              choices: ["Richtig", "Falsch"], correct: 0, explanation: "Die Firma bezahlt nur die Inspektion. Ersatzteile kosten extra."),
        .init(text: "Was gilt für den Nachtdienst?", choices: ["Abholung beim Pförtner", "Frühere Abgabe möglich", "Anmeldung erst am Dienstag"],
              correct: 1, explanation: "Die Ausnahme betrifft nur die Abgabe am Vorabend."),
        .init(text: "Wann darf die Werkstatt die Kette wechseln?", choices: ["Nach dem Prüftermin automatisch", "Nach telefonischer Rücksprache", "Nach schriftlicher Zustimmung"],
              correct: 2, explanation: "Der Austausch erfordert eine schriftliche Freigabe.")
      ],
      complaint: """
        Betreff: Rechnung für einen Bremszug
        Guten Tag, ich hatte lediglich um eine Prüfung gebeten. Nun soll ich 28 Euro für einen neuen Bremszug bezahlen. Mir liegt weder ein Angebot noch eine Kopie meiner angeblichen Zustimmung vor. Wie gehen Sie damit um? Nora Weiß

        Interne Notiz: Eine Freigabe fehlt. Die Werkstatt storniert die Rechnung bis Donnerstag. Wir senden der Kundin anschließend eine Bestätigung.
        """,
      reply: "Antworten Sie Frau Weiß im Namen der Werkstatt. Entschuldigen Sie sich, erklären Sie den Fehler und nennen Sie die nächsten Schritte mit Termin.",
      examAudio: .init("Standortwechsel", turns: [
        "Der Werkstattwagen sollte doch morgen vor der Kantine stehen. Bleibt es dabei?",
        "Nein, dort wird ein Gerüst aufgebaut. Wir weichen auf den Hof hinter Halle drei aus.",
        "Soll ich den Termin im Kalender verschieben?",
        "Die Uhrzeit bleibt gleich. Bitte ändern Sie nur den Lageplan im Intranet."
      ], questions: [
        .statement(2, false, "Die Werkstatt bleibt am vorgesehenen Standort."),
        .choice(4, "Was soll angepasst werden?", "Der Schichtplan", "Die Anfahrtsskizze", "Der Beginn der Inspektion", answer: 1)
      ]),
      dialogue: .init("Rückruf", turns: [
        "Hier ist Paul Kern aus der Montage. Mein Rad hat die Nummer siebenundvierzig. Ich schaffe es erst um halb sechs. Bitte rufen Sie mich bis vierzehn Uhr unter der Durchwahl zwei eins acht an und sagen Sie mir, ob mein Kollege das Rad mit einer Vollmacht abholen darf."
      ], questions: []),
      note: "Notieren Sie für die Werkstatt den Namen, die Radnummer, die Bitte und die Rückrufdaten. Unterscheiden Sie Rückruffrist und Ankunftszeit.",
      gaps: [
        .init(text: "Bitte teilen Sie uns mit, ___ Sie mit dem Austausch einverstanden sind.", choices: ["ob", "falls", "damit"], correct: 0, explanation: "Eine indirekte Ja-Nein-Frage beginnt mit „ob“."),
        .init(text: "Wir warten noch ___ Ihre Freigabe.", choices: ["über", "an", "auf"], correct: 2, explanation: "Man wartet auf etwas.")
      ],
      forum: "Im Firmenforum wird vorgeschlagen, für jeden versäumten Werkstatttermin zehn Euro zu verlangen. Nehmen Sie Stellung, berücksichtigen Sie kurzfristige Schichtwechsel und schlagen Sie eine faire Regel vor.",
      speaking: .init("3 · Lösungen aushandeln", "Zu wenige Stellplätze", 90, .negotiate,
        "Der Hof ist gesperrt. Zwölf Fahrräder werden erwartet, aber nur sechs passen in den Ersatzraum. Besprechen Sie mit Ihrer Kollegin eine Sofortlösung, einen möglichen Einwand und die Information der Beschäftigten.")),
    BerufPractice(
      examTitle: "Audioguides im Museum",
      notice: """
        Protokoll der Teamsitzung · Für die Sonderausstellung reservieren wir morgens zwanzig Audioguides für angemeldete Gruppen. Eine halbe Stunde nach dem vereinbarten Gruppenbeginn gehen nicht abgeholte Geräte in die freie Ausgabe. Einzelgäste hinterlegen ein Pfand, Schulklassen dagegen nur eine von der Lehrkraft unterschriebene Liste. Bei einem Defekt notiert der Empfang die Gerätenummer und gibt Ersatz aus. Ausschließlich der technische Dienst darf gespeicherte Einstellungen zurücksetzen.
        """,
      reading: [
        .init(text: "Reservierte Geräte bleiben bis zum Abend gesperrt.", choices: ["Richtig", "Falsch"], correct: 1, explanation: "Die Reservierung endet 30 Minuten nach dem vereinbarten Beginn."),
        .init(text: "Was benötigt eine Schulklasse?", choices: ["Eine unterzeichnete Liste", "Ein Pfand pro Kind", "Eine technische Einweisung als Nachweis"], correct: 0, explanation: "Die Unterschrift der Lehrkraft ersetzt das Pfand."),
        .init(text: "Was darf der Empfang bei einer Störung tun?", choices: ["Die Einstellungen löschen", "Ein anderes Gerät ausgeben", "Die Reservierungsfrist verkürzen"], correct: 1, explanation: "Der Empfang dokumentiert die Nummer und stellt Ersatz bereit.")
      ],
      complaint: """
        Betreff: Fehlende Sprachversion
        Guten Tag, für unsere Führung am Samstag hatten wir ausdrücklich zwölf Geräte mit italienischem Kommentar bestellt. Vor Ort waren nur acht entsprechend eingerichtet. Vier Gäste mussten sich mit einem deutschen Begleitheft behelfen. Welche Entschädigung bieten Sie an? Luca Bassi

        Interne Notiz: Beim Softwarewechsel wurden vier Sprachpakete deaktiviert. Wir erstatten die vier Leihgebühren innerhalb einer Woche auf das ursprüngliche Zahlungsmittel. Künftig prüfen wir jede Reservierung am Vortag.
        """,
      reply: "Antworten Sie Herrn Bassi höflich. Gehen Sie auf die Ursache, die Erstattung und die künftige Kontrolle ein.",
      examAudio: .init("Neue Ladestation", turns: [
        "Können wir die neue Ladestation schon heute am Eingang aufstellen?",
        "Die Steckdose dort ist noch nicht geprüft. Bis zur Freigabe laden wir die Geräte im Büro.",
        "Und wer bringt sie morgens zur Ausgabe? Bisher hat das der Sicherheitsdienst erledigt.",
        "Ab morgen übernimmt das die Frühschicht am Empfang. Der Sicherheitsdienst öffnet nur noch die Türen."
      ], questions: [
        .statement(2, true, "Vorläufig werden die Geräte im Büro aufgeladen."),
        .choice(4, "Wer transportiert die Geräte ab morgen?", "Der Sicherheitsdienst", "Der technische Dienst", "Das Empfangsteam der Frühschicht", answer: 2)
      ]),
      dialogue: .init("Änderung einer Buchung", turns: [
        "Guten Tag, hier spricht Eva Sommer von der Berufsschule West. Wir kommen am Mittwoch wie geplant um zehn Uhr, brauchen aber statt achtzehn jetzt zweiundzwanzig Geräte. Können Sie uns bis Dienstagmittag per E-Mail bestätigen, dass auch die zusätzlichen Geräte verfügbar sind?"
      ], questions: []),
      note: "Halten Sie Absenderin, Besuchstermin, neue Gesamtzahl, zusätzliche Stückzahl und gewünschte Rückmeldung mit Frist fest.",
      gaps: [
        .init(text: "___ die Geräte geprüft worden sind, dürfen sie wieder ausgegeben werden.", choices: ["Trotz", "Sobald", "Währenddessen"], correct: 1, explanation: "„Sobald“ leitet einen Nebensatz ein und nennt den frühesten Zeitpunkt."),
        .init(text: "Wir bitten Sie, die Änderung schriftlich ___.", choices: ["zu bestätigen", "bestätigt", "bestätigen Sie"], correct: 0, explanation: "Nach „jemanden bitten“ folgt hier ein Infinitiv mit „zu“.")
      ],
      forum: "Das Museum möchte Audioguides durch eine App auf privaten Handys ersetzen. Diskutieren Sie im Mitarbeiterforum die Kosten und den Zugang für Gäste ohne Smartphone. Begründen Sie Ihren Vorschlag.",
      speaking: .init("3 · Lösungen aushandeln", "Ausfall vor der Führung", 90, .negotiate,
        "Eine Gruppe kommt in zehn Minuten. Die Hälfte der Geräte ist leer. Vereinbaren Sie eine Alternative mit Ihrem Kollegen, reagieren Sie auf einen Einwand und verteilen Sie die Aufgaben."))
  ]
}
