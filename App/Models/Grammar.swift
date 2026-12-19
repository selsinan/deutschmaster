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
        id: "A1_HABEN", answer: "hat", tr: "Bir kişinin neyi var? Er, sie veya bir isimden sonra hat kullan. Er hat Zeit, onun vakti var demek.",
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
        id: "B1_REL", answer: "der", tr: "Hangi adam? Burada oturan. Der Mann hakkında bilgi eklerken virgülden sonra der ile başla ve wohnt fiilini sona koy.",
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
        id: "B2_PASSIV", answer: "wird", tr: "İşi kimin yaptığı burada önemli değil. Bir başvuru için wird, birden fazla başvuru için werden kullan. Yapılan işi sona koy. Örneğin iki başvuru varsa Die Anträge werden geprüft deriz.",
        en: "What is happening to the application? Use wird for one application and put the action geprüft last. For several, say Die Anträge werden geprüft.",
        de: "Wer prüft, bleibt offen. Was passiert? Ein Antrag wird geprüft. Bei mehreren heißt es Die Anträge werden geprüft. Die Handlung geprüft steht am Ende.",
        variants: [
          "Der Antrag ___ geprüft.", "Das Paket ___ geliefert.", "Die Rechnung ___ bezahlt.",
        ], options: ["wird", "werden", "werdet"]),
      .init(
        id: "B2_GEN", answer: "des", tr: "Neden? Grev yüzünden. Resmî yazıda wegen’den sonra der yerine des gelir. Burada Streik da sonuna -s alır.",
        en: "Use the genitive after wegen in formal writing.",
        de: "Nach wegen steht in formellen Texten der Genitiv.",
        variants: [
          "Wegen ___ Streiks fällt der Zug aus.", "Wegen ___ Wetters bleiben wir hier.",
          "Wegen ___ Defekts schließe ich den Laden.",
        ], options: ["des", "dem", "den"]),
      .init(
        id: "B2_HAETTE", answer: "hätte",
        tr: "Geçmişi değiştirdiğini hayal et. Bilseydim demek için wenn ich … gewusst hätte kullan. O zaman ne yapardın? Wäre ich gekommen, yani gelirdim.",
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
        id: "B2_ADJ", answer: "neuen", tr: "Mit dem ile başlayan bu grupta ismi anlatan kelimenin sonuna -en ekle. Neu böylece neuen olur.",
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
        id: "A2_ACK", answer: "den", tr: "Kimi görüyorum? Köpeği. Der Hund burada görülen şey olduğu için der yerine den kullan.",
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
    ] + gapRules.filter { $0.id != "B1_AUF" } + additionalRules + exerciseRules
    + AcademyTopic.extraRules
  private static let exerciseRules: [GrammarRule] = Gap.extras.keys.sorted().flatMap { key in
    (Gap.extras[key] ?? []).map { $0.0 }
  }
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
    ClozeText(
      title: "Im Wohnheim",
      lines: [
        "Hallo Mia,",
        "ich ___ seit gestern im Wohnheim.",
        "Wir ___ im dritten Stock.",
        "Das Zimmer ___ zwei Fenster.",
        "Heute kommt ___ Schwester zu Besuch.",
      ], ids: ["A1_SEIN", "A1_WOHNEN", "A1_HABEN", "A1_MEIN"]),
    ClozeText(
      title: "Am Badesee",
      lines: [
        "Hallo Tom,",
        "wir treffen uns ___ zehn Uhr.",
        "Bitte bring ___ Ball mit.",
        "Ich komme mit ___ Fahrrad.",
        "Der See ist wärmer ___ das Freibad.",
      ], ids: ["A1_UHR", "A2_ACK", "A2_DAT", "A2_KOMP"]),
    ClozeText(
      title: "In der Praxis",
      lines: [
        "Guten Morgen,",
        "Ihr Sohn ___ laut Ihrer Nachricht Fieber.",
        "Wir haben heute ___ Termine mehr frei.",
        "Bitte rufen Sie morgen ___ acht Uhr an.",
        "Bringen Sie dann bitte ___ Überweisung mit.",
      ], ids: ["A1_HABEN", "A1_KEIN", "A1_UHR", "A1_UNG"]),
    ClozeText(
      title: "Der Umzugstag",
      lines: [
        "Liebe Eva,",
        "der erste Wagen ___ schon angekommen.",
        "Tim kommt mit ___ zweiten Wagen.",
        "Die Küche ist größer ___ gedacht.",
        "Ich warte noch ___ den Schlüssel.",
      ], ids: ["A2_PERFEKT", "A2_DAT", "A2_KOMP", "B1_AUF"]),
    ClozeText(
      title: "Der Kochabend",
      lines: [
        "Lieber Ali,",
        "ich nehme heute ___ einem Kochkurs teil.",
        "Ich versuche, eine Suppe ohne Rezept ___ kochen.",
        "Ich kaufe mehr Gemüse, ___ wir genug für alle haben.",
        "Ich hoffe, ___ du mitisst.",
      ], ids: ["B1_AN", "B1_ZU", "B1_DAMIT", "B1_DASS"]),
    ClozeText(
      title: "Im Fundbüro",
      lines: [
        "Guten Tag,",
        "ich melde mich, ___ ich meinen Rucksack vermisse.",
        "Es ist ein Rucksack, ___ zwei rote Gurte hat.",
        "Ich bitte ___ eine kurze Rückmeldung.",
        "Sie erreichen mich telefonisch, ___ ich gerade unterwegs bin.",
      ], ids: ["B1_WEIL", "B1_REL", "B1_BITTE", "B2_OBWOHL"]),
    ClozeText(
      title: "Die Fortbildung",
      lines: [
        "Hallo Ben,",
        "ich bereite mich ___ die Fortbildung vor.",
        "Der Kurs findet in der ___ Halle statt.",
        "Jeder Teilnehmer ___ einzeln beraten.",
        "Ich mache mir Notizen, ___ ich später nichts vergesse.",
      ], ids: ["B1_PREP", "B2_ADJ", "B2_PASSIV", "B1_DAMIT"]),
    ClozeText(
      title: "Die Baustelle",
      lines: [
        "Liebe Nachbarn,",
        "wegen ___ Umbaus bleibt der Hof gesperrt.",
        "Der Eingang ___ am Freitag verlegt.",
        "Bitte nutzen Sie ___ Seiteneingang.",
        "Wir bitten ___ Verständnis.",
      ], ids: ["B2_GEN", "B2_PASSIV", "A2_ACK", "B1_BITTE"]),
    ClozeText(
      title: "Der Schichttausch",
      lines: [
        "Hallo Frau Roth,",
        "ich würde gern tauschen, ___ mein Sohn krank ist.",
        "Am Freitag ___ ich die Frühschicht übernehmen können, aber da war der Plan schon fertig.",
        "Vielleicht ___ Sie mir eine Alternative vorschlagen?",
        "Ich hoffe, ___ das für Sie passt.",
      ], ids: ["B1_WEIL", "B2_HAETTE", "B2_KII", "B1_DASS"]),
    ClozeText(
      title: "Die Zugstörung",
      lines: [
        "Liebe Kolleginnen und Kollegen,",
        "mein Zug ___ nur bis Bonn gefahren.",
        "Ich warte ___ den Ersatzbus.",
        "Ich versuche, mich online einzuwählen, ___ das Netz schwach ist.",
        "Bitte schickt mir den Link, ___ ich teilnehmen kann.",
      ], ids: ["A2_PERFEKT", "B1_AUF", "B2_OBWOHL", "B1_DAMIT"]),
    ClozeText(
      title: "Der Forschungsbericht",
      lines: [
        "Aus dem Ausschussprotokoll",
        "Die Leiterin erklärte, die Stichprobe ___ zu klein.",
        "Mehrere Gruppen seien gar nicht befragt ___.",
        "Die Daten sind daher mit Vorsicht ___ interpretieren.",
        "Je größer die Stichprobe ist, ___ genauer wird die Schätzung.",
      ], ids: ["C1_REDE", "C1_GEWESEN", "C1_PART", "C1_JE"]),
    ClozeText(
      title: "Die Abstimmung",
      lines: [
        "Bericht aus dem Stadtrat",
        "Der Antrag wurde geändert, ___ dass die Öffentlichkeit davon erfuhr.",
        "Die Fraktion, ___ Sprecher den Entwurf vorgelegt hatte, protestierte.",
        "Es gab ___ eine Aussprache, aber keine Einigung.",
        "Das Problem besteht ___, dass eine Mehrheit fehlt.",
      ], ids: ["C1_OHNE", "C1_REL", "C1_KONZ", "C2_KORRELAT"]),
    ClozeText(
      title: "Das Gutachten",
      lines: [
        "Auszug aus der Stellungnahme",
        "Der Ausschuss handelte ___ seines gesetzlichen Auftrags.",
        "Die Frist verstrich, ___ dass ein Entwurf vorlag.",
        "Es blieb kaum Zeit für eine Prüfung, ___ denn für eine Anhörung.",
        "Die Unterlagen sind bis Montag ___ ergänzen.",
      ], ids: ["C2_KRAFT", "C1_OHNE", "C2_GESCHWEIGE", "C1_PART"]),
    ClozeText(
      title: "Der Chorabend",
      lines: [
        "Hallo Lina,",
        "ich ___ heute zum ersten Mal im Chor.",
        "Du ___ doch auch dabei, oder?",
        "Die Probe beginnt ___ sieben Uhr.",
        "Ich bringe ___ Gitarre mit.",
      ], ids: ["A1_SEIN", "A1_BIST", "A1_UHR", "A1_MEIN"]),
    ClozeText(
      title: "Das Stipendium",
      lines: [
        "Liebe Nora,",
        "ich bewerbe mich ___ ein Stipendium.",
        "Ich habe angefangen, die Unterlagen ___ sammeln.",
        "Ein Dozent, ___ mich gut kennt, schreibt ein Gutachten.",
        "Ich bin zuversichtlich, ___ die Konkurrenz groß ist.",
      ], ids: ["B1_UM", "B1_ZU", "B1_REL", "B2_OBWOHL"]),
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

