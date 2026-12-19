import Foundation

/// A publication number belongs to a calendar day on this device. Existing books
/// start at zero on upgrade. IDs stay stable when a text is archived and restored.
enum ExerciseArea: String {
  case reading, shortAudio, dialogue, writing

  func key(_ title: String) -> String { rawValue + "/" + title }
}

extension ProgressBook {
  var publication: Int {
    guard let day = lastDay, let start = libraryStart else { return 0 }
    let cal = Calendar.current
    return max(
      0,
      cal.dateComponents([.day], from: cal.startOfDay(for: start), to: cal.startOfDay(for: day)).day
        ?? 0)
  }

  var recommendsNewExercise: Bool { publication > 0 && manualScenario != true }

  mutating func newDraft(_ title: String) {
    let previous = title + "|previous"
    if let draft = drafts[title], !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
      drafts[previous] = draft
    }
    drafts[title] = nil
    for key in drafts.keys.filter({ $0.hasPrefix(title + "|") && $0 != previous }) {
      drafts[key] = nil
    }
  }

  func archived(_ area: ExerciseArea, _ title: String) -> Bool {
    masteredExercises?.contains(area.key(title)) == true
  }
  mutating func archive(_ area: ExerciseArea, _ title: String, learned: Bool) {
    var values = masteredExercises ?? []
    if learned { values.insert(area.key(title)) } else { values.remove(area.key(title)) }
    masteredExercises = values
  }
  mutating func practiced(_ area: ExerciseArea, _ title: String) {
    triedExercises = (triedExercises ?? []).union([area.key(title)])
  }
}

/// Extra material is assembled locally from compatible scenarios. Later editions
/// change the conditions, questions and writing assignment together. No network,
/// random seed or generated answer key is required when revisiting a past day.
struct DailyCourse {
  static let starterCount = 5
  let track: Track
  let number: Int
  private var level: Level { track.level }
  private var topic: String { Self.subjects(track)[number % Self.subjects(track).count] }
  private var cycle: Int { number / Self.subjects(track).count }
  private var edition: Int { number + 1 }
  var title: String { "\(topic) · \(edition)" }

  static func subjects(_ track: Track) -> [String] {
    if track.job {
      return [
        "Arbeitsschutz", "Schichtplanung", "Datenschutz", "Einarbeitung", "Qualitätskontrolle",
        "Kundenberatung", "Erste Hilfe", "Warenannahme", "Dienstreisen", "Brandschutz",
        "Konflikte im Team", "Hygiene", "Urlaubsplanung", "Beschwerdemanagement",
        "Gesundheit im Betrieb", "Lagerverwaltung",
      ]
    }
    switch track.level {
    case .A1:
      return [
        "Kochen", "Musik", "Fußball", "Tanzen", "Deutsch", "Schwimmen", "Malen", "Yoga", "Lesen",
        "Fotografie", "Gitarre", "Englisch", "Backen", "Tennis", "Singen", "Schach",
      ]
    case .A2:
      return [
        "Fahrradreparatur", "Gesundes Essen", "Stadtgeschichte", "Erste Hilfe", "Zeichnen",
        "Bewerbung", "Töpfern", "Schwimmen für Erwachsene", "Gartenarbeit", "Nähen", "Filme machen",
        "Fahrradtraining", "Online-Banking", "Theater", "Ausflüge planen", "Spiele für Kinder",
      ]
    case .B1:
      return [
        "Nachbarschaftshilfe", "Ein Garten für alle", "Fit im Alltag", "Sicher im Internet",
        "Wohnen ohne Auto", "Berufseinstieg", "Kleider tauschen", "Sprachen lernen",
        "Gemeinsam kochen", "Lesepaten", "Klimaschutz vor Ort", "Sport im Park", "Müll vermeiden",
        "Lernen mit Musik", "Reisen mit der Bahn", "Haustiere in der Stadt",
      ]
    case .B2:
      return [
        "Bezahlbares Wohnen", "Lernen im Alter", "Nachhaltiger Tourismus", "Digitale Verwaltung",
        "Das autofreie Viertel", "Chancengleichheit", "Kunst im öffentlichen Raum",
        "Freiwilliges Engagement", "Gesundheit im Alltag", "Verbraucherschutz",
        "Berufliche Neuorientierung", "Regionale Ernährung", "Inklusive Freizeitangebote",
        "Mobilität auf dem Land", "Klimafreundliches Bauen", "Medienkompetenz",
      ]
    case .C1:
      return [
        "Zugang zu Bildung", "Stadtentwicklung", "Flexible Arbeitszeiten",
        "Wissenschaftskommunikation", "Soziale Mobilität", "Vertrauen in Medien",
        "Pflege im Wandel", "Mehrsprachigkeit", "Energieverbrauch", "Bürgerbeteiligung",
        "Digitale Teilhabe", "Jugendkultur", "Ländliche Infrastruktur", "Gesundheitsvorsorge",
        "Vereinbarkeit von Beruf und Familie", "Entscheidungen im Team",
      ]
    case .C2:
      return [
        "Deutungshoheit im Netz", "Intergenerationelle Gerechtigkeit", "Institutionelles Vertrauen",
        "Erinnerungskultur", "Wandel des Leistungsbegriffs", "Ökonomisierung der Pflege",
        "Sprachliche Ausgrenzung", "Kulturelle Aneignung", "Teilhabe im öffentlichen Raum",
        "Anonymität im Netz", "Demokratische Legitimation", "Kanonbildung", "Wertewandel",
        "Ethische Urteilsbildung", "Wahrnehmung sozialer Ungleichheit",
        "Grenzen der Selbstbestimmung",
      ]
    }
  }

