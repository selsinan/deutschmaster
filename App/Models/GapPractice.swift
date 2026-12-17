import Foundation

/// A session draws one form of each construction. Another try replaces all
/// four sentences, including when a topic has only just been opened.
struct GapExercise: Identifiable {
  let rule: GrammarRule
  let variant: Int
  let alternative: String
  var id: String { rule.id }
  var prompt: String { rule.sentence(variant) }
  var answer: String { rule.answer }
  func matches(_ text: String) -> Bool {
    let entered = text.split(whereSeparator: \.isWhitespace).joined(separator: " ").lowercased()
    return !entered.isEmpty && [answer, alternative].contains { $0.lowercased() == entered }
  }
}

extension Gap {
  func draw(avoiding previous: [GapExercise] = []) -> [GapExercise] {
    var sources: [(GrammarRule, String)] = []
    for i in prompts.indices {
      if let base = rule(at: i) { sources.append((base, alternatives[i])) }
    }
    sources += Self.extras[title] ?? []
    return sources.map { rule, alternative in
      let unused = rule.variants.indices.filter { index in
        !previous.contains(where: { $0.prompt == rule.sentence(index) })
      }
      return GapExercise(rule: rule, variant: unused.randomElement() ?? 0, alternative: alternative)
    }.shuffled()
  }