extension GrammarRule {
  static func cards(for level: Level) -> [GrammarRule] {
    rules.filter { $0.id.hasPrefix(level.rawValue + "_") }.sorted { $0.position < $1.position }
  }

  private static let additionalRules: [GrammarRule] = [
    .init(
      id: "A1_BIST", answer: "bist", tr: "Du ile sein fiili bist olur.", en: "Use bist with du.",
      de: "Zu du gehört bist.",
      variants: ["Du ___ sehr nett.", "Du ___ hier richtig.", "Wann ___ du da?"],
      options: ["bist", "bin", "ist"]),
    .init(
      id: "A1_WOHNEN", answer: "wohnen", tr: "Wir ile wohnen mastar biçiminde kalır.",
      en: "With wir use wohnen.", de: "Bei wir steht wohnen.",
      variants: ["Wir ___ in Berlin.", "Wo ___ wir?", "Wir ___ zusammen."],
      options: ["wohnen", "wohne", "wohnt"]),
    .init(
      id: "A1_MEIN", answer: "meine", tr: "Mutter kelimesini die ile öğrenirsin. Benim annem derken die gider, yerine meine gelir.",
      en: "Use meine with a feminine subject.", de: "Beim femininen Subjekt steht meine.",
      variants: ["Das ist ___ Mutter.", "Hier ist ___ Tasche.", "Das ist ___ Freundin."],
      options: ["meine", "mein", "meinen"]),
    .init(
      id: "A1_UHR", answer: "um", tr: "Saatlerden önce um gelir.", en: "Use um before clock times.",
      de: "Vor Uhrzeiten steht um.",
      variants: [
        "Der Bus fährt ___ acht Uhr.", "Ich komme ___ halb zwei.", "Wir essen ___ zwölf Uhr.",
      ], options: ["um", "im", "am"]),
    .init(
      id: "C1_REDE", answer: "sei", tr: "Dolaylı anlatımda tekil özneyle Konjunktiv I kullanılır.",
      en: "Use the singular subjunctive for reported speech.",
      de: "Im Bericht steht hier der Konjunktiv I im Singular.",
      variants: [
        "Er betont, der Antrag ___ zulässig.", "Sie erklärte, das Werk ___ vollendet.",
        "Es heißt, der Weg ___ gesperrt.",
      ], options: ["sei", "sein", "seien"]),
    .init(
      id: "C1_GEWESEN", answer: "worden", tr: "Bir işin yapıldığını anlatırken ist ile başla, işin ardından worden ekle. Örneğin ist vertagt worden, ertelendi demek.",
      en: "Use worden in the perfect passive.", de: "Im Vorgangspassiv Perfekt steht worden.",
      variants: [
        "Der Beschluss ist vertagt ___.", "Die Norm ist geändert ___.",
        "Die Leitung ist geprüft ___.",
      ], options: ["worden", "geworden", "werden"]),
    .init(
      id: "C1_OHNE", answer: "ohne", tr: "Ohne dass gerçekleşmeyen eşlikçi eylemi bildirir.",
      en: "Ohne dass marks an absent accompanying event.",
      de: "Ohne dass bezeichnet einen ausbleibenden Begleitumstand.",
      variants: [
        "Er ging, ___ dass wir ihn sahen.", "Sie gewann, ___ dass jemand protestierte.",
        "Die Frist verstrich, ___ dass Geld einging.",
      ], options: ["ohne", "außer", "ob"]),
    .init(
      id: "C1_REL", answer: "deren",
      tr: "Dişil tekil isim için ilgi zamirinin Genitiv biçimi deren olur.",
      en: "The feminine genitive relative pronoun is deren.",
      de: "Der feminine Genitiv des Relativpronomens lautet deren.",
      variants: [
        "Die Autorin, ___ Buch erschien, liest vor.",
        "Die Partei, ___ Antrag scheiterte, berät sich.", "Die Stadt, ___ Etat schrumpft, spart.",
      ], options: ["deren", "dessen", "denen"]),
    .init(
      id: "C1_JE", answer: "desto",
      tr: "Je ile başlayan orantı cümlesinin ikinci kısmı desto alır.",
      en: "Je and desto link proportional changes.",
      de: "Je und desto verknüpfen proportionale Änderungen.",
      variants: [
        "Je länger wir warten, ___ teurer wird es.", "Je mehr er liest, ___ präziser schreibt er.",
        "Je knapper die Zeit, ___ größer der Druck.",
      ], options: ["desto", "obwohl", "denn"]),
    .init(
      id: "C1_ANSTATT", answer: "statt",
      tr: "Statt zu bir eylemin yerini alan başka bir eylemi anlatır.",
      en: "Statt zu introduces the action replaced.",
      de: "Statt zu nennt die unterlassene Alternative.",
      variants: [
        "Er schwieg, ___ zu widersprechen.", "Sie ging, ___ zu verhandeln.",
        "Man sparte, ___ zu investieren.",
      ], options: ["statt", "denn", "nachdem"]),
    .init(
      id: "C1_PART", answer: "zu", tr: "Sein ve zu ile mastar burada gereklilik bildirir.",
      en: "Sein plus zu and infinitive conveys obligation here.",
      de: "Sein mit zu und Infinitiv drückt hier eine Pflicht aus.",
      variants: [
        "Die Frist ist unbedingt ___ beachten.", "Der Bericht ist bis Juli ___ prüfen.",
        "Alle Belege sind ___ archivieren.",
      ], options: ["zu", "auf", "bei"]),
    .init(
      id: "C1_MODAL", answer: "müssen",
      tr: "Geçmişte zorunluluk bildiren modal fiil çift mastar yapısında kalır.",
      en: "Use a double infinitive in the perfect with a modal.",
      de: "Im Perfekt mit Modalverb steht der Ersatzinfinitiv.",
      variants: [
        "Wir haben lange warten ___.", "Sie hat Einspruch erheben ___.", "Er hat abreisen ___.",
      ], options: ["müssen", "mussten", "müssten"]),
    .init(
      id: "C1_KONZ", answer: "zwar", tr: "Zwar ve aber iki zıt yönü bağlar.",
      en: "Zwar and aber pair a concession with a contrast.",
      de: "Zwar und aber verbinden Einräumung und Gegensatz.",
      variants: [
        "Das ist ___ billig, aber riskant.", "Er ist ___ jung, aber erfahren.",
        "Die Idee ist ___ kühn, aber umsetzbar.",
      ], options: ["zwar", "als", "indem"]),
    .init(
      id: "C1_BEZUG", answer: "worauf",
      tr: "Sich beziehen auf bir önceki ifadeye worauf ile bağlanır.",
      en: "Sich beziehen auf uses worauf for things.",
      de: "Sich beziehen verlangt auf, daher worauf.",
      variants: [
        "Das ist alles, ___ ich mich beziehe.", "Sie erklärt, ___ sich die Kritik bezieht.",
        "Niemand weiß, ___ er sich bezieht.",
      ], options: ["worauf", "womit", "wovon"]),
    .init(
      id: "C2_IRREAL", answer: "hätte",
      tr: "Geçmişe yönelik gerçek dışı koşulda üçüncü tekil şahıs hätte alır.",
      en: "Use singular hätte for a past counterfactual.",
      de: "Der irreale Rückblick erfordert hier hätte.",
      variants: [
        "Wäre er geblieben, ___ er es erfahren.", "Ohne den Einwand ___ sie zugestimmt.",
        "Damals ___ das kaum jemand vermutet.",
      ], options: ["hätte", "habe", "hätten"]),
    .init(
      id: "C2_GESCHWEIGE", answer: "geschweige", tr: "Geschweige denn olumsuz ifadeyi güçlendirir.",
      en: "Geschweige denn intensifies a negative statement.",
      de: "Geschweige denn steigert eine Verneinung.",
      variants: [
        "Er kann kaum lesen, ___ denn übersetzen.", "Es fehlt an Zeit, ___ denn an Muße.",
        "Sie zögerte nicht einmal, ___ denn dass sie ablehnte.",
      ], options: ["geschweige", "denn", "obgleich"]),
    .init(
      id: "C2_KRAFT", answer: "kraft", tr: "Kraft yetki kaynağını Genitiv ile ifade eder.",
      en: "Kraft takes the genitive to express authority.",
      de: "Kraft bezeichnet mit Genitiv eine Befugnis.",
      variants: [
        "Sie entschied ___ ihres Amtes.", "Er handelte ___ seines Mandats.",
        "Dies gilt ___ ausdrücklichen Gesetzes.",
      ], options: ["kraft", "bei", "lautet"]),
    .init(
      id: "C2_VERGLEICH", answer: "als",
      tr: "Gerçek dışı karşılaştırmada als sonrası çekimli fiil gelir.",
      en: "In a hypothetical comparison als can directly precede the finite verb.",
      de: "Im irrealen Vergleich folgt das Verb unmittelbar auf als.",
      variants: [
        "Er tat, ___ wüsste er nichts.", "Es klang, ___ hätte sie zugesagt.",
        "Er schwieg, ___ sei alles geklärt.",
      ], options: ["als", "wenn", "ob"]),
    .init(
      id: "C2_GEDENKEN", answer: "der", tr: "Kimi anıyoruz? Bir grubu anarken gedenken ile çoğul die yerine der gelir. Bu biçime Genitiv denir.",
      en: "Gedenken governs the genitive.", de: "Gedenken regiert den Genitiv.",
      variants: [
        "Wir gedenken ___ Verstorbenen des Dorfes.", "Sie gedenken ___ Opfer des Unglücks.",
        "Er gedachte ___ mutigen Helferin.",
      ], options: ["der", "die", "den"]),
    .init(
      id: "C2_NICHT", answer: "nicht", tr: "Nicht zuletzt belirli bir nedeni özellikle vurgular.",
      en: "Nicht zuletzt stresses a factor.", de: "Nicht zuletzt hebt einen Faktor hervor.",
      variants: [
        "Das gelang ___ zuletzt dank Ihrer Hilfe.", "Er blieb ___ zuletzt der Kinder wegen.",
        "Sie siegte ___ zuletzt durch Ausdauer.",
      ], options: ["nicht", "nichts", "kein"]),
    .init(
      id: "C2_UNGEACHTET", answer: "ungeachtet",
      tr: "Ungeachtet burada Genitiv alır ve bir engele rağmen anlamı taşır.",
      en: "Ungeachtet takes the genitive and concedes an obstacle.",
      de: "Ungeachtet regiert hier den Genitiv und bezeichnet eine Einräumung.",
      variants: [
        "Sie fuhr ___ des Verbots fort.", "Er blieb ___ aller Einwände standhaft.",
        "Man handelte ___ des Risikos.",
      ], options: ["ungeachtet", "trotzdem", "entgegen"]),
    .init(
      id: "C2_KAUM", answer: "da", tr: "Kaum ile da olayların hızla birbirini izlemesini anlatır.",
      en: "Kaum and da convey immediate succession.",
      de: "Kaum und da drücken unmittelbare Abfolge aus.",
      variants: [
        "Kaum war er fort, ___ klingelte es.", "Kaum hatte sie begonnen, ___ fiel das Licht aus.",
        "Kaum war Ruhe eingekehrt, ___ ertönte der Alarm.",
      ], options: ["da", "ob", "zwar"]),
    .init(
      id: "C2_PASSIV", answer: "gewesen", tr: "Durum edilgeninin geçmişinde gewesen kullanılır.",
      en: "Use gewesen for a past state in the stative passive.",
      de: "Das Zustandspassiv bildet das Perfekt mit gewesen.",
      variants: [
        "Die Tür ist bereits seit Stunden verschlossen ___.",
        "Das Haus ist jahrelang unbewohnt ___.", "Die Brücke ist damals wochenlang gesperrt ___.",
      ], options: ["gewesen", "worden", "werden"]),
    .init(
      id: "C2_KORRELAT", answer: "darin",
      tr: "İşin sırrı ne? Önce darin de, virgülden sonra neyin önemli olduğunu zu ile açıkla.",
      en: "Darin anticipates the clause after bestehen in.",
      de: "Darin verweist bei bestehen in auf den folgenden Satz.",
      variants: [
        "Die Kunst besteht ___, den Ton zu treffen.",
        "Die Gefahr besteht ___, dass wir Zeit verlieren.",
        "Das Problem besteht ___, beides zu vereinen.",
      ], options: ["darin", "davon", "daran"]),
  ]
}