  private var weekday: String {
    ["Montag", "Dienstag", "Mittwoch", "Donnerstag", "Freitag", "Samstag"][number % 6]
  }
  private var hour: Int { 9 + (number * 3 + cycle) % 10 }
  private var room: Int { 1 + (number * 5 + cycle) % 14 }
  private var fee: Int { 8 + (number * 7 + cycle) % 25 }
  private var place: String {
    [
      "Bremen", "Kiel", "Leipzig", "Bonn", "Hamburg", "Mainz", "Dresden", "Berlin", "Münster",
      "Potsdam", "Köln",
    ][number % 11]
  }
  private var contact: String {
    [
      "Frau Roth", "Herr Kaya", "Frau Kern", "Herr Winter", "Frau Wolf", "Herr Berger",
      "Frau Braun",
    ][number % 7]
  }
  private var channel: String {
    ["per E-Mail", "telefonisch", "über die App", "persönlich im Büro", "über die Website"][
      number % 5]
  }
  private var otherChannel: String { channel == "telefonisch" ? "per E-Mail" : "telefonisch" }

  // Question, correct answer, two distractors. Always keep the alternatives
  // attached to the original passage, even when the display order rotates.
  private struct Fact {
    let line, question, right, wrong, third: String
    init(_ line: String, _ q: String, _ a: String, _ b: String, _ c: String) {
      self.line = line
      question = q
      right = a
      wrong = b
      third = c
    }
    func choice(_ turn: Int, _ seed: Int) -> ListeningQuestion {
      let i = seed % 3
      let items = [right, wrong, third]
      return .choice(
        turn, question, items[(3 - i) % 3], items[(4 - i) % 3], items[(5 - i) % 3], answer: i)
    }
  }

