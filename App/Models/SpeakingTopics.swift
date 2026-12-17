import Foundation

/// Original, single-speaker practice. The time is for the opening turn only.
struct SpeakingTopic: Identifiable, Hashable {
  enum Move: String {
    case introduce, exchange, describe, narrate, discuss, plan, present, clarify, negotiate, request
    var focus: String {
      switch self {
      case .introduce: return "Angaben zur Person"
      case .exchange: return "Frage und Antwort"
      case .describe: return "Beschreibung mit Details"
      case .narrate: return "Erlebnis und persönliche Reaktion"
      case .discuss: return "Position und Begründung"
      case .plan: return "Vorschlag und Absprache"
      case .present: return "Gliederung und Beispiel"
      case .clarify: return "Wiedergabe in eigenen Worten"
      case .negotiate: return "Einwand und Lösung"
      case .request: return "Höfliche Bitte und Reaktion"
      }
    }
  }

  let part, title, prompt: String
  let seconds: Int
  let move: Move
  var id: String { part + " · " + title }
  init(_ part: String, _ title: String, _ seconds: Int, _ move: Move, _ prompt: String) {
    self.part = part
    self.title = title
    self.seconds = seconds
    self.move = move
    self.prompt = prompt
  }

  static func list(for track: Track) -> [Self] {
    if track.exam == Track.beruf { return dtb }
    if track.exam == Track.plus {
      return [
        Self(
          "1 · Präsentieren", "Ein Projekt", 180, .present,
          "Stellen Sie ein Projekt aus Ihrem Beruf vor. Erläutern Sie Ziel, Team, Ihren Beitrag und das Ergebnis."
        ),
        Self(
          "2 · Diskutieren", "Vier-Tage-Woche", 90, .discuss,
          "Die Leitung will die Arbeitszeit auf vier Tage verteilen. Der Kundenservice hat Bedenken. Vergleichen Sie beide Perspektiven und beziehen Sie Stellung."
        ),
        Self(
          "3 · Verhandeln", "Liefervertrag", 90, .negotiate,
          "Sie kaufen Bürostühle für 4.000 Euro. Der Anbieter verlangt 4.500 Euro. Verhandeln Sie über Preis, Lieferzeit und Service."
        ),
      ]
    }
    if track.exam == "DTZ A2–B1" {
      let simple = track.level == .A2
      return [
        Self(
          "1 · Sich vorstellen", "Mein Alltag", 45, .introduce,
          "Stellen Sie sich vor. Wo leben Sie? Was machen Sie tagsüber? Welche Sprachen sprechen Sie?"
        ),
        Self(
          "2 · Erfahrungen", "Auf dem Markt", simple ? 45 : 75, .describe,
          "Szene: Ein Vater kauft mit seiner Tochter Obst auf dem Markt. Beschreiben Sie die Situation. "
            + (simple
              ? "Wo kaufen Sie ein?" : "Vergleichen Sie sie mit Ihren eigenen Einkaufserfahrungen.")
        ),
        Self(
          "3 · Gemeinsam planen", "Ein Umzug", 60, .plan,
          "Eine Freundin zieht um. Planen Sie gemeinsam den Tag. Wer hilft? Wie transportieren Sie die Möbel? Was brauchen Sie noch?"
        ),
      ]
    }
    if track.exam == "TestDaF" || track.exam == "DSH" {
      let digital = track.exam == "TestDaF"
      let harder = track.level == .C1
      return [
        Self(
          digital ? "Hochschulalltag" : "Kurzvortrag", "Studienwahl", digital ? 60 : 150,
          digital ? .exchange : .present,
          digital
            ? "Eine Kommilitonin überlegt, das Fach zu wechseln. Wägen Sie Gründe ab und geben Sie ihr einen konkreten Rat."
            : "Warum wechseln Studierende ihr Fach? Stellen Sie zwei Ursachen dar und erläutern Sie eine Maßnahme der Hochschule."
        ),
        Self(
          "Daten beschreiben", "Digitale Lehre", 90, .describe,
          "Anteil der Onlinekurse 2022: 20 %, 2024: 45 %, 2026: 40 % (Beispieldaten). Beschreiben Sie die Entwicklung. "
            + (harder
              ? "Grenzen Sie Beobachtungen von möglichen Erklärungen ab."
              : "Nennen Sie einen möglichen Grund.")),
        Self(
          digital ? "Stellung nehmen" : "Prüfungsgespräch", "Anwesenheitspflicht", 90, .discuss,
          "An der Hochschule soll die Teilnahme an Seminaren verpflichtend sein. "
            + (harder
              ? "Prüfen Sie die Verhältnismäßigkeit und entkräften Sie einen Einwand."
              : "Nennen Sie Vor- und Nachteile und begründen Sie Ihre Position.")),
      ]
    }
    let goethe = track.exam == "Goethe"
    let osd = track.exam == "ÖSD"
    switch track.level {
    case .A1:
      let introduction = Self(
        "1 · Sich vorstellen", "Im Deutschkurs", 30, .introduce,
        "Stellen Sie sich vor. Nennen Sie einen Namen, Ihren Wohnort, Ihre Sprachen und ein Hobby. Sie können einen Namen erfinden."
      )
      if osd {
        return [
          introduction,
          Self(
            "2 · Situation", "Im Café", 30, .describe,
            "Auf dem Tisch stehen Kaffee und Kuchen. Zwei Menschen sitzen am Fenster. Beschreiben Sie die Szene. Was trinken Sie gern?"
          ),
          Self(
            "3 · Rollenspiel", "Beim Bäcker", 25, .request,
            "Sie möchten zwei Brötchen kaufen. Bestellen Sie und fragen Sie nach dem Preis."),
        ]
      }
      return [
        introduction,
        Self(
          "2 · Informationen", "Frühstück", 25, .exchange,
          "Thema: Essen. Wort: Brot. Fragen Sie eine Person nach ihrem Frühstück. Sagen Sie auch, was Sie morgens essen."
        ),
        Self(
          "3 · Bitten", "Ein Glas Wasser", 20, .request,
          "Sie haben Durst. Bitten Sie um Wasser. Jemand fragt: „Mit oder ohne Eis?“ Antworten Sie freundlich."
        ),
      ]
    case .A2:
      if goethe {
        return [
          Self(
            "1 · Fragen zur Person", "Freizeit", 30, .exchange,
            "Fragen Sie nach einem Hobby und nach dem Wochenende. Was machen Sie selbst gern?"),
          Self(
            "2 · Von sich erzählen", "Mein Sonntag", 60, .narrate,
            "Wie verbringen Sie Ihren Sonntag? Sprechen Sie über Frühstück, Freunde und Sport."),
          picnic,
        ]
      }
      return [
        Self(
          "1 · Sich vorstellen", "Am ersten Kurstag", 45, .introduce,
          "Erzählen Sie von Ihrem Wohnort, Ihrer Familie und Ihrem Beruf. Warum lernen Sie Deutsch?"
        ),
        Self(
          "2 · Alltagsgespräch", "Verkehr", 40, .exchange,
          "Wie kommen Sie zur Arbeit oder zum Kurs? Fragen Sie Ihr Gegenüber nach dem Weg und den Kosten."
        ),
        picnic,
      ]
    case .B1:
      let plan =
        "Sie organisieren einen Ausflug für Ihren Kurs. Schlagen Sie Ziel, Termin und Verkehrsmittel vor. Fragen Sie, wer was organisiert."
      if goethe || osd {
        return [
          Self("1 · Gemeinsam planen", "Kursausflug", 70, .plan, plan),
          Self(
            "2 · Präsentation", "Handys in der Schule", 180, .present,
            "Stellen Sie das Thema vor. Berichten Sie über Ihre Erfahrung und Ihr Heimatland. Nennen Sie Vor- und Nachteile, Ihre Meinung und einen Schluss."
          ),
          Self(
            "3 · Rückmeldung", "Ein Vortrag", 45, .clarify,
            "Ihre Partnerin sagt: „Handys helfen im Unterricht, aber Nachrichten stören.“ Geben Sie Feedback und stellen Sie eine passende Frage."
          ),
        ]
      }
      return [
        Self(
          "1 · Kennenlernen", "Neue Nachbarn", 60, .introduce,
          "Stellen Sie sich vor und erzählen Sie, warum Sie hier wohnen. Fragen Sie nach Gemeinsamkeiten."
        ),
        Self(
          "2 · Über ein Thema sprechen", "Online einkaufen", 90, .discuss,
          "Mira meint: „Im Internet ist alles billiger, aber ich vermisse die Beratung.“ Geben Sie die Meinung wieder. Berichten Sie von Ihren Erfahrungen und begründen Sie Ihre Ansicht."
        ),
        Self("3 · Gemeinsam planen", "Kursausflug", 75, .plan, plan),
      ]
    case .B2:
      if goethe { return goetheTalks(advanced: false) }
      if osd { return austrian }
      return generalB2
    case .C1:
      if goethe { return goetheTalks(advanced: true) }
      if osd {
        return [
          Self(
            "Gespräch", "Stipendium", 90, .negotiate,
            "Ihr Stipendium wurde abgelehnt. Erkundigen Sie sich sachlich nach den Gründen und verhandeln Sie über Alternativen."
          ),
          Self(
            "Diskussion", "Kulturförderung", 120, .discuss,
            "Sie wählen zwischen einem Stadtteilkino und einer Konzertreihe. Vergleichen Sie den gesellschaftlichen Nutzen und einigen Sie sich."
          ),
          Self(
            "Kurzreferat", "Mobilität", 180, .present,
            "Erläutern Sie die Folgen eines kostenlosen Nahverkehrs für Umwelt und öffentliche Finanzen. Beziehen Sie begründet Stellung."
          ),
        ]
      }
      return [
        Self(
          "1A · Präsentation", "Wissen im Netz", 180, .present,
          "Macht der freie Zugang zu Informationen Bildung gerechter? Strukturieren Sie Ihren Vortrag, prüfen Sie Gegenargumente und ziehen Sie ein Fazit."
        ),
        Self(
          "1B · Zusammenfassung", "Digitaler Unterricht", 90, .clarify,
          "Ihr Partner sagt: „Digitale Kurse erreichen mehr Menschen. Ohne persönliche Betreuung steigt aber die Abbruchquote.“ Geben Sie den Gedankengang wieder und stellen Sie eine Anschlussfrage."
        ),
        Self(
          "2 · Diskussion", "Fortschritt", 120, .discuss,
          "„Geschwindigkeit ist kein Maß für Fortschritt.“ Interpretieren Sie diese Aussage, prüfen Sie sie an einem Beispiel und verteidigen Sie Ihre Position."
        ),
      ]
    case .C2:
      return [
        Self(
          goethe ? "1 · Vortrag" : "Kurzreferat", "Grenzen der Wissenschaft", 300, .present,
          "Inwiefern trägt die Forschung Verantwortung für die Folgen ihrer Ergebnisse? Differenzieren Sie zwischen Erkenntnis und Anwendung und wägen Sie einen Grenzfall ab."
        ),
        Self(
          goethe ? "2 · Diskussion" : "Debatte", "Kunst und Freiheit", 150, .discuss,
          "Nehmen Sie zur These Stellung, öffentliche Kulturförderung beeinträchtige die Kunstfreiheit. Antizipieren Sie Einwände und formulieren Sie eine differenzierte Erwiderung."
        ),
      ]
    }
  }