extension GrammarRule {
  var focus: String {
    if let topic = AcademyTopic.all.first(where: { $0.id == id }) { return topic.title }
    return Self.advancedFocus[id] ?? answer
  }
  private static let advancedFocus = [
    "C1_REDE": "Indirekte Rede", "C1_GEWESEN": "Passiv im Perfekt",
    "C1_OHNE": "ohne dass", "C1_REL": "Relativpronomen im Genitiv",
    "C1_JE": "je … desto", "C1_ANSTATT": "statt … zu",
    "C1_PART": "sein + zu + Infinitiv", "C1_MODAL": "Modalverben",
    "C1_KONZ": "zwar … aber", "C1_BEZUG": "worauf",
    "C2_IRREAL": "Irreale Vergangenheit", "C2_GESCHWEIGE": "geschweige denn",
    "C2_KRAFT": "kraft + Genitiv", "C2_VERGLEICH": "Irrealer Vergleich",
    "C2_GEDENKEN": "gedenken + Genitiv", "C2_NICHT": "nicht zuletzt",
    "C2_UNGEACHTET": "ungeachtet + Genitiv", "C2_KAUM": "kaum … da",
    "C2_PASSIV": "Zustandspassiv", "C2_KORRELAT": "darin, dass",
  ]
  var examplePrompts: [String] {
    AcademyTopic.all.first(where: { $0.id == id })?.prompts ?? variants
  }
}