  private var time: Fact {
    Fact(
      "Im Programm steht noch \(hour - 1) Uhr. Wir beginnen am \(weekday) aber erst um \(hour) Uhr.",
      "Wann geht es los?", "Um \(hour) Uhr", "Um \(hour - 1) Uhr", "Um \(hour + 1) Uhr")
  }
  private var location: Fact {
    Fact(
      "Raum \(room + 1) ist besetzt. Wir treffen uns in Raum \(room).",
      "Wo ist der Treffpunkt?", "Raum \(room)", "Raum \(room + 1)", "Raum \(room + 2)")
  }
  private var payment: Fact {
    Fact(
      "Der normale Preis ist \(fee) Euro. Schüler zahlen drei Euro weniger.",
      "Wie viel zahlen Schüler?", "\(fee - 3) Euro", "\(fee) Euro", "\(fee + 3) Euro")
  }
  private var signup: Fact {
    Fact(
      "Bitte melden Sie sich ausschließlich \(channel) an. Andere Anmeldungen können wir nicht berücksichtigen.",
      "Wie kann man sich anmelden?", channel, otherChannel, "per Post")
  }
  private var policy: Fact {
    let policies = [
      Fact(
        "Wer sich bis zum Vortag abmeldet, erhält das Geld zurück. Danach ist nur eine Gutschrift möglich.",
        "Was bekommt man bei einer Absage am selben Tag?", "Eine Gutschrift",
        "Den vollen Betrag in bar", "Gar nichts"),
      Fact(
        "Die Gebühr schließt das Material ein. Das Mittagessen zahlen die Teilnehmenden selbst.",
        "Was wird gesondert berechnet?", "Die Verpflegung", "Das Material", "Die Raummiete"),
      Fact(
        "Sollten alle Plätze vergeben sein, führen wir eine Warteliste. Frei werdende Plätze vergeben wir in der Reihenfolge der Anmeldungen.",
        "Wer rückt zuerst nach?", "Wer sich zuerst angemeldet hat", "Wer am nächsten wohnt",
        "Wer zuerst bezahlt"),
      Fact(
        "Eine Bescheinigung stellen wir nur auf Anfrage aus. Eine gesonderte Gebühr fällt dafür nicht an.",
        "Was gilt für die Bescheinigung?", "Man muss sie anfordern.", "Sie kostet extra.",
        "Alle erhalten sie automatisch."),
      Fact(
        "Die erste Einheit ist für alle verbindlich. Bei den übrigen Treffen können Sie zwischen zwei Gruppen wählen.",
        "Wann hat man keine Wahl?", "Beim ersten Treffen", "Bei jedem Treffen",
        "Bei der letzten Einheit"),
      Fact(
        "Die Unterlagen stehen erst nach dem Termin zum Download bereit. Gedruckte Exemplare werden nicht mehr verschickt.",
        "Wie erhält man die Unterlagen?", "Anschließend online", "Vorher per Post",
        "Am Eingang auf Papier"),
      Fact(
        "Die Teilnahme lässt sich auf eine andere Person übertragen, sofern uns deren Name vorher mitgeteilt wird.",
        "Was muss man bei einer Vertretung tun?", "Den Namen vorher melden", "Erneut zahlen",
        "Einen neuen Kurs buchen"),
    ]
    return policies[(number + cycle) % policies.count]
  }
  private var study: [Fact] {
    let method = [
      Fact(
        "Befragt wurde, wer sich auf unseren Aufruf hin meldete. Gerade Menschen mit ausgeprägten Ansichten dürften dabei überrepräsentiert sein.",
        "Was erschwert die Verallgemeinerung?", "Die Selbstselektion der Befragten",
        "Das Fehlen jeglicher Meinungsäußerung", "Ein vorgeschriebenes Mindestalter"),
      Fact(
        "Die Daten beruhen auf rückblickenden Selbstauskünften. Dass heutige Überzeugungen den Blick auf frühere Entscheidungen färben, ist nicht auszuschließen.",
        "Was könnte die Antworten verzerrt haben?", "Der Einfluss der Gegenwart auf Erinnerungen",
        "Eine unverständliche Übersetzung", "Die Bezahlung der Interviewer"),
      Fact(
        "Obwohl wir alle Altersgruppen eingeladen hatten, ließen sich kaum Personen unter dreißig gewinnen. Eine nachträgliche Gewichtung gleicht das nur bedingt aus.",
        "Welche Einschränkung bleibt bestehen?", "Eine Altersgruppe ist unterrepräsentiert.",
        "Es wurde keine Gewichtung vorgenommen.", "Die Altersgrenze war vorgegeben."),
      Fact(
        "Die Vergleichsgruppe stammte aus einer einzigen Gemeinde. Regionale Besonderheiten könnten somit fälschlich als allgemeiner Trend erscheinen.",
        "Wo liegt das methodische Problem?", "Im räumlich begrenzten Vergleich",
        "In der Vielzahl der Gemeinden", "Im Verzicht auf Vergleichsdaten"),
      Fact(
        "Wir haben die Befragung auf ein digitales Verfahren umgestellt. Inwieweit die Abweichung gegenüber dem Vorjahr auf den Wechsel des Mediums zurückgeht, bleibt offen.",
        "Was beeinträchtigt den Zeitvergleich?", "Ein Wechsel der Erhebungsmethode",
        "Ein vorzeitiger Abbruch", "Die fehlende Vorjahreserhebung"),
    ]
    let outlook = [
      Fact(
        "Wir wollen dieselben Personen erneut befragen. Nur so lassen sich individuelle Veränderungen von Verschiebungen in der Zusammensetzung der Gruppe unterscheiden.",
        "Wozu dient die nächste Erhebung?", "Der Beobachtung individueller Entwicklungen",
        "Dem Austausch aller Befragten", "Der sofortigen Veröffentlichung"),
      Fact(
        "Ergänzende Einzelgespräche sollen die Motive hinter den Zahlen erschließen. Statistische Repräsentativität streben wir damit ausdrücklich nicht an.",
        "Was sollen die Interviews leisten?", "Hintergründe nachvollziehbar machen",
        "Die Stichprobe repräsentativ machen", "Die Statistik vollständig ersetzen"),
      Fact(
        "Erst ein Abgleich mit unabhängig erhobenen Daten wird zeigen, ob sich das Muster auch außerhalb unseres Projekts nachweisen lässt.",
        "Was steht noch aus?", "Eine unabhängige Gegenprüfung", "Eine Korrektur der Fragestellung",
        "Die Auswahl des ersten Standorts"),
      Fact(
        "Bevor wir eine Empfehlung aussprechen, möchten wir die Deutung der Ergebnisse mit Betroffenen erörtern. Diese sollen auch widersprechen können.",
        "Welche Rolle ist den Betroffenen zugedacht?",
        "Sie sollen die Interpretation kritisch prüfen.", "Sie finanzieren die Studie.",
        "Sie erhalten nur den Abschlussbericht."),
    ]
    let baseline =
      level == .C2
      ? Fact(
        "Die auf den ersten Blick einhellige Zustimmung zerfiel, sobald die abstrakte Zielsetzung an konkreten Maßnahmen gemessen wurde. Der vermeintliche Konsens war also an eine Voraussetzung geknüpft, die öffentlich kaum zur Sprache kam.",
        "Worauf beruhte der Eindruck der Einigkeit?", "Auf der Unbestimmtheit der Ziele",
        "Auf einer verbindlichen Übereinkunft", "Auf der erfolgreichen Umsetzung")
      : Fact(
        "Zufriedene Personen berichteten häufiger von eigener Beteiligung. Welche der beiden Größen die andere beeinflusst, lässt sich aus dieser Momentaufnahme allerdings nicht ableiten.",
        "Welche Aussage erlauben die Daten?", "Ein Zusammenhang ist erkennbar.",
        "Beteiligung ist nachweislich die Ursache.", "Zufriedenheit schließt Beteiligung aus.")
    let findings = [
      baseline,
      Fact(
        "Obwohl der Mittelwert nahezu unverändert blieb, gingen die Urteile der verschiedenen Gruppen erheblich weiter auseinander. Wer nur den Durchschnitt betrachtet, übersieht diese Polarisierung.",
        "Was verdeckt der konstante Durchschnitt?", "Die zunehmenden Gegensätze zwischen Gruppen",
        "Eine einheitliche Meinungsänderung", "Einen starken Rückgang der Teilnehmerzahl"),
      Fact(
        "Die viel zitierte Verdopplung betrifft den Anteil der ausdrücklich ablehnenden Stimmen. Von einem Umschwung kann bei einem Anstieg von zwei auf vier Prozent allerdings kaum die Rede sein.",
        "Weshalb relativiert die Leitung die Schlagzeile?", "Der Ausgangswert war sehr klein.",
        "Es gab keine Zunahme.", "Die Mehrheit lehnte den Vorschlag ab."),
      Fact(
        "Auffällig war die Diskrepanz zwischen erklärter Bereitschaft und tatsächlichem Verhalten. Die Zustimmung zu einem Vorhaben sagt offenbar wenig darüber aus, ob man selbst Zeit dafür aufbringt.",
        "Was folgt aus den Beobachtungen?", "Befürwortung garantiert kein Engagement.",
        "Beteiligung ist stets von Dauer.", "Die Befragten lehnten das Projekt ab."),
      Fact(
        "Befragte, die dieselbe Maßnahme unter einer anderen Bezeichnung kennengelernt hatten, bewerteten sie deutlich günstiger. Die Wortwahl dürfte die Resonanz somit mitgeprägt haben.",
        "Was beeinflusste offenbar das Urteil?", "Die sprachliche Darstellung",
        "Der Preis einer Maßnahme", "Ein geänderter Zeitplan"),
      Fact(
        "Der vermeintliche Generationeneffekt verschwand, sobald die Lebensumstände berücksichtigt wurden. Ob sich jemand in Ausbildung befand, erwies sich als aussagekräftiger als das Alter.",
        "Welcher Faktor war aufschlussreicher?", "Die aktuelle Lebenssituation",
        "Das Geburtsjahr allein", "Die Zahl der Angehörigen"),
    ]
    let finding = findings[(number + cycle) % findings.count]
    return [method[number % method.count], finding, outlook[(number + cycle) % outlook.count]]
  }

