import Foundation

/// A submission check for practice drafts, not an exam grade.
enum WritingCheck {
  static func issue(_ text: String, level: Level) -> String? {
    let minimum: Int
    switch level {
    case .A1: minimum = 5
    case .A2: minimum = 8
    case .B1: minimum = 12
    case .B2: minimum = 18
    case .C1, .C2: minimum = 25
    }
    let words = text.lowercased().split { !$0.isLetter }.map(String.init)
    guard words.count >= minimum else {
      return L("Biraz daha ayrıntı ekle. Bu alıştırmada en az {0} kelime yaz.", minimum)
    }
    let distinct = Set(words)
    guard distinct.count >= minimum / 2 + 1,
      (Dictionary(grouping: words, by: { $0 }).values.map(\.count).max() ?? 0) * 2 <= words.count
    else {
      return L("Aynı kelimeleri tekrarlamak yerine birkaç farklı cümle yaz.")
    }
    let signals = Set(
      "ich sie wir du mich mein meine meiner meinen unser unsere uns ihr ihnen ihre ihren ihnen dir dich mir dein er es man die der das ein eine einem einen den dem des zu zum zur mit über an am im in für von aus auf und oder aber auch ist sind war habe hat haben bin bist nicht kann können möchte würde wird muss bitte danke sehr hallo liebe lieber geehrte geehrter grüße grüsse gern weil dass wenn um bis bei nach wie wo wann morgen heute kommen kommt treffen"
        .split(separator: " ").map(String.init))
    guard distinct.intersection(signals).count >= (level == .A1 ? 1 : 2) else {
      return L("Almanca cümleleri tanıyamadım. Özne ve fiil içeren bir cümleyle başla.")
    }
    return nil
  }
}

struct WritingAssessment {
  let count: Int
  let issue: String?
  let signals: [GrammarSignal]
  let found: [String]
  let missing: [String]
  let needsPunctuation: Bool

  init(prompt: String, draft: String, level: Level) {
    let words = draft.lowercased().split { !$0.isLetter }
    count = words.count
    let copy =
      !prompt.isEmpty
      && draft.trimmingCharacters(in: .whitespacesAndNewlines).caseInsensitiveCompare(prompt)
        == .orderedSame
    issue =
      copy
      ? L("Görev metnini kendi cümlelerinle yanıtla.") : WritingCheck.issue(draft, level: level)
    signals = GrammarSignal.detect(draft)
    needsPunctuation = !words.isEmpty && !draft.contains { ".!?".contains($0) }
    var hits = [String]()
    var gaps = [String]()
    for (cue, example) in Self.points(prompt) {
      let stems = cue.split(separator: " ")
      if !copy, let word = words.first(where: { token in stems.contains { token.hasPrefix($0) } }) {
        hits.append(String(word))
      } else {
        gaps.append(example)
      }
    }
    found = hits
    missing = gaps
  }