  /// topic | id | correct | valid alternative | construction | three situations | Turkish and English hints
  static let extras: [String: [(GrammarRule, String)]] = {
    let source = """
      Bewerbung|B1_STELLE|für||sich entscheiden für + Akkusativ|Ich entscheide mich ___ die Stelle in Bonn.|Sie entscheidet sich ___ ein Praktikum.|Er hat sich ___ den neuen Arbeitgeber entschieden.|Bir seçenekten yana karar verirken|When choosing an option
      Bewerbung|B1_GESPRAECH|auf||sich freuen auf + Akkusativ|Ich freue mich ___ das Gespräch morgen.|Wir freuen uns ___ Ihren Besuch nächste Woche.|Sie freut sich ___ ihren ersten Arbeitstag im Mai.|Gelecekteki bir olayı heyecanla beklerken|When looking forward to a future event
      Kurs|B1_FRAGEN|nach||fragen nach + Dativ|Ich frage ___ dem Kursbeginn.|Sie fragt ___ den Hausaufgaben.|Wir fragen ___ einem freien Platz.|Bir konuda bilgi isterken|When asking for information
      Kurs|A2_BEGINN|mit||beginnen mit + Dativ|Wir beginnen ___ einer Übung.|Der Unterricht beginnt ___ einem Lied.|Sie beginnt ___ der Wiederholung.|Bir işe başlarken|When starting an activity
      Bahnhof|B1_AUSSTIEG|aus||aussteigen aus + Dativ|Viele Leute steigen ___ dem Zug aus.|Ich steige ___ der Straßenbahn aus.|Sie steigt ___ dem Bus aus.|Bir araçtan inerken|When getting out of a vehicle
      Bahnhof|B1_UMSTIEG|in||einsteigen in + Akkusativ|Wir steigen ___ den Zug ein.|Sie steigt ___ die Straßenbahn ein.|Steigen Sie bitte ___ den letzten Wagen ein.|Bir araca binerken|When getting into a vehicle
      Prüfung|B1_DENKEN|an||denken an + Akkusativ|Denk bitte ___ deinen Ausweis.|Wir denken ___ die Anmeldefrist.|Ich denke ständig ___ die Prüfung.|Aklında tuttuğun şeyi söylerken|When naming what you are thinking of
      Prüfung|B1_BESTANDEN|zu||gratulieren zu + Dativ|Ich gratuliere dir ___ deinem Erfolg.|Wir gratulieren ___ der bestandenen Prüfung.|Sie gratuliert ihm ___ seinem Abschluss.|Birini başarısından dolayı kutlarken|When congratulating someone on an achievement
      Team|B1_TEAM|für||verantwortlich sein für + Akkusativ|Lea ist ___ die Planung verantwortlich.|Wer ist ___ den Bericht verantwortlich?|Wir sind ___ den Empfang verantwortlich.|Bir sorumluluk alanını belirtirken|When naming an area of responsibility
      Team|B1_PFLICHT|an||arbeiten an + Dativ|Wir arbeiten ___ einem Entwurf.|Ich arbeite ___ der Präsentation.|Das Team arbeitet ___ einer Lösung.|Üzerinde çalıştığın konuyu anlatırken|When naming the project you are working on
      Reklamation|B2_WARTEN|auf||reagieren auf + Akkusativ|Der Händler reagiert ___ unsere Beschwerde.|Niemand hat ___ meine Nachricht reagiert.|Wie reagiert die Firma ___ den Vorwurf?|Bir şeye tepki verirken|When responding to something
      Reklamation|B2_ENTSCHULDIGEN|für||sich entschuldigen für + Akkusativ|Wir entschuldigen uns ___ den Fehler.|Sie entschuldigt sich ___ die Verzögerung.|Ich entschuldige mich ___ das Missverständnis.|Özür dileme nedenini belirtirken|When giving the reason for an apology
      Besuch|A2_GAST|bei||übernachten bei + Dativ|Wir übernachten ___ unseren Freunden.|Ich übernachte ___ meiner Tante.|Er übernachtet ___ seiner Schwester.|Geceyi birinin evinde geçirirken|When staying at someone’s home overnight
      Besuch|B1_DANK|für||sich bedanken für + Akkusativ|Ich bedanke mich ___ die Einladung.|Wir bedanken uns ___ das Essen.|Sie bedankt sich ___ den schönen Abend.|Teşekkür etme nedenini belirtirken|When naming what you are thankful for
      Freizeit|A2_LUST|auf||Lust haben auf + Akkusativ|Ich habe Lust ___ ein Eis.|Hast du Lust ___ einen Ausflug?|Wir haben Lust ___ einen Film.|Canının ne istediğini söylerken|When saying what you feel like doing
      Freizeit|B1_MUSEUM|mit||sich treffen mit + Dativ|Ich treffe mich ___ einem Freund.|Sie trifft sich ___ ihrer Band.|Wir treffen uns ___ den Nachbarn.|Kiminle buluştuğunu belirtirken|When saying whom you are meeting
      Gesundheit|B1_SCHUTZ|vor||schützen vor + Dativ|Die Brille schützt ___ der Sonne.|Eine Jacke schützt ___ dem Wind.|Die Creme schützt ___ der Kälte.|Bir tehlikeden korunurken|When protecting yourself from a danger
      Gesundheit|B1_KUEMMERN|um||sich kümmern um + Akkusativ|Sie kümmert sich ___ den Patienten.|Wer kümmert sich ___ die Medikamente?|Ich kümmere mich ___ meinen Bruder.|İlgilendiğin kişiyi veya işi belirtirken|When saying who or what you look after
      Zukunft|B2_RECHNEN|mit||rechnen mit + Dativ|Wir rechnen ___ höheren Kosten.|Ich rechne ___ einer Zusage.|Die Stadt rechnet ___ mehr Verkehr.|Olası bir durumu hesaba katarken|When anticipating a possibility
      Zukunft|B2_PLAN|auf||hoffen auf + Akkusativ|Die Firma hofft ___ eine Förderung.|Ich hoffe ___ bessere Zeiten.|Wir hoffen ___ neue Aufträge.|Ümit ettiğin sonucu belirtirken|When naming the outcome you hope for
      Beschwerde|B2_MANGEL|leider|bedauerlicherweise|leider / bedauerlicherweise|Der Kurs ist ___ ausgefallen.|Das Gerät ist ___ defekt.|Die Bestellung ist ___ unvollständig.|Olumsuz bir haberi nazikçe bildir.|Soften bad news with an adverb of regret.
      Beschwerde|B2_FRIST|bis spätestens|spätestens bis|bis spätestens + Datum|Bitte antworten Sie ___ Freitag.|Überweisen Sie den Betrag ___ Montag.|Ich erwarte Ihre Antwort ___ Ende Mai.|Son tarihi vurgula.|Emphasise the latest possible date.
      Stellungnahme|B2_DAGEGEN|Dagegen|Gegen diesen Vorschlag|dagegen sprechen|___ spricht der hohe Preis.|___ sprechen die langen Wege.|___ spricht die fehlende Betreuung.|Öneriye karşı bir gerekçe sun.|Introduce an argument against the proposal.
      Stellungnahme|B2_FAZIT|Abschließend|Zum Schluss|abschließend + Verb|___ möchte ich einen Vorschlag machen.|___ möchte ich mich bedanken.|___ möchte ich die Vorteile betonen.|Son düşünceni belirt. Fiil ikinci sırada kalır.|Signal a final point. The verb stays in second position.
      Informationsbitte|B1_AUSKUNFT|Auskunft|Informationen|um Auskunft bitten|Ich bitte um ___ zu Ihren Kursen.|Wir bitten um ___ zum Ablauf.|Ich bitte um ___ zu den Kosten.|Bilgi talep et. “Um”dan sonra isim kullan.|Request information using a noun after “um”.
      Informationsbitte|B2_OB|ob||indirekte Ja-Nein-Frage mit ob|Bitte teilen Sie mir mit, ___ die Anmeldung noch möglich ist oder nicht.|Ich möchte wissen, ___ Sie Barzahlung akzeptieren oder nicht.|Könnten Sie mir sagen, ___ der Kurs stattfindet oder nicht?|Dolaylı evet-hayır sorusunda fiili sona koy.|Put the verb last in an indirect yes-or-no question.
      """
    var groups: [String: [(GrammarRule, String)]] = [:]
    for row in source.split(separator: "\n") {
      let p = row.components(separatedBy: "|")
      guard p.count == 10 else { continue }
      let options = [p[2]] + Array(Gap.pills.filter { $0 != p[2] }.prefix(2))
      let optionsByAnswer: [String: [String]] = [
        "leider": ["trotz", "obwohl"], "bis spätestens": ["während", "ab der"],
        "Dagegen": ["Davon", "Dabei"], "Abschließend": ["Abschließende", "Zum abschließend"],
        "Auskunft": ["auskennen", "wisse"], "ob": ["wenn", "als"],
      ]
      let choices = optionsByAnswer[p[2]].map { [p[2]] + $0 } ?? options
      let tr = p[8] + (p[8].hasSuffix(".") ? " " : " → ") + p[4]
      let en = p[9] + (p[9].hasSuffix(".") ? " " : " → ") + p[4]
      let rule = GrammarRule(
        id: p[1], answer: p[2], tr: tr, en: en, de: p[4], variants: Array(p[5...7]),
        options: choices)
      groups[p[0], default: []].append((rule, p[3].isEmpty ? p[2] : p[3]))
    }
    return groups
  }()
}