  private var parts: [Fact] {
    if level == .C1 || level == .C2 { return study }
    if level == .A1 { return [time, location, payment] }
    if level == .A2 { return [payment, time, location] }
    if track.job { return [signup, policy, time] }
    return [policy, signup, payment]
  }
  private var intro: String {
    switch level {
    case .A1, .A2:
      return
        "Am \(weekday) gibt es in \(place) einen Kurs zum Thema „\(topic)“. \(contact) leitet den Kurs."
    case .B1:
      return
        "Das Stadtteilzentrum in \(place) lädt zur Reihe „\(topic)“ ein. Die Leitung übernimmt \(contact). Der erste Termin ist am \(weekday)."
    case .B2 where track.job:
      return
        "Mitteilung an die Belegschaft in \(place) zum Thema „\(topic)“. Für die interne Fortbildung am \(weekday) übernimmt \(contact) die Koordination."
    case .B2:
      return
        "Die Stadt \(place) hat die Veranstaltungsreihe „\(topic)“ trotz anfänglicher Bedenken verlängert. \(contact) koordiniert das Angebot, das am \(weekday) in die nächste Runde geht."
    case .C1:
      return
        "Das in \(place) ansässige Forschungsteam hat am \(weekday) die Studie „\(topic)“ vorgestellt. Die Projektleitung erläutert, wie belastbar die Ergebnisse sind."
    case .C2:
      return
        "Anlässlich der in \(place) am \(weekday) vorgestellten Untersuchung „\(topic)“ nimmt die Projektleitung zu der Frage Stellung, inwieweit die öffentliche Lesart der empirischen Grundlage gerecht wird."
    }
  }

