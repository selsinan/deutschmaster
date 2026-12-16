import Foundation

extension Lexicon {
  // word | TR | EN | German paraphrase | example | forms | syllables
  static let source = """
    A1
    das Wasser|su|water|Flüssigkeit zum Trinken|Ich trinke Wasser.|des Wassers · meist Singular|Was-ser
    die Tasche|çanta|bag|Behälter zum Tragen|Die Tasche ist blau.|der Tasche · die Taschen|Ta-sche
    der Apfel|elma|apple|eine Obstsorte|Der Apfel ist rot.|des Apfels · die Äpfel|Ap-fel
    kaufen|satın almak|buy|gegen Geld bekommen|Ich kaufe Brot.|kauft · kaufte · hat gekauft|kau-fen
    die Schule|okul|school|Ort zum Lernen|Die Schule beginnt um acht.|der Schule · die Schulen|Schu-le
    A2
    die Wohnung|daire|flat|Räume zum Wohnen|Die Wohnung hat zwei Zimmer.|der Wohnung · die Wohnungen|Woh-nung
    die Miete|kira|rent|Geld für die Wohnung|Die Miete steigt.|der Miete · die Mieten|Mie-te
    der Nachbar|komşu|neighbour|Person von nebenan|Mein Nachbar hilft mir.|des Nachbarn · die Nachbarn|Nach-bar
    bezahlen|ödemek|pay|Geld geben|Ich bezahle die Rechnung.|bezahlt · bezahlte · hat bezahlt|be-zah-len
    umziehen|taşınmak|move house|die Wohnung wechseln|Wir ziehen heute um.|zieht um · zog um · ist umgezogen|um-zie-hen
    B1
    die Reise|seyahat|journey|Fahrt an einen anderen Ort|Die Reise dauert lange.|der Reise · die Reisen|Rei-se
    der Ausflug|gezi|outing|kurze Reise|Unser Ausflug fällt aus.|des Ausflugs · die Ausflüge|Aus-flug
    buchen|rezervasyon yapmak|book|reservieren|Ich buche zwei Plätze.|bucht · buchte · hat gebucht|bu-chen
    die Verspätung|gecikme|delay|spätere Ankunft|Der Zug hat Verspätung.|der Verspätung · die Verspätungen|Ver-spä-tung
    das Gepäck|bagaj|luggage|Koffer und Taschen|Mein Gepäck ist schwer.|des Gepäcks · kein Plural|Ge-päck
    B2
    die Erstattung|geri ödeme|refund|Rückzahlung|Ich bitte um Erstattung der Kosten.|der Erstattung · die Erstattungen|Er-stat-tung
    der Anspruch|hak, talep|entitlement|Recht auf etwas|Sie haben Anspruch auf Ersatz.|des Anspruchs · die Ansprüche|An-spruch
    die Beschwerde|şikâyet|complaint|Ausdruck von Unzufriedenheit|Ich reiche eine Beschwerde ein.|der Beschwerde · die Beschwerden|Be-schwer-de
    kündigen|feshetmek|terminate|einen Vertrag beenden|Ich kündige zum Monatsende.|kündigt · kündigte · hat gekündigt|kün-di-gen
    die Gebühr|ücret|fee|Preis für eine Leistung|Die Gebühr entfällt.|der Gebühr · die Gebühren|Ge-bühr
    der Beitrag|katkı payı|contribution|regelmäßige Zahlung|Der Beitrag wird erhöht.|des Beitrags · die Beiträge|Bei-trag
    erstatten|iade etmek|reimburse|zurückzahlen|Wir erstatten die Kosten.|erstattet · erstattete · hat erstattet|er-stat-ten
    die Leistung|hizmet, performans|service|erbrachte Arbeit|Die Leistung war mangelhaft.|der Leistung · die Leistungen|Leis-tung
    Job
    die Schicht|vardiya|shift|Teil der Arbeitszeit|Die Schicht endet um sechs.|der Schicht · die Schichten|Schicht
    die Lieferung|teslimat|delivery|Zustellung|Die Lieferung kommt später.|der Lieferung · die Lieferungen|Lie-fe-rung
    der Auftrag|iş emri|order|erteilte Aufgabe|Der Auftrag ist dringend.|des Auftrags · die Aufträge|Auf-trag
    vertreten|yerine bakmak|stand in for|für jemanden einspringen|Sie vertritt den Chef.|vertritt · vertrat · hat vertreten|ver-tre-ten
    die Übergabe|devir teslim|handover|Weitergabe|Die Übergabe ist um acht.|der Übergabe · die Übergaben|Über-ga-be
    die Rückmeldung|geri bildirim|feedback|Antwort auf eine Anfrage|Danke für die Rückmeldung.|der Rückmeldung · die Rückmeldungen|Rück-mel-dung
    verschieben|ertelemek|postpone|auf später verlegen|Wir verschieben das Treffen.|verschiebt · verschob · hat verschoben|ver-schie-ben
    die Fachkraft|uzman çalışan|skilled worker|ausgebildete Arbeitskraft|Wir suchen eine Fachkraft.|der Fachkraft · die Fachkräfte|Fach-kraft
    C1
    die Forschung|araştırma|research|wissenschaftliche Untersuchung|Forschung braucht Zeit.|der Forschung · meist Singular|For-schung
    der Nachweis|kanıt|proof|Beleg|Der Nachweis fehlt.|des Nachweises · die Nachweise|Nach-weis
    begründen|gerekçelendirmek|justify|Gründe nennen|Bitte begründen Sie Ihre These.|begründet · begründete · hat begründet|be-grün-den
    die Auswertung|veri analizi|evaluation|Analyse der Daten|Die Auswertung läuft.|der Auswertung · die Auswertungen|Aus-wer-tung
    belegen|kanıtlamak|substantiate|nachweisen|Zahlen belegen den Trend.|belegt · belegte · hat belegt|be-le-gen
    C2
    der Vorbehalt|çekince|reservation|einschränkende Bedingung|Ich stimme unter Vorbehalt zu.|des Vorbehalts · die Vorbehalte|Vor-be-halt
    die Tragweite|etki alanı|implications|Ausmaß der Folgen|Er unterschätzt die Tragweite.|der Tragweite · kein Plural|Trag-wei-te
    abwägen|tartmak, değerlendirmek|weigh up|sorgfältig vergleichen|Wir wägen die Risiken ab.|wägt ab · wog ab · hat abgewogen|ab-wä-gen
    die Prämisse|öncül|premise|zugrunde liegende Annahme|Die Prämisse ist fraglich.|der Prämisse · die Prämissen|Prä-mis-se
    widerlegen|çürütmek|refute|als falsch erweisen|Das widerlegt die These.|widerlegt · widerlegte · hat widerlegt|wi-der-le-gen
    Common
    gehen|gitmek|go|zu Fuß laufen|Ich gehe nach Hause.|geht · ging · ist gegangen|ge-hen
    schreiben|yazmak|write|schriftlich festhalten|Ich schreibe einen Brief.|schreibt · schrieb · hat geschrieben|schrei-ben
    der Termin|randevu|appointment|vereinbarter Zeitpunkt|Der Termin passt mir.|des Termins · die Termine|Ter-min
    das Gespräch|görüşme|conversation|Unterhaltung|Das Gespräch war kurz.|des Gesprächs · die Gespräche|Ge-spräch
    die Frage|soru|question|Bitte um Auskunft|Ich habe eine Frage.|der Frage · die Fragen|Fra-ge
    das Angebot|teklif|offer|Vorschlag mit Preis|Das Angebot gilt bis morgen.|des Angebots · die Angebote|An-ge-bot
    die Antwort|yanıt|answer|Reaktion auf eine Frage|Ich warte auf Ihre Antwort.|der Antwort · die Antworten|Ant-wort
    lesen|okumak|read|Text aufnehmen|Er liest gern.|liest · las · hat gelesen|le-sen
    sprechen|konuşmak|speak|sich mündlich äußern|Wir sprechen Deutsch.|spricht · sprach · hat gesprochen|spre-chen
    helfen|yardım etmek|help|unterstützen|Er hilft mir.|hilft · half · hat geholfen|hel-fen
    die Zeit|zaman|time|Dauer|Mir fehlt die Zeit.|der Zeit · die Zeiten|Zeit
    der Brief|mektup|letter|schriftliche Nachricht|Der Brief ist da.|des Briefs · die Briefe|Brief
    schnell|hızlı|fast|rasch|Sie antwortet schnell.|schneller · am schnellsten|schnell
    das Beispiel|örnek|example|konkreter Fall|Nennen Sie ein Beispiel.|des Beispiels · die Beispiele|Bei-spiel
    die Woche|hafta|week|sieben Tage|Die Woche beginnt am Montag.|der Woche · die Wochen|Wo-che
    """
  static let groups: [String: [Card]] = {
    var result = [String: [Card]]()
    var topic = ""
    for line in source.components(separatedBy: "\n") {
      let p = line.components(separatedBy: "|")
      if p.count == 1 {
        topic = line
        continue
      }
      guard p.count == 7 else { continue }
      result[topic, default: []].append(
        Card(word: p[0], tr: p[1], en: p[2], de: p[3], example: p[4], forms: p[5], chunks: p[6]))
    }
    return result
  }()
  static let all = groups.keys.sorted().flatMap { groups[$0] ?? [] }
  static func pool(_ track: Track, personal: [Card]) -> [Card] {
    var ids = Set<String>()
    return (personal + (groups[track.topic] ?? []) + (groups["Common"] ?? [])).filter {
      ids.insert($0.id).inserted
    }
  }
}

