import Foundation

struct GrammarRule: Identifiable {
  let id, answer, tr, en, de: String
  let variants: [String]
  var options: [String]
  func explanation(_ lang: String) -> String { lang == "DE" ? de : lang == "EN" ? en : tr }
  func sentence(_ n: Int) -> String { variants[n % variants.count] }
  static let rules: [GrammarRule] =
    [
      .init(
        id: "A1_SEIN", answer: "bin", tr: "Ich ile sein fiili bin olur.",
        en: "With ich, sein becomes bin.", de: "Zu ich gehört bin.",
        variants: ["Ich ___ neu hier.", "Ich ___ müde.", "Ich ___ zu Hause."],
        options: ["bin", "bist", "ist"]),
      .init(
        id: "A1_HABEN", answer: "hat", tr: "Üçüncü tekil şahısta haben, hat olur.",
        en: "Use hat in the third person singular.", de: "Bei er steht hat.",
        variants: ["Er ___ Zeit.", "Anna ___ eine Frage.", "Mein Sohn ___ Fieber."],
        options: ["hat", "hast", "haben"]),
      .init(
        id: "A1_KEIN", answer: "keine", tr: "Çoğul isimleri burada keine ile olumsuz yap.",
        en: "Negate plural nouns with keine here.", de: "Im Plural steht hier keine.",
        variants: ["Ich habe ___ Fragen.", "Wir haben ___ Kinder.", "Hier sind ___ Plätze frei."],
        options: ["keine", "kein", "keinem"]),
      .init(
        id: "A2_PERFEKT", answer: "ist", tr: "Yer değiştiren bu fiiller Perfekt’te sein alır.",
        en: "Use sein for these changes of location.", de: "Bei diesen Ortswechseln steht sein.",
        variants: [
          "Er ___ nach Bonn gefahren.", "Sie ___ nach Hause gegangen.", "Er ___ spät gekommen.",
        ], options: ["ist", "hat", "sein"]),
      .init(
        id: "A2_KOMP", answer: "als", tr: "Karşılaştırma sıfatından sonra als gelir.",
        en: "Use als after a comparative.", de: "Nach dem Komparativ steht als.",
        variants: [
          "Der Zug ist schneller ___ der Bus.", "Er ist älter ___ ich.",
          "Heute ist es kälter ___ gestern.",
        ], options: ["als", "wie", "zu"]),
      .init(
        id: "B1_REL", answer: "der", tr: "Eril isme gönderme yapan özne der olur.",
        en: "The masculine relative subject is der.",
        de: "Das maskuline Relativpronomen als Subjekt heißt der.",
        variants: [
          "Das ist der Mann, ___ hier wohnt.", "Ich sehe den Zug, ___ gerade einfährt.",
          "Hier ist der Brief, ___ gestern kam.",
        ], options: ["der", "den", "dem"]),
      .init(
        id: "B1_DAMIT", answer: "damit", tr: "Damit amaç bildirir. Fiil sondadır.",
        en: "Damit expresses purpose and sends the verb to the end.",
        de: "Damit gibt ein Ziel an. Das Verb steht am Ende.",
        variants: [
          "Ich rede langsam, ___ du mich verstehst.", "Wir sparen, ___ unser Sohn studieren kann.",
          "Sie ruft an, ___ wir Bescheid wissen.",
        ], options: ["damit", "deshalb", "denn"]),
      .init(
        id: "B2_PASSIV", answer: "wird", tr: "Tekil özneyle şimdiki zaman edilgeninde wird kullan.",
        en: "Use wird for third-person singular passive.",
        de: "Im Präsens steht hier wird mit Partizip II.",
        variants: [
          "Der Antrag ___ geprüft.", "Das Paket ___ geliefert.", "Die Rechnung ___ bezahlt.",
        ], options: ["wird", "werden", "werdet"]),
      .init(
        id: "B2_GEN", answer: "des", tr: "Wegen ile resmî yazıda Genitiv tercih edilir.",
        en: "Use the genitive after wegen in formal writing.",
        de: "Nach wegen steht in formellen Texten der Genitiv.",
        variants: [
          "Wegen ___ Streiks fällt der Zug aus.", "Wegen ___ Wetters bleiben wir hier.",
          "Wegen ___ Defekts schließe ich den Laden.",
        ], options: ["des", "dem", "den"]),
      .init(
        id: "B2_HAETTE", answer: "hätte",
        tr: "Geçmişte gerçekleşmeyen koşulu ich ile hätte anlatır.",
        en: "Use hätte with ich for this unreal past condition.",
        de: "Für eine irreale Bedingung steht hier hätte.",
        variants: [
          "Wenn ich das gewusst ___, wäre ich gekommen.",
          "Wenn ich Zeit gehabt ___, wäre ich geblieben.",
          "Wenn ich das gesehen ___, wäre ich zurückgekommen.",
        ], options: ["hätte", "hättest", "hätten"]),
      .init(
        id: "B1_WEIL", answer: "weil",
        tr: "Weil neden bildirir. Çekimli fiil yan cümlenin sonuna gider.",
        en: "Weil gives a reason. The finite verb goes last.",
        de: "Weil nennt den Grund. Das Verb steht am Ende.",
        variants: [
          "Ich bleibe zu Hause, ___ es regnet.", "Der Kurs fällt aus, ___ der Lehrer krank ist.",
          "Ich schreibe Ihnen, ___ die Ware fehlt.",
        ], options: ["denn", "weil", "deshalb"]),
      .init(
        id: "B1_DASS", answer: "dass", tr: "Dass bir yan cümle başlatır. Fiili sona koy.",
        en: "Dass introduces a subordinate clause. Put the verb last.",
        de: "Nach dass steht das Verb am Ende.",
        variants: [
          "Ich hoffe, ___ Sie mir helfen können.", "Wir bestätigen, ___ der Termin stattfindet.",
          "Sie sagt, ___ sie morgen kommt.",
        ], options: ["dass", "das", "denn"]),
      .init(
        id: "A2_DAT", answer: "dem", tr: "Mit ve nach Dativ ister. Der ve das, dem olur.",
        en: "Mit and nach require the dative. Der and das become dem.",
        de: "Mit und nach brauchen den Dativ. Der und das werden zu dem.",
        variants: [
          "Ich komme mit ___ Bus.", "Nach ___ Kurs gehe ich heim.", "Sie spricht mit ___ Chef.",
        ], options: ["der", "den", "dem"]),
      .init(
        id: "B1_AUF", answer: "auf", tr: "Warten auf kalıbı Akkusativ alır.",
        en: "Warten auf takes the accusative.", de: "Nach warten auf folgt der Akkusativ.",
        variants: [
          "Ich warte ___ den Bus.", "Wir warten ___ Ihre Antwort.", "Sie wartet ___ das Paket.",
        ], options: ["an", "auf", "mit"]),
      .init(
        id: "B2_ADJ", answer: "neuen", tr: "Belirli artikelden sonra Dativ sıfat eki -en olur.",
        en: "In the dative after a definite article use -en.",
        de: "Im Dativ steht nach dem bestimmten Artikel -en.",
        variants: [
          "Ich bin mit dem ___ Vertrag zufrieden.", "Wir arbeiten in der ___ Filiale.",
          "Sie hilft den ___ Kollegen.",
        ], options: ["neues", "neuen", "neue"]),
      .init(
        id: "B2_KII", answer: "könnten",
        tr: "Kibar bir rica için Konjunktiv II kullanılır. Sie ile könnten gelir.",
        en: "Use könnten with Sie for a polite request.", de: "Mit könnten Sie bittet man höflich.",
        variants: [
          "___ Sie mir bitte den Preis nennen?", "___ Sie den Termin verschieben?",
          "___ Sie uns eine Kopie schicken?",
        ], options: ["konnte", "könntest", "könnten"]),
      .init(
        id: "A1_UNG", answer: "die", tr: "Fiilden -ung ile türeyen isimlerin artikeli die olur.",
        en: "Nouns derived from verbs with -ung take die.",
        de: "Von Verben abgeleitete Nomen auf -ung haben den Artikel die.",
        variants: [
          "Wo ist ___ Rechnung?", "Hier ist ___ Lieferung.", "Heute kommt ___ Einladung.",
        ], options: ["das", "der", "die"]),
      .init(
        id: "B2_OBWOHL", answer: "obwohl",
        tr: "Obwohl beklenmedik bir karşıtlık bildirir. Fiil sondadır.",
        en: "Obwohl expresses contrast and sends the verb to the end.",
        de: "Obwohl zeigt einen Gegensatz. Das Verb steht am Ende.",
        variants: [
          "Ich komme, ___ ich wenig Zeit habe.", "Sie fährt Rad, ___ es schneit.",
          "Er arbeitet, ___ er müde ist.",
        ], options: ["trotzdem", "aber", "obwohl"]),
      .init(
        id: "A2_ACK", answer: "den", tr: "Eril belirli artikel Akkusativ’de den olur.",
        en: "The masculine definite article becomes den in the accusative.",
        de: "Der wird im Akkusativ zu den.",
        variants: ["Ich sehe ___ Hund.", "Sie sucht ___ Schlüssel.", "Er nimmt ___ Zug."],
        options: ["dem", "den", "der"]),
      .init(
        id: "B1_ZU", answer: "zu", tr: "Versuchen ile ikinci fiil zu ve mastarla kullanılır.",
        en: "Versuchen is followed by zu and the infinitive.",
        de: "Nach versuchen steht zu mit Infinitiv.",
        variants: [
          "Ich versuche, früher ___ kommen.", "Wir versuchen, weniger ___ zahlen.",
          "Sie versucht, ihn ___ erreichen.",
        ], options: ["für", "an", "zu"]),
    ] + gapRules.filter { $0.id != "B1_AUF" }
  static func find(_ id: String) -> GrammarRule? { rules.first { $0.id == id } }
}