  private var assignment: String {
    let task: [String]
    switch level {
    case .A1:
      task = [
        "Laden Sie Kim ein. Nennen Sie den Tag und den Ort.",
        "Fragen Sie nach dem Preis und der Uhrzeit.",
        "Sagen Sie ab. Nennen Sie einen Grund und einen anderen Tag.",
      ]
    case .A2:
      task = [
        "Sie kommen später. Schreiben Sie der Kursleitung, warum und wann Sie da sind.",
        "Fragen Sie nach freien Plätzen und erklären Sie, warum Sie den Kurs besuchen möchten.",
        "Bitten Sie eine Freundin mitzukommen. Vereinbaren Sie einen Treffpunkt und eine Uhrzeit.",
      ]
    case .B1:
      task = [
        "Sie haben den ersten Termin verpasst. Entschuldigen Sie sich, erklären Sie die Situation und bitten Sie um die Unterlagen.",
        "Schreiben Sie einem Freund, was Ihnen gefallen hat und was Sie ändern würden. Laden Sie ihn ein.",
        "Verfassen Sie einen kurzen Kommentar. Begründen Sie Ihre Meinung und nennen Sie ein Beispiel.",
      ]
    case .B2 where track.job:
      task = [
        "Schreiben Sie im Firmenforum zur verpflichtenden Teilnahme. Schildern Sie Folgen für die Schichtplanung und schlagen Sie eine faire Regelung vor.",
        "Ein Kollege hat keine Einladung erhalten. Antworten Sie ihm höflich, klären Sie die Ursache und bieten Sie eine konkrete Lösung an.",
        "Bitten Sie die Teamleitung um Freistellung. Erläutern Sie den Nutzen für den Betrieb und regeln Sie Ihre Vertretung.",
        "Beziehen Sie im Intranet Stellung zur Durchführung außerhalb der Arbeitszeit. Berücksichtigen Sie einen Einwand und schlagen Sie einen Ausgleich vor.",
      ]
    case .B2:
      task = [
        "Beschweren Sie sich schriftlich über die Organisation. Vergleichen Sie die Ankündigung mit Ihrer Erfahrung, beschreiben Sie die Folgen und formulieren Sie eine Forderung.",
        "Bitten Sie die Stadt um weitere Informationen zu Ablauf und Kosten. Erläutern Sie Ihr Interesse und fragen Sie nach einer Alternative.",
        "Ihre Anmeldung wurde übersehen. Schildern Sie in einer formellen E-Mail den Ablauf, belegen Sie Ihre Anmeldung und schlagen Sie eine Lösung vor.",
      ]
    case .C1:
      task = [
        "Erörtern Sie die Aussagekraft der Studie. Diskutieren Sie eine methodische Schwäche und begründen Sie eine Empfehlung.",
        "Verfassen Sie einen Kommentar für eine Hochschulzeitung. Stellen Sie die Befunde dar und wägen Sie zwei mögliche Deutungen ab.",
        "Skizzieren Sie eine Folgestudie. Formulieren Sie eine Hypothese und rechtfertigen Sie Ihre Wahl der Methode.",
      ]
    case .C2:
      task = [
        "Verfassen Sie einen pointierten Essay über die Kluft zwischen öffentlicher Wahrnehmung und Befund. Antizipieren Sie eine Gegenposition.",
        "Rezensieren Sie die Studie für ein Fachpublikum. Trennen Sie methodische Vorbehalte von normativen Einwänden.",
        "Entwerfen Sie eine Replik auf die Behauptung, die Studie rechtfertige unmittelbare politische Maßnahmen. Differenzieren Sie zwischen Evidenz und Werturteil.",
      ]
    }
    return task[(number + cycle) % task.count]
  }