  // German sentence starters illustrate the requested points, without grading meaning.
  static func points(_ prompt: String) -> [(String, String)] {
    let reason = ("weil denn daher deshalb wegen grund leider aufgrund", "Das liegt daran, dass …")
    let proposal = ("vorsch schlag könnt alternativ lösung biete würde", "Ich schlage vor, dass …")
    let day = (
      "montag dienstag mittwoch donnerstag freitag samstag sonntag morgen heute", "Am Samstag …"
    )
    let time = ("uhr halb viertel mittag wann", "Um zehn Uhr …")
    let place = ("bahnhof bei park vor treff café haus schule", "Wir treffen uns vor …")
    let price = ("preis kost euro viel gebühr", "Wie viel kostet …?")
    let invite = ("lade komm einlad lust", "Hast du Lust, …?")
    let view = ("find meinung denke ansicht glaube halte", "Meiner Ansicht nach …")
    let evidence = ("studie ergebnis befund daten zeig umfrage", "Die Daten zeigen, dass …")
    let objection = ("aber jedoch dagegen einwand zwar allerdings dennoch", "Allerdings …")
    switch prompt {
    case let p where p.contains("Frau Urban"):
      return [("entschuldig bedauer leid", "Bitte entschuldigen Sie …"),
              ("etikett vertausch verwechsl", "Die Etiketten wurden …"),
              ("kurier austausch abhol", "Unser Kurier …"),
              ("eingang zugang tür", "Welcher Eingang ist geöffnet?"),
              ("rabatt nachlass", "Zum gewünschten Preisnachlass …")]
    case let p where p.contains("Frau Lenz"):
      return [("rückfahrt abholung doppelt", "Die Abholung wurde …"),
              ("aufbau pauschale angebot", "Laut Angebot …"),
              ("rechnung korrig reduz", "Eine korrigierte Rechnung …"),
              ("frist zahl überweis", "Bitte warten Sie mit der Zahlung …")]
    case let p where p.contains("Wählen Sie A oder B"):
      return [view, reason, objection, ("beispiel etwa", "Zum Beispiel …")]
    case let p where p.contains("keine Einladung"):
      return [
        ("hallo geehrt liebe guten entschuldig leid", "Guten Tag, es tut mir leid, dass …"),
        (
          "weil denn fehler adresse grund spam versehentlich wegen deshalb",
          "Die Adresse war leider falsch."
        ),
        (
          "send schick leite anhang erneut weiterleit", "Ich sende Ihnen die Einladung noch einmal."
        ),
      ]
    case let p where p.contains("Kim"): return [invite, day, place]
    case let p where p.contains("Preis und der Uhrzeit"): return [price, time]
    case let p where p.contains("Sagen Sie ab"):
      return [("absag nicht leider", "Leider kann ich nicht …"), reason, day]
    case let p where p.contains("später"): return [reason, time]
    case let p where p.contains("freien Plätzen"):
      return [("platz plätz frei", "Gibt es noch freie Plätze?"), reason]
    case let p where p.contains("mitzukommen"): return [invite, place, time]
    case let p where p.contains("verpasst"):
      return [
        ("leid entschuldig", "Bitte entschuldigen Sie …"), reason,
        ("unterlag dokument", "Könnten Sie mir die Unterlagen schicken?"),
      ]
    case let p where p.contains("gefallen"):
      return [("gefall schön toll gut", "Mir hat … gefallen."), proposal, invite]
    case let p where p.contains("kurzen Kommentar"):
      return [view, reason, ("beispiel etwa", "Zum Beispiel …")]
    case let p where p.contains("Firmenforum"):
      return [view, ("schicht plan folge", "Für die Schichtplanung bedeutet das …"), proposal]
    case let p where p.contains("Freistellung"):
      return [
        ("frei bitte", "Ich bitte um Freistellung …"),
        ("betrieb team nutzen vorteil", "Unser Betrieb profitiert …"),
        ("vertret übernehm spring", "Meine Vertretung übernimmt …"),
      ]
    case let p where p.contains("Intranet"):
      return [view, objection, ("ausgleich zeit frei stunden", "Als Ausgleich …")]
    case let p where p.contains("Organisation"):
      return [
        ("angekünd versproch ankünd", "Angekündigt war …"),
        ("folge daher deshalb dadurch", "Dadurch …"),
        ("ford erstat bitte", "Ich bitte um Erstattung …"),
      ]
    case let p where p.contains("Stadt um"):
      return [("ablauf beginn", "Wie läuft … ab?"), price, reason, proposal]
    case let p where p.contains("übersehen"):
      return [
        ("anmeld angemeld", "Ich habe mich am … angemeldet."),
        ("anhang beleg bestätig", "Im Anhang finden Sie …"), proposal,
      ]
    case let p where p.contains("Aussagekraft"):
      return [
        evidence, ("methode stichprobe schwäche", "Die Stichprobe ist …"),
        ("empfehl sollte", "Ich empfehle daher …"),
      ]
    case let p where p.contains("Hochschulzeitung"):
      return [
        evidence, ("einerseits einer zunächst", "Einerseits …"),
        ("andererseits auch alternativ", "Andererseits …"),
      ]
    case let p where p.contains("Folgestudie"):
      return [
        ("hypothese vermut erwarte", "Ich vermute, dass …"),
        ("method befrag untersuch", "Zur Prüfung eignet sich …"), reason,
      ]
    case let p where p.contains("Essay"):
      return [("wahrnehm öffentlich", "In der Öffentlichkeit …"), evidence, objection]
    case let p where p.contains("Rezensieren"):
      return [
        evidence, ("method stichprobe", "Methodisch …"),
        ("norm wert ethisch", "Aus normativer Sicht …"),
      ]
    case let p where p.contains("Replik"):
      return [
        ("polit maßnahm", "Politische Maßnahmen …"), evidence,
        ("wert urteil norm", "Dieses Werturteil …"),
      ]
    case let p where p.contains("Frau Kurz"):
      return [
        ("donnerstag", "Die Inventur findet am Donnerstag statt."),
        ("liste bestandsliste", "Ich schicke Ihnen die Liste …"),
        ("bestätig", "Bitte bestätigen Sie …"),
      ]
    case let p where p.contains("Abholzeit"):
      return [reason, ("abhol termin wann", "Kann ich die Bücher … abholen?")]
    case let p where p.contains("Gesprächsnotiz"):
      return [
        ("thema geht betreff", "Es geht um …"), ("wann wie wo welche wer was", "Wann genau …?"),
      ]
    case let p where p.contains("für Ihr Team"):
      return [("team zusammen mitteil wichtig", "Liebes Team, wichtig ist …"), proposal]
    default: return []
    }
  }
}