struct ClozeText: Identifiable {
  let title: String
  let lines: [String]
  let ids: [String]
  var id: String { title }
  static let texts = [
    ClozeText(
      title: "Bewerbung",
      lines: [
        "Hallo Leon,", "ich bewerbe mich ___ eine Stelle in Köln.",
        "Morgen nehme ich ___ einem Gespräch teil.", "Ich bereite mich heute ___ den Termin vor.",
        "Ich übe, ___ ich sicherer wirke.",
      ], ids: ["B1_UM", "B1_AN", "B1_PREP", "B1_DAMIT"]),
    ClozeText(
      title: "Kundendienst",
      lines: [
        "Sehr geehrter Herr König,", "wegen ___ Defekts holen wir das Gerät zurück.",
        "Der Schaden ___ in unserer Werkstatt geprüft.", "Wir melden uns, ___ Sie planen können.",
        "Wir bitten ___ Geduld.",
      ], ids: ["B2_GEN", "B2_PASSIV", "B1_DAMIT", "B1_BITTE"]),
    ClozeText(
      title: "Lieferung",
      lines: [
        "Sehr geehrte Damen und Herren,",
        "ich schreibe Ihnen, ___ meine Bestellung noch nicht da ist.",
        "Ich warte seit Montag ___ das Paket.", "___ Sie mir bitte den Liefertermin nennen?",
        "Ich hoffe, ___ Sie mir bald antworten.",
      ], ids: ["B1_WEIL", "B1_AUF", "B2_KII", "B1_DASS"]),
    ClozeText(
      title: "Erster Arbeitstag",
      lines: [
        "Hallo Julia,", "morgen fahre ich mit ___ Zug zur Arbeit.",
        "Ich freue mich auf die Arbeit in der ___ Filiale.", "Ich versuche, pünktlich ___ sein.",
        "Ich bin etwas nervös, ___ ich das Team schon kenne.",
      ], ids: ["A2_DAT", "B2_ADJ", "B1_ZU", "B2_OBWOHL"]),
    ClozeText(
      title: "Einladung",
      lines: [
        "Liebe Sara,", "hier ist ___ Einladung zum Sommerfest.", "Bitte nimm ___ Bus zum Bahnhof.",
        "Ich warte dort ___ dich.", "Ich hoffe, ___ du Zeit hast.",
      ], ids: ["A1_UNG", "A2_ACK", "B1_AUF", "B1_DASS"]),
  ]
}