struct Lesson {
  let title, text, question, right, wrong, clue, audio, listenQuestion, heard, distractor, write,
    speak: String
  init(
    _ title: String, _ text: String, _ question: String, _ right: String, _ wrong: String,
    _ clue: String, _ audio: String, _ listenQuestion: String, _ heard: String,
    _ distractor: String, _ write: String, _ speak: String
  ) {
    self.title = title
    self.text = text
    self.question = question
    self.right = right
    self.wrong = wrong
    self.clue = clue
    self.audio = audio
    self.listenQuestion = listenQuestion
    self.heard = heard
    self.distractor = distractor
    self.write = write
    self.speak = speak
  }
  static func course(_ track: Track) -> [Lesson] {
    let first = forTrack(track)
    guard track.level == .B2 else { return [first] }
    if track.job {
      return [
        first,
        Lesson(
          "Fortbildung im Betrieb",
          "Die Teilnahme am Seminar zur Datensicherheit ist für alle Beschäftigten verpflichtend. Wer am Mittwoch im Außendienst ist, meldet sich bis Montag bei der Personalabteilung. Nur für diese Gruppe wird ein Ersatztermin angeboten.",
          "Für wen gibt es einen zweiten Termin?", "Für Beschäftigte im Außendienst",
          "Für alle Interessierten",
          "„Diese Gruppe“ önceki cümledeki saha çalışanlarına gönderme yapıyor.",
          "Hier ist Özdemir aus der Personalabteilung. Die Schulung beginnt erst um zehn. Bitte kommen Sie trotzdem schon um halb zehn, damit wir Ihre Geräte einrichten können.",
          "Wann sollen die Teilnehmer da sein?", "Um 9.30 Uhr", "Um 10 Uhr",
          "Verfassen Sie einen Forumsbeitrag zur Pflichtfortbildung. Schildern Sie ein Problem und schlagen Sie eine Alternative vor.",
          "Ein neues Teammitglied braucht Hilfe mit der Software. Planen Sie gemeinsam eine kurze Einführung."
        ),
        Lesson(
          "Reklamation im Lager",
          "Eine Kundin meldet drei beschädigte Stühle. Laut interner Richtlinie genügt bei Schäden unter 200 Euro ein Foto. Bei höheren Beträgen muss der Außendienst den Schaden vor Ort prüfen. Der Schaden beläuft sich auf 150 Euro.",
          "Welcher Nachweis reicht hier aus?", "Eine Aufnahme der Schäden",
          "Ein Besuch ist zwingend nötig",
          "„Beläuft sich auf“ miktarı belirtir. 150 avro, 200 avroluk sınırın altında.",
          "Hier ist Berger vom Kundenservice. Wir schicken morgen drei neue Stühle. Die alten holen wir nicht gleichzeitig ab, sondern erst nächsten Freitag. Bitte sagen Sie der Kundin Bescheid.",
          "Was passiert morgen?", "Ersatz wird versandt.", "Die alten Stühle werden abgeholt.",
          "Antworten Sie der Kundin. Entschuldigen Sie sich, erklären Sie die Lösung und nennen Sie beide Termine.",
          "Die Schäden häufen sich. Besprechen Sie kurzfristige Maßnahmen und eine langfristige Lösung mit Ihrem Kollegen."
        ),
      ]
    }
    return [
      first,
      Lesson(
        "Lärm im Viertel",
        "Die Stadt testet für sechs Monate eine verkehrsberuhigte Zone. Während Anwohner ihre Garagen weiterhin erreichen dürfen, ist die Durchfahrt für andere Fahrzeuge untersagt. Ob die Regelung beibehalten wird, hängt von den Ergebnissen der Lärmmessungen ab.",
        "Worüber ist noch nicht entschieden?", "Ob die Regelung dauerhaft gilt",
        "Ob Anwohner in ihre Garagen fahren dürfen",
        "„Ob … hängt von … ab“ kararın ölçüm sonucuna bağlı olduğunu gösterir.",
        "Die Bürgerversammlung wurde von Dienstag auf Donnerstag verlegt. Da der Saal renoviert wird, können Sie ausschließlich online teilnehmen.",
        "Wie kann man teilnehmen?", "Per Internet", "Im Sitzungssaal",
        "Bitten Sie die Stadt um Informationen. Erklären Sie Ihre Situation und fragen Sie nach Ausnahmen und der Dauer des Versuchs.",
        "Sollte die Innenstadt autofrei werden? Tauschen Sie Argumente aus und suchen Sie einen Kompromiss."
      ),
      Lesson(
        "Mitgliedschaft im Sportverein",
        "Nach Ablauf des ersten Jahres kann der Vertrag monatlich gekündigt werden. Bei einem Umzug ist eine vorzeitige Kündigung möglich, sofern der neue Wohnort mehr als 50 Kilometer entfernt liegt. Ein Nachweis ist erforderlich.",
        "Wer darf im ersten Jahr vorzeitig kündigen?", "Wer einen Umzug über 60 km nachweist",
        "Jedes Mitglied nach einem Monat",
        "„Sofern“ bir şart koyuyor. Mesafenin yanı sıra taşınma belgesi de gerekiyor.",
        "Guten Tag, Ihr Schreiben ist angekommen. Uns fehlt allerdings noch die Meldebescheinigung. Eine Kopie per E-Mail genügt, das Original können Sie behalten.",
        "Was soll man schicken?", "Eine Kopie der Bescheinigung", "Den Originalvertrag",
        "Schreiben Sie dem Verein. Begründen Sie die Kündigung, erwähnen Sie die Anlage und bitten Sie um eine schriftliche Bestätigung.",
        "Organisieren Sie zu zweit ein Sportfest. Klären Sie Ort, Kosten und Aufgaben."),
    ]
  }
  static func forTrack(_ track: Track) -> Lesson {
    if track.job {
      return Lesson(
        "Schichtwechsel",
        "Wegen einer verspäteten Lieferung verschiebt sich die Übergabe auf 14 Uhr. Die Frühschicht prüft noch den Auftrag. Bitte informieren Sie Frau Roth nur dann telefonisch, wenn Teile fehlen. Den Prüfbericht senden Sie in jedem Fall per E-Mail.",
        "Wann soll Frau Roth angerufen werden?", "Bei unvollständiger Lieferung",
        "Nach jeder Prüfung",
        "„Nur dann, wenn“ bir koşul bildiriyor. Her durumda gönderilen şey rapor.",
        "Hier ist Frau Roth aus dem Lager. Die Ersatzteile sind jetzt da. Bitte bringen Sie den Bericht nicht zu mir, sondern direkt zur Teamleitung. Ich bin ab zwölf außer Haus.",
        "Wer bekommt den Bericht?", "Die Teamleitung", "Frau Roth",
        "Schreiben Sie der Teamleitung. Erklären Sie die Verzögerung, nennen Sie den neuen Termin und bitten Sie um Bestätigung.",
        "Ein Kollege fällt aus. Planen Sie zu zweit die Übergabe und einigen Sie sich auf eine Vertretung."
      )
    }
    switch track.level {
    case .B2:
      return Lesson(
        "Kurs abgesagt",
        "Obwohl der Fotokurs bereits bezahlt war, sagte ihn die Volkshochschule kurzfristig ab. Wer bis Freitag auf das Ersatzangebot reagiert, kann kostenlos umbuchen. Ohne Rückmeldung wird die Gebühr automatisch erstattet. Zusätzliche Fahrtkosten sind von der Erstattung ausgeschlossen.",
        "Was passiert, wenn man nichts unternimmt?", "Man erhält die Kursgebühr zurück.",
        "Man wird automatisch umgebucht.",
        "„Ohne Rückmeldung“ yanıt vermeden demek. Cuma sınırı yalnızca kurs değişikliği için.",
        "Guten Tag, hier ist die Volkshochschule. Der Ersatzkurs findet wie geplant am Samstag statt, allerdings nicht im Rathaus. Wir treffen uns gegenüber, in der Stadtbibliothek. Bringen Sie Ihre Kamera mit.",
        "Wo findet der Kurs statt?", "In der Bibliothek", "Im Rathaus",
        "Beschweren Sie sich beim Anbieter. Beschreiben Sie die Folgen der Absage, begründen Sie Ihre Forderung und setzen Sie eine Frist.",
        "Sollten öffentliche Kurse kostenlos sein? Nennen Sie ein Beispiel und reagieren Sie auf ein Gegenargument."
      )
    case .A1:
      return Lesson(
        "In der Schule", "Anna kauft einen Apfel. Wasser hat sie schon in der Tasche.",
        "Was kauft Anna?", "Einen Apfel", "Wasser", "„Schon“ zaten var anlamına gelir.",
        "Hallo Anna! Wir treffen uns um acht vor der Schule, nicht um neun.", "Wann?", "Um acht",
        "Um neun", "Schreiben Sie Anna eine kurze Einladung mit Ort und Zeit.",
        "Stellen Sie sich vor. Was essen Sie gern?")
    case .A2:
      return Lesson(
        "Neue Wohnung", "Die Miete ist günstig. Für Wasser müssen wir aber extra bezahlen.",
        "Was kostet extra Geld?", "Wasser", "Die Küche",
        "„Extra bezahlen“ ayrıca ödeme yapmak demek.",
        "Wir ziehen am Dienstag um. Kannst du am Montag schon die Taschen bringen?",
        "Wann bringt man die Taschen?", "Montag", "Dienstag",
        "Bitten Sie Ihren Nachbarn um Hilfe beim Umzug. Nennen Sie den Termin.",
        "Planen Sie einen Umzug. Wer macht was?")
    case .B1:
      return Lesson(
        "Ein Ausflug",
        "Da unser Zug Verspätung hat, erreichen wir das Museum erst um zwölf. Die Führung beginnt trotzdem um elf.",
        "Was ändert sich?", "Unsere Ankunft", "Die Führung",
        "„Trotzdem“ beklenenin aksine turun aynı saatte kaldığını gösterir.",
        "Wir können das Gepäck im Hotel lassen, aber erst ab zehn. Vorher ist niemand da.",
        "Ab wann geht das?", "Ab zehn", "Vor zehn",
        "Entschuldigen Sie sich für die Verspätung und vereinbaren Sie ein Treffen.",
        "Planen Sie einen Ausflug mit der Klasse.")
    case .C1:
      return Lesson(
        "Grenzen der Studie",
        "Die Auswertung legt einen Zusammenhang nahe. Da jedoch nur Freiwillige befragt wurden, steht der Nachweis der Übertragbarkeit noch aus.",
        "Was bleibt offen?", "Die Verallgemeinerbarkeit", "Ob Daten vorliegen",
        "„Steht noch aus“ henüz tamamlanmadı demek.",
        "Die Studie wird fortgesetzt, sofern der Rat die Finanzierung bewilligt. Eine Zusage liegt bislang nicht vor.",
        "Ist die Fortsetzung gesichert?", "Nein", "Ja",
        "Erörtern Sie die Grenzen freiwilliger Umfragen anhand eines Beispiels.",
        "Verteidigen Sie einen Vorschlag für eine repräsentativere Studie.")
    case .C2:
      return Lesson(
        "Unter Vorbehalt",
        "So bestechend die Prämisse auch anmutet, ihre Tragweite lässt sich erst ermessen, wenn selbst jene Befunde gewürdigt werden, die sie zu widerlegen scheinen.",
        "Was fordert der Autor?", "Gegenbefunde einzubeziehen", "Die These zu verwerfen",
        "„So … auch“ ile ilk izlenime bir çekince getiriliyor.",
        "Von einer Absage kann keine Rede sein. Wohl aber behält sich der Ausschuss vor, den Entwurf grundlegend zu revidieren.",
        "Was ist denkbar?", "Eine umfassende Änderung", "Eine endgültige Ablehnung",
        "Verfassen Sie einen differenzierten Kommentar zur Verantwortung der Forschung.",
        "Wägen Sie Erkenntnisfreiheit und gesellschaftliche Folgen gegeneinander ab.")
    }
  }
}