  private static let picnic = Self(
    "3 · Gemeinsam planen", "Picknick", 45, .plan,
    "Sie möchten ein Picknick machen. Am Samstag arbeiten Sie bis 14 Uhr. Schlagen Sie Zeit und Ort vor. Wer bringt was mit?"
  )
  private static let austrian = [
    Self(
      "1 · Kontaktgespräch", "Auf Reisen", 60, .exchange,
      "Sie lernen im Zug eine Person kennen. Sprechen Sie über Reiseziele und geben Sie einen Tipp."
    ),
    Self(
      "2 · Bildthema", "Stadtleben", 90, .describe,
      "Szene: In einer Fußgängerzone spielen Kinder neben einem vollen Straßencafé. Beschreiben und deuten Sie die Szene. Wie wichtig sind öffentliche Räume?"
    ),
    Self(
      "3 · Meinungsaustausch", "Arbeitsweg", 90, .discuss,
      "Sollten Betriebe nur noch Fahrkarten und keine Parkplätze bezahlen? Vertreten Sie einen Standpunkt und gehen Sie auf einen Einwand ein."
    ),
  ]
  private static func goetheTalks(advanced: Bool) -> [Self] {
    [
      Self(
        "1 · Vortrag", advanced ? "Forschung und Wirtschaft" : "Umwelt im Alltag",
        advanced ? 300 : 240, .present,
        advanced
          ? "Erörtern Sie, unter welchen Bedingungen private Unternehmen Hochschulforschung finanzieren sollten. Diskutieren Sie Alternativen und Risiken anhand eines Beispiels."
          : "Beschreiben Sie mehrere Möglichkeiten, Abfall zu vermeiden. Bewerten Sie Vor- und Nachteile und erläutern Sie eine Möglichkeit genauer."
      ),
      Self(
        "2 · Diskussion", advanced ? "Stimmrecht" : "Homeoffice", 100, .discuss,
        advanced
          ? "Sollte das Wahlalter gesenkt werden? Wägen Sie politische Teilhabe und Urteilsfähigkeit gegeneinander ab."
          : "Sollten alle Beschäftigten von zu Hause arbeiten dürfen? Reagieren Sie auf den Einwand, dass der Teamgeist leidet."
      ),
    ]
  }