extension ProgressBook {
  mutating func recordRule(_ id: String, correct: Bool, variant: Int, now: Date = Date()) {
    var current = rules ?? [:]
    if !correct {
      current[id] = RuleReview(now: now, variant: variant + 1)
    } else if var review = current[id], review.due <= now {
      review.advance(at: now)
      current[id] = review.index >= 4 ? nil : review
    }
    rules = current
  }
  var dueRules: [GrammarRule] {
    GrammarRule.rules.filter { (rules?[$0.id]?.due ?? .distantFuture) <= Date() }
  }
}

extension Gap {
  var alternatives: [String] {
    switch title {
    case "Beschwerde": return ["auf diesem Weg", "um Rückzahlung"]
    case "Stellungnahme": return ["Meiner Meinung nach", "Für diesen Vorschlag"]
    case "Informationsbitte": return ["hätte gern mehr Informationen über", "sagen"]
    default: return answers
    }
  }
}

extension Gap {
  // Stable IDs keep the review queue independent of course display order.
  func rule(at index: Int) -> GrammarRule? {
    guard prompts.indices.contains(index), let key = Self.ruleIDs[prompts[index]] else {
      return nil
    }
    return GrammarRule.find(key)
  }
  static let ruleIDs = Dictionary(
    uniqueKeysWithValues: GrammarRule.gapRules.map { ($0.variants[0], $0.id) })
}