  var speaking: SpeakingTopic {
    let move: SpeakingTopic.Move
    let task: String
    switch level {
    case .A1:
      move = .request
      task = "Sie möchten teilnehmen. Fragen Sie nach der Uhrzeit und dem Preis."
    case .A2:
      move = .plan
      task =
        "Laden Sie einen Freund ein. Schlagen Sie einen Treffpunkt vor und vereinbaren Sie eine Uhrzeit."
    case .B1:
      move = .narrate
      task =
        "Sie haben teilgenommen. Erzählen Sie von einer Erfahrung und erklären Sie, wem Sie den Kurs empfehlen."
    case .B2 where track.job:
      move = .negotiate
      task =
        "Die Fortbildung fällt in Ihre Schicht. Besprechen Sie mit der Teamleitung eine Vertretung und schlagen Sie eine Alternative vor."
    case .B2:
      move = .discuss
      task =
        "Soll die Stadt dieses Angebot finanzieren? Begründen Sie Ihren Standpunkt mit einem Beispiel und gehen Sie auf einen Einwand ein."
    case .C1, .C2:
      move = .present
      task =
        "Skizzieren Sie die gesellschaftliche Relevanz des Themas. Wägen Sie zwei Perspektiven ab und benennen Sie Grenzen Ihrer Argumentation."
    }
    let alternate: String
    switch level {
    case .A1: alternate = "Fragen Sie, wo der Kurs stattfindet und was Sie mitbringen sollen."
    case .A2:
      alternate =
        "Sie müssen früher gehen. Vereinbaren Sie mit einer Freundin, wie Sie die verpassten Informationen bekommen."
    case .B1:
      alternate =
        "Berichten Sie über ein Problem beim ersten Treffen. Wie haben Sie es gelöst und was würden Sie heute anders machen?"
    case .B2 where track.job:
      alternate =
        "Eine Kollegin möchte online teilnehmen. Handeln Sie mit der Kursleitung eine praktikable Lösung für den Betrieb aus."
    case .B2:
      alternate =
        "Sollten auch Jugendliche kostenlos teilnehmen dürfen? Nennen Sie Vorteile und mögliche Schwierigkeiten und schlagen Sie eine Regelung vor."
    case .C1, .C2:
      alternate =
        "Erläutern Sie, wie eine Schlagzeile über diese Studie das öffentliche Urteil prägen könnte. Formulieren Sie eine differenzierte Alternative."
    }
    return SpeakingTopic(
      "Sprechen", title, level == .A1 || level == .A2 ? 30 : 90, move,
      intro + " " + ((number + cycle).isMultiple(of: 2) ? task : alternate))
  }
  var examTitle: String { topic }
  var examWriting: String { assignment }
  var examReading: [ListeningQuestion] {
    parts.enumerated().map { $0.element.choice($0.offset + 1, number + $0.offset * 2) }
  }
  var examEvidence: [String] { parts.map(\.line) }
  // Separate situations keep the reading passage from giving away the audio answers.
  var examAudio: ListeningDialogue { DailyCourse(track: track, number: number + 7).dialogue }

  var lesson: Lesson {
    let facts = parts
    let reading = facts[(number + cycle) % facts.count]
    let heard = facts[(number + cycle + 1) % facts.count]
    let text = ([intro] + facts.map(\.line)).joined(separator: " ")
    let audio = "\(intro) \(heard.line)"
    return Lesson(
      title, text, reading.question, reading.right, reading.wrong, reading.line,
      audio, heard.question, heard.right, heard.third, text + "\n\n" + assignment, assignment)
  }