  private static let generalB2: [Self] = {
    let topics = [
      (
        "Eine Reise",
        "Wohin sind Sie gereist? Erzählen Sie von einer unerwarteten Begegnung und davon, was Sie mitgenommen haben."
      ),
      (
        "Ein Buch",
        "Stellen Sie ein Buch vor, das Sie beschäftigt hat. Erzählen Sie von einer Figur und Ihrer Reaktion auf die Geschichte."
      ),
      (
        "Ein Film",
        "Erzählen Sie von einem Filmabend. Worum ging es und welche Szene blieb Ihnen besonders in Erinnerung?"
      ),
      (
        "Ein Konzert",
        "Schildern Sie ein Konzert. Wie war die Stimmung, wer war dabei und warum war der Abend besonders?"
      ),
      (
        "Ein Sportereignis",
        "Berichten Sie über einen Wettkampf, den Sie miterlebt haben. Was war der spannendste Moment und wie ging es aus?"
      ),
      (
        "Ein wichtiger Mensch",
        "Erzählen Sie von einer Person, die Sie geprägt hat. Schildern Sie eine konkrete gemeinsame Situation."
      ),
      (
        "Eine Entscheidung",
        "Berichten Sie über eine Erfahrung, die Ihr Leben verändert hat. Wie haben Sie damals entschieden und wie sehen Sie das heute?"
      ),
    ]
    return topics.map { Self("1 · Über Erfahrungen sprechen", $0.0, 90, .narrate, $0.1) } + [
      Self(
        "2 · Diskussion", "Autofreie Innenstadt", 100, .discuss,
        "Eine Stadt plant ein autofreies Zentrum. Händler fürchten Umsatzeinbußen, Anwohner erwarten weniger Lärm. Fassen Sie beide Positionen zusammen, bringen Sie Ihre Erfahrung ein und begründen Sie Ihre Meinung."
      ),
      Self(
        "3 · Gemeinsam planen", "Ein Nachbarschaftsfest", 80, .plan,
        "Für ein Nachbarschaftsfest stehen 300 Euro zur Verfügung. Machen Sie Vorschläge zu Ort, Programm und Kosten. Vereinbaren Sie eine Aufgabenverteilung."
      ),
    ]
  }()
  private static let dtb: [Self] = {
    let topics = [
      (
        "Ein Arbeitgeber",
        "Stellen Sie einen Betrieb vor, den Sie gut kennen. Erklären Sie, was er anbietet, wie ein Team dort arbeitet und was ihn besonders macht."
      ),
      (
        "Arbeitsumfeld",
        "Was brauchen Sie, um gut arbeiten zu können? Erläutern Sie zwei Bedingungen an einem Beispiel aus Ihrem Arbeitsleben."
      ),
      (
        "Berufswahl",
        "Wie sind Sie zu Ihrem Beruf gekommen? Beschreiben Sie einen Wendepunkt und seine Folgen für Ihren heutigen Alltag."
      ),
      (
        "Berufliches Vorbild",
        "Stellen Sie eine Person vor, von der Sie beruflich gelernt haben. Wie hat sich dadurch Ihre Arbeitsweise verändert?"
      ),
      (
        "Stellensuche",
        "Wie würden Sie in einem Land Ihrer Wahl eine passende Stelle finden? Beschreiben Sie die Schritte von der Suche bis zur Bewerbung."
      ),
      (
        "Vorstellungsgespräch",
        "Wie bereiten Sie sich auf ein Vorstellungsgespräch in Ihrer Branche vor? Nennen Sie eine typische Frage und Ihre Strategie."
      ),
      (
        "Produkt oder Dienstleistung",
        "Stellen Sie ein Angebot aus Ihrer Branche vor. Für wen ist es gedacht? Erklären Sie Nutzen und Grenzen an einem konkreten Fall."
      ),
      (
        "Selbstständigkeit",
        "Sie gründen ein Unternehmen. Stellen Sie Ihre Zielgruppe, Ihr Angebot und einen Vorteil gegenüber der Konkurrenz vor."
      ),
    ]
    return topics.map { Self("1A + 1B · Thema und Prüferfragen", $0.0, 120, .present, $0.1) } + [
      Self(
        "1C · Einen Aspekt erläutern", "Schichttausch", 30, .clarify,
        "Ihr Partner sagt: „Bei uns können zwei Kollegen Schichten tauschen, wenn die Teamleitung vorher zustimmt.“ Erklären Sie die Bedingung mit eigenen Worten."
      ),
      Self(
        "2 · Kollegengespräch", "Mittagspause", 45, .exchange,
        "Ihre Kollegin sagt: „Ich würde in der Pause gern öfter rausgehen.“ Reagieren Sie, erzählen Sie von Ihrer Pause und fragen Sie nach ihren Plänen."
      ),
      Self(
        "3 · Lösungswege diskutieren", "Beschädigte Ware", 90, .negotiate,
        "Mehrere Kunden haben beschädigte Pakete erhalten. Ein Kollege möchte nur die Ware ersetzen. Besprechen Sie Sofortmaßnahmen, Kundenkontakt und eine langfristige Änderung beim Versand."
      ),
    ]
  }()
}