extension GrammarRule {
  static let gapRules: [GrammarRule] = {
    let source = """
      A2_BEI|bei,zu,um|Sich bei jemandem bewerben takes the dative.|Bei einer Firma steht der Dativ.|Er bewirbt sich ___ der Bank.|Wir bewerben uns ___ einem Verlag.
      B1_UM|um,von,an|Use um for the job you apply for.|Man bewirbt sich um eine Stelle.|Sie bewirbt sich ___ ein Praktikum.|Ich bewerbe mich ___ einen Ausbildungsplatz.
      A2_FUER|für,mit,von|Sich interessieren takes für with the accusative.|Sich interessieren steht mit für und Akkusativ.|Sie interessiert sich ___ Musik.|Er interessiert sich ___ den Film.
      B1_AN|an,zu,auf|Teilnehmen takes an with the dative.|Nach teilnehmen steht an mit Dativ.|Sie nimmt ___ der Tagung teil.|Wir nehmen ___ einem Workshop teil.
      B1_AUF|auf,um,mit|Warten takes auf and the accusative.|Warten auf verlangt den Akkusativ.|Er wartet ___ den Bus.|Wir warten ___ Ihre Antwort.
      A1_NACH|nach,zu,auf|Use nach for cities without an article.|Bei Städten ohne Artikel steht nach.|Wir fliegen ___ Wien.|Sie reist ___ Köln.
      B1_PREP|auf,von,mit|Use auf for the event you are preparing for.|Sich vorbereiten steht mit auf und Akkusativ.|Sie bereitet sich ___ das Gespräch vor.|Ich bereite mich ___ den Test vor.
      B1_VOR|vor,bei,um|Use vor with the dative for the source of fear.|Die Ursache der Angst steht nach vor im Dativ.|Er hat Angst ___ dem Hund.|Sie hat Angst ___ der Prüfung.
      A2_MIT|mit,für,aus|Use mit to name the person you talk to.|Mit nennt den Gesprächspartner im Dativ.|Er spricht ___ dem Gast.|Wir sprechen ___ der Lehrerin.
      B1_UEBER|über,mit,bei|Use über with the accusative for a topic.|Das Thema steht nach über im Akkusativ.|Sie diskutieren ___ den Vertrag.|Ich diskutiere ___ die Kosten.
      B1_AERGER|über,zu,an|Use über for the cause of annoyance.|Sich ärgern steht mit über und Akkusativ.|Er ärgert sich ___ den Lärm.|Sie ärgert sich ___ die Wartezeit.
      B1_BITTE|um,bei,an|Bitten um names what is requested.|Nach bitten um steht der Akkusativ.|Wir bitten ___ Geduld.|Sie bittet ___ einen Termin.
      A1_AUS|aus,auf,an|Use aus for a place of origin.|Aus bezeichnet die Herkunft.|Wir kommen ___ der Türkei.|Er kommt ___ Italien.
      A2_ZU|zu,aus,in|Use zu with the dative for a person as a destination.|Bei Personen als Ziel steht zu mit Dativ.|Ich gehe ___ meiner Schwester.|Er läuft ___ seinem Vater.
      A2_VON|von,an,zu|Träumen takes von with the dative.|Nach träumen steht von mit Dativ.|Wir träumen ___ einem Haus.|Er träumt ___ der Zukunft.
      A2_ZWECK|für,mit,zu|Use für to express a purpose.|Für nennt hier den Zweck.|Wir sparen ___ ein Auto.|Sie spart ___ eine Reise.
      B1_LEIDEN|an,zu,mit|Use leiden an with the dative for an illness.|Bei Krankheiten steht leiden an mit Dativ.|Er leidet ___ Asthma.|Sie leidet ___ einer Erkältung.
      B1_ACHTEN|auf,für,über|Achten takes auf with the accusative.|Nach achten steht auf mit Akkusativ.|Er achtet ___ die Zeit.|Wir achten ___ den Verkehr.
      B2_AB|von,über,vor|Abhängen takes von and the dative.|Nach abhängen steht von mit Dativ.|Alles hängt ___ der Frist ab.|Das hängt ___ meinem Chef ab.
      B2_IN|in,an,vor|Use investieren in with the accusative.|Nach investieren steht in mit Akkusativ.|Er investiert ___ den Betrieb.|Sie investiert ___ ihre Ausbildung.
      B2_HIERMIT|hiermit,hierbei,hierzu|Hiermit introduces a formal declaration.|Hiermit leitet eine Erklärung ein.|Sehr geehrte Frau Wolf, ___ kündige ich den Vertrag.|Guten Tag, ___ bestätige ich den Termin.
      B2_ERSTATTUNG|um Erstattung,mit Erstattung,über Erstattung|Use um after bitten when requesting a refund.|Man bittet um Erstattung der Kosten.|Ich bitte ___ des Kaufpreises.|Wir bitten ___ der Reisekosten.
      B2_ANSICHT|Meiner Ansicht nach,Meine Ansicht nach,Meinen Ansicht nach|The opinion formula requires the dative.|In dieser Wendung steht der Dativ.|___ ist der Preis zu hoch.|___ brauchen wir mehr Zeit.
      B2_DAFUER|Dafür,Damit,Daran|Dafür points to a supporting argument.|Dafür leitet hier ein Argument ein.|___ spricht die kurze Anfahrt.|___ sprechen die niedrigen Kosten.
      B1_INTERESSE|interessiere mich für,interessiert mich für,interessiere für|Use mich with ich and the reflexive verb.|Zu ich gehört hier mich.|Ich ___ den Kurs.|Ich ___ die Wohnung.
      B1_MITTEILEN|mitteilen,mitzuteilen,teile mit|Use a bare infinitive with a modal verb.|Nach einem Modalverb steht der Infinitiv ohne zu.|Könnten Sie uns den Preis ___?|Könnten Sie mir die Uhrzeit ___?
      """
    let gaps = (Gap.topics + Gap.letters).flatMap { gap in gap.prompts.indices.map { (gap, $0) } }
    return zip(gaps, source.split(separator: "\n")).compactMap { pair, row in
      let (gap, index) = pair
      let p = row.components(separatedBy: "|")
      guard p.count == 6 else { return nil }
      let options = p[1].components(separatedBy: ",")
      return GrammarRule(
        id: p[0], answer: gap.answers[index], tr: gap.tips[index], en: p[2], de: p[3],
        variants: [gap.prompts[index], p[4], p[5]], options: options)
    }
  }()
}

/// Snapshot the queue so recording an answer cannot invalidate the active navigation destination.
struct GrammarRun: Hashable {
  struct Question: Hashable {
    let id: String
    let variant: Int
  }
  let questions: [Question]
  private(set) var index = 0
  private(set) var hits = 0
  private(set) var response: String?
  var current: Question? { questions.indices.contains(index) ? questions[index] : nil }
  init(start: String, rules: [GrammarRule], reviews: [String: RuleReview]? = nil) {
    let pivot = rules.firstIndex { $0.id == start } ?? 0
    questions = (rules.dropFirst(pivot) + rules.prefix(pivot)).map {
      Question(id: $0.id, variant: reviews?[$0.id]?.variant ?? 0)
    }
  }
  mutating func answer(_ text: String) -> Bool? {
    guard response == nil, let current, let rule = GrammarRule.find(current.id) else { return nil }
    response = text
    let correct = text == rule.answer
    if correct { hits += 1 }
    return correct
  }
  mutating func advance() {
    guard response != nil else { return }
    index += 1
    response = nil
  }
}
