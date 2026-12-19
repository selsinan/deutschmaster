import Foundation

extension Mission {
  // Alternatives in a group are separated by spaces. Each group needs one match.
  private static let cues: [String: [String]] = [
    "Bäckerei": [
      "zwei 2|brötchen semmeln schrippen wecken", "karte ec kreditkarte bankkarte kontaktlos",
      "beleg quittung kassenbon bon rechnung",
    ],
    "Bürgeramt": [
      "anmelden anmeldung ummelden wohnsitz", "ausweis pass reisepass personalausweis dabei ja",
      "bescheinigung bestätigung meldezettel nachweis anmeldebestätigung",
    ],
    "Wohnung": [
      "besichtigen besichtigung ansehen anschauen sehen", "kaution mietkaution sicherheit",
      "@date einzug einziehen",
    ],
    "Arztpraxis": [
      "termin arzttermin sprechstunde",
      "schmerzen weh husten fieber schnupfen übel schwindel erkältet krank beschwerden",
      "ja passt gern gerne gut okay klappt einverstanden @time",
    ],
    "Bahnhof": [
      "verspätung verspätet spät später verzögerung",
      "anschluss verbindung umsteigen weiter nächste nächsten zug", "gleis bahnsteig",
    ],
    "Vorstellungsgespräch": [
      "erfahrung gearbeitet tätig beruf ausbildung studiert praktikum gelernt jahren jahre",
      "team teamfähig stärke zuverlässig pünktlich organisiert gut geduldig fleißig belastbar kreativ genau freundlich",
      "@date sofort jederzeit",
    ],
    "Apotheke": [
      "rezept verschreibung", "vorrätig da lager verfügbar bestand haben",
      "wann uhr abholen abholbereit geliefert lieferung",
    ],
    "Bank": [
      "konto girokonto bankkonto", "gebühr gebühren kostet kosten kostenlos preis",
      "karte bankkarte kreditkarte post versand zugeschickt",
    ],
    "Nachbarn": [
      "paket sendung päckchen post lieferung", "dank danke dankeschön bedankt",
      "hilfe helfen annehmen nehme nehmen abholen gern gerne",
    ],
    "Restaurant": [
      "rechnung bezahlen zahlen kassieren", "getrennt separat einzeln jeder teilen",
      "stimmt trinkgeld behalten euro rest aufrunden",
    ],
    "Handwerker": [
      "heizung heizkörper warm kalt kaputt defekt",
      "reparieren reparatur nachsehen prüfen überprüfen kommen beheben", "@date @time jederzeit",
    ],
    "Kita und Schule": [
      "krank krankmelden krankmeldung fieber erkrankt fehlt fehlen",
      "@date tage tag woche wochen bis",
      "entschuldigung attest bescheinigung nachweis schriftlich krankmeldung",
    ],
    "Gemeinsam etwas planen": [
      "besuch besuchen vorbeigehen vorbeikommen vorbeischauen hinfahren hingehen fahren",
      "buch blumen blumenstrauß schokolade pralinen kuchen kekse karte geschenk obst spiel zeitung musik ball tee saft kaufen schenken mitbringen bringen mitnehmen stofftier süßigkeiten gutschein comic puzzle",
      "@time",
    ],
  ]

  private static let dates = Set(
    "heute morgen übermorgen montag dienstag mittwoch donnerstag freitag samstag sonntag woche monat januar februar märz april mai juni juli august september oktober november dezember wochenende"
      .split(separator: " "))
  private static let hours = Set(
    "eins ein zwei drei vier fünf sechs sieben acht neun zehn elf zwölf dreizehn vierzehn fünfzehn sechzehn siebzehn achtzehn neunzehn zwanzig einundzwanzig zweiundzwanzig dreiundzwanzig null"
      .split(separator: " "))

  private static func hasTime(_ text: String, words: [Substring]) -> Bool {
    if text.range(of: #"\b(?:[01]?\d|2[0-3])[:.][0-5]\d\b"#, options: .regularExpression) != nil {
      return true
    }
    if text.range(of: #"\d[:.]\d"#, options: .regularExpression) != nil { return false }
    return words.indices.contains { i in
      let value = words[i]
      guard hours.contains(value) || Int(value).map({ (0...23).contains($0) }) == true else {
        return false
      }
      return (i > 0 && ["um", "ab", "gegen", "halb", "vor", "nach", "bis"].contains(words[i - 1]))
        || (i + 1 < words.count && words[i + 1] == "uhr")
    }
  }

  func issue(_ input: String, turn: Int) -> String? {
    guard goals.indices.contains(turn), let steps = Self.cues[title], steps.indices.contains(turn)
    else {
      return L("Bu adımı değerlendiremedim.")
    }
    let text = input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    let words = text.split { !$0.isLetter && !$0.isNumber }
    let time = Self.hasTime(text, words: words)
    guard !words.isEmpty, words.count <= 80,
      words.count < 3 || Set(words).count > 1,
      !words.contains(where: {
        $0.count > 3 && $0.allSatisfy(\.isLetter)
          && !$0.contains(where: { "aeiouäöüy".contains($0) })
      }),
      text.range(of: #"(\p{L})\1{3,}"#, options: .regularExpression) == nil
    else { return L("Yanıtını anlayamadım. Kısa bir Almanca yanıt yaz.") }
    if let signal = GrammarSignal.detect(text).first {
      return L("Dil bilgisi · {0} → {1}", signal.error, signal.correction)
    }
    let fixes = [
      ("wir trifft", "wir treffen"), ("wir trefft", "wir treffen"), ("wir treffe", "wir treffen"),
      ("wir treffen sich", "wir treffen uns"), ("wir treffen mich", "wir treffen uns"),
      ("ich treffen", "ich treffe"), ("ich bin gehen", "ich gehe"), ("ich haben", "ich habe"),
      ("ich ist", "ich bin"), ("wir ist", "wir sind"), ("wir bin", "wir sind"),
      ("wir hat", "wir haben"), ("wir kann", "wir können"), ("wir könnte", "wir könnten"),
      ("ich möchte einen buch", "ich möchte ein Buch"), ("mit ein buch", "mit einem Buch"),
      ("ein geschenke", "ein Geschenk"), ("eine buch", "ein Buch"), ("am drei uhr", "um drei Uhr"),
    ]
    let normalized = " " + words.joined(separator: " ") + " "
    for (wrong, right) in fixes where normalized.contains(" " + wrong + " ") {
      return L("Dil bilgisi · {0} → {1}", wrong, right)
    }
    let tokens = Set(words)
    let target = steps[turn]
    let matches = target.split(separator: "|").allSatisfy { group in
      group.split(separator: " ").contains { cue in
        if cue == "@time" { return time }
        if cue == "@date" {
          return !Self.dates.isDisjoint(with: tokens)
            || text.range(of: #"\b\d{1,2}\.\d{1,2}\."#, options: .regularExpression) != nil
        }
        if cue == "schmerzen" { return words.contains { $0.hasSuffix(cue) } }
        return tokens.contains(cue)
      }
    }
    guard matches,
      words != questions[turn].lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber })
    else {
      if target == "@time" { return L("Buluşma saati eksik. Örneğin “Um drei Uhr.” yazabilirsin.") }
      return L(
        "Bu adımın konusunu bulamadım. Hedefin “{0}”. Örneğe göz atıp tekrar dene.", L(goals[turn]))
    }
    return nil
  }
}