  private var team: ListeningDialogue {
    let names = ["Anna", "Fatma", "Luis", "Tom", "Mia"]
    let jobs = [
      "Getränke", "Fotos", "Musik", "Einladungen", "Fahrkarten", "Blumen", "Brot", "Teller",
    ]
    let selected = names.indices.map { jobs[(number + $0 * 3 + cycle) % jobs.count] }
    let turns = [
      "Wer hilft uns am \(weekday) beim Kurs „\(topic)“ in \(place)?",
      "Anna kümmert sich um \(selected[0]). Fatma ist für \(selected[1]) zuständig.",
      "Und was ist mit Luis? Kann er kommen?",
      "Ja, er hat Zeit. Luis übernimmt \(selected[2]).",
      "Dann bleiben noch Tom und Mia.",
      "Genau. Tom sorgt für \(selected[3]) und Mia kümmert sich um \(selected[4]).",
    ]
    let pairs = names.indices.map { ([2, 2, 4, 6, 6][$0], names[$0], selected[$0]) }
    let yes = number.isMultiple(of: 2)
    let extra: [ListeningQuestion] = [
      .statement(2, yes, "Anna kümmert sich um \(selected[yes ? 0 : 1])."),
      Fact(turns[5], "Was übernimmt Mia?", selected[4], selected[3], selected[2]).choice(6, number),
    ]
    return .matching(
      title, turns: turns, pairs: pairs, extras: jobs.filter { !selected.contains($0) },
      alternatives: extra)
  }

  private var interview: ListeningDialogue {
    let free = number.isMultiple(of: 2)
    let inPerson = (number + cycle) % 3 != 0
    let supported = (number + cycle) % 5 < 3
    let starts = (number + cycle) % 7 < 4
    let turns = [
      "Willkommen im Stadtradio \(place). Sie organisieren die Reihe „\(topic)“. Wie kam die Idee zustande?",
      free
        ? "Die Idee stammt aus einer Bürgerinitiative. Die Stadt stellte zunächst nur die Räume. Das erste Treffen fand schon vor zwei Jahren statt."
        : "Der Anstoß kam vom Kulturamt. Die Bürgerinitiative ist später dazugekommen. Angefangen haben wir erst vor einem halben Jahr.",
      "Wie sieht das nächste Treffen am \(weekday) aus?",
      inPerson
        ? "Wir treffen uns diesmal alle vor Ort. Den Vortrag zeichnen wir aber auf, sodass man ihn später im Netz ansehen kann."
        : "Das Treffen findet ausschließlich online statt. Aus Datenschutzgründen dürfen wir diesmal keine Aufzeichnung anbieten.",
      "Wer trägt die Kosten?",
      supported
        ? "Eine Stiftung übernimmt die Hälfte. Den Rest decken wir durch Beiträge der Teilnehmenden. Für Studierende gibt es eine Ermäßigung."
        : "Die Stiftung hat ihren Zuschuss gestrichen. Nun müssen die Beiträge die Kosten vollständig decken. Für Studierende bleibt der Preis trotzdem ermäßigt.",
      "Was müssen Interessierte bei der Anmeldung beachten?",
      "Wir nehmen höchstens \(fee) Personen auf. Die Anmeldung ist nur \(channel) möglich. Danach verschicken wir an alle eine schriftliche Bestätigung.",
      "Und wie geht es im nächsten Jahr weiter?",
      starts
        ? "Zwei weitere Termine sind bereits fest vereinbart. Eine Umfrage soll zeigen, ob es darüber hinaus Bedarf für eine Abendgruppe gibt."
        : "Ob es weitergeht, steht noch nicht fest. Wir werten gerade eine Umfrage aus. Eine Abendgruppe wird es auf jeden Fall nicht geben.",
    ]
    let items: [ListeningQuestion] = [
      .statement(2, free, "Der Vorschlag kam aus der Bevölkerung."),
      .statement(2, !free, "Die Reihe gibt es seit weniger als einem Jahr."),
      .statement(4, !inPerson, "Am \(weekday) nimmt man von zu Hause aus teil."),
      .statement(4, inPerson, "Man kann den Vortrag später online abrufen."),
      .statement(6, supported, "Eine Stiftung beteiligt sich an der Finanzierung."),
      .statement(6, false, "Studierende müssen den vollen Preis zahlen."),
      .statement(8, free, "Die Obergrenze liegt bei \(fee + (free ? 0 : 5)) Personen."),
      .statement(8, true, "Die Anmeldung wird schriftlich bestätigt."),
      .statement(10, starts, "Für das kommende Jahr sind bereits Termine gesichert."),
      .statement(10, !starts, "Ein Angebot am Abend ist ausgeschlossen."),
      signup.choice(8, number),
    ]
    return .init(title, turns: turns, questions: items)
  }

  var dialogue: ListeningDialogue {
    let recording: ListeningDialogue
    let yes = (number + cycle).isMultiple(of: 2)
    switch level {
    case .A1:
      recording = .init(
        title,
        turns: [
          "Ich möchte zum Kurs „\(topic)“ in \(place). Wann beginnt der Kurs?",
          time.line, "Ist der Kurs wieder in Raum \(room+1)?", location.line,
          "Und was kostet der Kurs?", payment.line,
        ],
        questions: [
          time.choice(2, number),
          yes ? location.choice(4, number + 2) : payment.choice(6, number + 1),
        ])
    case .A2: recording = team
    case .B1:
      recording = .init(
        title,
        turns: [
          "Warst du beim Stadtteilzentrum in \(place)? Mich interessiert die Reihe „\(topic)“.",
          "Ja. \(contact) leitet die Reihe. Es geht am \(weekday) los.",
          "Kann ich mich einfach per Post anmelden?", signup.line,
          "Bekommen Schüler eine Ermäßigung?", payment.line,
          "Hat sich bei der Organisation etwas geändert?", policy.line,
        ],
        questions: [
          .statement(2, yes, "Die Reihe startet am \(yes ? weekday : "Sonntag")."),
          .statement(4, false, "Eine Anmeldung per Brief ist möglich."),
          .statement(4, !yes, "Die Anmeldung erfolgt \(yes ? otherChannel : channel)."),
          .statement(6, true, "Für Schüler ist die Teilnahme günstiger."),
          .statement(6, yes, "Der reguläre Preis beträgt \(yes ? fee : fee - 3) Euro."),
          policy.choice(8, number),
        ])
    case .B2 where track.job:
      recording = .init(
        title,
        turns: [
          "Ich komme wegen der internen Fortbildung zum Thema „\(topic)“ in \(place). Bleibt es bei der angekündigten Uhrzeit?",
          time.line, "Wie soll ich mich anmelden?", signup.line,
          "Gibt es sonst noch etwas zu beachten?", policy.line,
        ],
        questions: [
          .statement(
            2, yes,
            yes
              ? "Der Beginn verschiebt sich um eine Stunde."
              : "Die Fortbildung fängt früher an als angekündigt."),
          policy.choice(6, number), signup.choice(4, number + 2),
        ])
    case .B2: recording = interview
    case .C1, .C2:
      let facts = study
      recording = .init(
        title,
        turns: [
          "Sie haben die Studie „\(topic)“ in \(place) vorgestellt. Wo liegen die methodischen Grenzen?",
          facts[0].line,
          "Was hat die Öffentlichkeit aus Ihrer Sicht zu schnell als gesichert angesehen?",
          facts[1].line,
          "Wie wollen Sie diese Unsicherheiten in der nächsten Projektphase aufgreifen?",
          facts[2].line,
        ],
        questions: facts.indices.map { facts[$0].choice(2 * ($0 + 1), number + $0 + cycle * $0) })
    }
    return ListeningFormat(track: track).exercise(recording)
  }
}

enum Skill: String, CaseIterable {
  case read = "Lesen"
  case listen = "Hören"
  case write = "Schreiben"
  case speak = "Sprechen"
  var icon: String {
    switch self {
    case .read: return "book.fill"
    case .listen: return "headphones"
    case .write: return "pencil.line"
    case .speak: return "bubble.left.and.bubble.right.fill"
    }
  }
  var info: String {
    switch self {
    case .read: return "Metinden kanıt bul"
    case .listen: return "Diyalogları dinle ve soruları yanıtla"
    case .write: return "Taslağını oluştur"
    case .speak: return "Konuş, iki soruyu yanıtla ve geri bildirim al"
    }
  }
}

extension ProgressBook {
  // Persisted task IDs stay independent of the display language.
  static let dailyGoals = ["daily"] + Skill.allCases.map(\.rawValue)
  var needsActiveRecall: Bool { attempts > 0 && Double(hits) / Double(attempts) < 0.75 }
  var completedGoalCount: Int { tasks.intersection(Self.dailyGoals).count }
  var nextGoal: String? { Self.dailyGoals.first { !tasks.contains($0) } }
}

struct PlanDay {
  enum Focus: Equatable { case skill(Skill), mock, light, mistakes }
  let offset: Int
  let focus: Focus
}

extension ProgressBook {
  func examPlan(remaining: Int) -> [PlanDay] {
    guard remaining >= 0 else { return [] }
    let skills = Skill.allCases.filter { !tasks.contains($0.rawValue) }
      + Skill.allCases.filter { tasks.contains($0.rawValue) }
    var next = 0
    return (0...min(remaining, 6)).map { offset in
      let left = remaining - offset
      let focus: PlanDay.Focus
      if left <= 1 { focus = .light }
      else if offset == 0 && !missed.isEmpty { focus = .mistakes }
      else if left == 2 || left % 7 == 0 { focus = .mock }
      else {
        focus = .skill(skills[next % skills.count])
        next += 1
      }
      return PlanDay(offset: offset, focus: focus)
    }
  }
}
