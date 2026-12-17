extension ListeningDialogue {
  static let advanced: [ListeningDialogue] = [
    .init(
      "Wer fehlt in der Studie?",
      turns: [
        "Ihre Untersuchung zeigt, dass sich Beschäftigte im Homeoffice seltener krankmelden. Ein Argument für mehr Heimarbeit?",
        "Mit dieser Schlussfolgerung wäre ich vorsichtig. Teilgenommen haben ausschließlich Betriebe, in denen die Beschäftigten ihren Arbeitsort selbst wählen dürfen.",
        "Sie vermuten also, dass die Wahlfreiheit entscheidend ist?",
        "Sie könnte zumindest einen Teil des Effekts erklären. Hinzu kommt, dass wir Krankmeldungen erfasst haben, nicht den tatsächlichen Gesundheitszustand.",
        "Wie wollen Sie diese beiden Größen künftig auseinanderhalten?",
        "Wir bitten eine Teilgruppe, unabhängig von Fehlzeiten ein Gesundheitstagebuch zu führen. Ob sich dafür genügend Freiwillige finden, ist allerdings offen.",
      ],
      questions: [
        .choice(
          2, "Was schränkt die Aussagekraft des Ergebnisses ein?",
          "Die Teilnahme war für alle Betriebe verpflichtend.",
          "Die Betriebe teilen ein besonderes Merkmal.",
          "Es wurden nur sehr kleine Unternehmen befragt.", answer: 1),
        .choice(
          4, "Welcher Unterschied ist der Forscherin wichtig?",
          "Die Dauer einer Erkrankung entspricht stets der Fehlzeit.",
          "Eine fehlende Krankmeldung belegt keine Gesundheit.",
          "Die Wahlfreiheit wirkt sich ausschließlich auf die Gesundheit aus.", answer: 1),
        .choice(
          6, "Was ist für die nächste Phase vorgesehen?",
          "Zusätzliche Selbstauskünfte einer Teilgruppe.",
          "Der Ausschluss freiwilliger Teilnehmer.",
          "Eine Pflichtuntersuchung sämtlicher Beschäftigter.", answer: 0),
      ]),
    .init(
      "Eine Rangliste ohne Sieger",
      turns: [
        "Sie haben die Hochschulrangliste abgeschafft. Halten Sie Vergleiche grundsätzlich für unseriös?",
        "Keineswegs. Unser Problem war das Zusammenrechnen von Betreuung, Forschung und Berufseinstieg zu einer einzigen Zahl. Die Gewichtung entsprach selten den Anliegen der Studieninteressierten.",
        "Was sehen die Nutzer stattdessen?",
        "Sie wählen selbst zwei oder drei Merkmale aus. Angezeigt werden Gruppen vergleichbarer Einrichtungen. Auf einzelne Plätze verzichten wir, weil geringe Unterschiede oft statistisch bedeutungslos sind.",
        "Hat sich die Nutzung dadurch verändert?",
        "Die Besucher bleiben länger auf der Seite, rufen aber weniger Hochschulprofile auf. Ob sie gezielter suchen oder sich schlechter zurechtfinden, wissen wir noch nicht.",
      ],
      questions: [
        .choice(
          2, "Wogegen richtete sich die Kritik am früheren Verfahren?",
          "Gegen die vorgegebene Gewichtung unterschiedlicher Merkmale.",
          "Gegen die Berücksichtigung der Betreuung überhaupt.",
          "Gegen die Befragung von Studieninteressierten.", answer: 0),
        .choice(
          4, "Warum werden Gruppen gebildet?", "Um unbedeutende Abstände nicht überzubewerten.",
          "Um Bewerber nach Leistung einzuteilen.", "Um allen Hochschulen denselben Wert zu geben.",
          answer: 0),
        .choice(
          6, "Welche Schlussfolgerung lässt das Nutzungsverhalten zu?",
          "Die Orientierung hat sich nachweislich verbessert.",
          "Die Ursache für die längeren Besuche ist unklar.",
          "Das Interesse an der Seite hat eindeutig abgenommen.", answer: 1),
      ]),
    .init(
      "Nach Ladenschluss",
      turns: [
        "Seit der Eröffnung des Kulturzentrums kommen wieder mehr Menschen in die Innenstadt. Ist die Krise damit überwunden?",
        "Das wäre voreilig. Unsere Sensoren registrieren auch dieselbe Person mehrfach. Außerdem konzentriert sich der Zuwachs auf die Zeit nach neunzehn Uhr, wenn der Einzelhandel längst geschlossen hat.",
        "Wer profitiert dann von der Entwicklung?",
        "Nach Angaben der Wirte vor allem die Gastronomie. Ob die zusätzlichen Einnahmen ihre höheren Personalkosten ausgleichen, wird sich erst beim Jahresabschluss zeigen.",
        "Würden Sie den Läden also längere Öffnungszeiten empfehlen?",
        "Zunächst würde ich mit einzelnen gemeinsamen Abendveranstaltungen erproben, ob aus dem zusätzlichen Publikum tatsächlich Kundschaft wird.",
      ],
      questions: [
        .choice(
          2, "Welche Grenze hat die Messung?",
          "Sie unterscheidet nicht zuverlässig zwischen Besuchen und Besuchern.",
          "Sie erfasst nur Menschen in Geschäften.", "Sie endet täglich um neunzehn Uhr.", answer: 0
        ),
        .choice(
          4, "Welche wirtschaftliche Frage bleibt offen?",
          "Ob sich der zusätzliche Umsatz für die Wirte rechnet.",
          "Ob die Gastronomie mehr Personal entlassen hat.",
          "Ob die Geschäfte abends überhaupt öffnen dürfen.", answer: 0),
        .choice(
          6, "Was empfiehlt der Gast?", "Zeitlich begrenzte Versuche mit Abendangeboten.",
          "Die sofortige Verlängerung aller Öffnungszeiten.", "Eine Verlegung des Kulturzentrums.",
          answer: 0),
      ]),
    .init(
      "Original oder Datei?",
      turns: [
        "Künftig sollen alle Bestände digital zugänglich sein. Warum lassen Sie ausgerechnet die am häufigsten bestellten Akten noch liegen?",
        "Deren Papier ist stabil. Vorrang haben Unterlagen, die bei jeder Benutzung weiter zerfallen. Für einige ist die Digitalisierung buchstäblich die letzte Gelegenheit, den Inhalt zu sichern.",
        "Werden die Originale anschließend ausgesondert?",
        "Im Gegenteil. Wasserzeichen, Bindung und handschriftliche Ergänzungen verraten viel über die Entstehung. Ein Scan bildet davon nur einen Ausschnitt ab.",
        "Und wann können wir die ersten Dateien im Netz sehen?",
        "Lesbar sind sie schon im Lesesaal. Vor der Freischaltung im Internet müssen wir die Rechte Dritter einzeln prüfen.",
      ],
      questions: [
        .choice(
          2, "Was entscheidet über die Reihenfolge der Digitalisierung?",
          "Die Gefahr eines Substanzverlusts.", "Das Alter der Benutzer.",
          "Die Anzahl bisheriger Bestellungen.", answer: 0),
        .choice(
          4, "Warum werden die Vorlagen aufbewahrt?",
          "Ihre materiellen Eigenschaften sind selbst Quellen.",
          "Die Dateien können im Lesesaal nicht geöffnet werden.",
          "Die Aufnahmen sind durchweg unleserlich.", answer: 0),
        .choice(
          6, "Was verzögert den Onlinezugang?", "Die fehlende technische Ausstattung.",
          "Eine rechtliche Einzelfallprüfung.", "Der Umzug in einen neuen Lesesaal.", answer: 1),
      ]),
    .init(
      "Vier Tage im Betrieb",
      turns: [
        "Nach der Umstellung auf vier Arbeitstage stieg die Produktion pro Stunde. Haben Ihre Beschäftigten nun tatsächlich mehr Freizeit?",
        "Im ersten Versuch verteilten wir dieselben Wochenstunden auf vier Tage. Erst im zweiten Halbjahr reduzierten wir die Arbeitszeit bei gleichem Gehalt.",
        "Und wann trat der Produktivitätsgewinn ein?",
        "Schon in der ersten Phase. Damals strichen wir außerdem mehrere Besprechungen. Welchen Anteil das jeweils hatte, können wir im Rückblick nicht trennen.",
        "Wie beurteilt die Belegschaft die längeren Tage?",
        "Wer weit pendelt, begrüßt den freien Tag. Für Eltern mit festen Abholzeiten waren die langen Schichten zunächst ein Problem. Deshalb kann man mittlerweile auch fünf kürzere Tage wählen.",
      ],
      questions: [
        .choice(
          2, "Was änderte sich erst im zweiten Halbjahr?", "Die Zahl der Wochenstunden sank.",
          "Die Arbeitswoche wurde erstmals auf vier Tage verteilt.", "Das Gehalt wurde gekürzt.",
          answer: 0),
        .choice(
          4, "Weshalb ist die Ursache des Produktivitätsgewinns unklar?",
          "In beiden Phasen galten unterschiedliche Löhne.",
          "Die Messung begann erst im zweiten Jahr.",
          "Zeitgleich änderte sich die Organisation der Sitzungen.", answer: 2),
        .choice(
          6, "Wie reagierte der Betrieb auf Betreuungsprobleme?",
          "Er schaffte den freien Tag für alle ab.", "Er ließ alternativ kürzere Arbeitstage zu.",
          "Er schrieb eine einheitliche Schicht vor.", answer: 1),
      ]),
    .init(
      "Sommer in der Stadt",
      turns: [
        "Sie schlagen vor, die Fördermittel für Klimaanlagen in Baumpflanzungen umzuleiten. Hilft das den Menschen beim nächsten heißen Sommer?",
        "Ein junger Baum ersetzt kurzfristig keine Kühlung. Für Pflegeheime wollen wir die bisherigen Zuschüsse deshalb ausdrücklich beibehalten.",
        "Wo würden Sie dann umsteuern?",
        "Bei öffentlichen Plätzen. Dort zählt nicht nur die Temperatur im Schatten. Unversiegelter Boden speichert Regenwasser und entlastet bei Starkregen die Kanalisation.",
        "Die Stadt verweist auf die hohen Pflegekosten.",
        "Zu Recht. In unseren Berechnungen fehlen bislang die Kosten für die Bewässerung in trockenen Jahren. Ohne diese Zahl würde ich keine flächendeckende Umsetzung empfehlen.",
      ],
      questions: [
        .choice(
          2, "Für welche Einrichtungen soll die bisherige Förderung fortbestehen?",
          "Ausschließlich für Schulen.", "Für Pflegeheime.", "Für alle öffentlichen Plätze.",
          answer: 1),
        .choice(
          4, "Welchen weiteren Vorteil nennt der Gast?",
          "Der Boden kann einen Teil des Niederschlags aufnehmen.",
          "Junge Bäume benötigen keine Bewässerung.",
          "Die Kanalisation wird vollständig überflüssig.", answer: 0),
        .choice(
          6, "Wovon hängt eine umfassende Empfehlung noch ab?",
          "Von einer Erhöhung der Zuschüsse für Klimaanlagen.",
          "Von einem Verbot neuer Pflegeheime.", "Von einer vollständigeren Kostenrechnung.",
          answer: 2),
      ]),
    .init(
      "Der Algorithmus am Schalter",
      turns: [
        "Ihr Programm erkennt fehlerhafte Anträge angeblich genauer als ein Mensch. Wozu brauchen Sie noch eine zweite Prüfung?",
        "Der Durchschnitt täuscht. Bei den häufigsten Formularen ist die Software überlegen. Bei seltenen Kombinationen von Nachweisen übersieht sie dagegen fast jeden fünften Fehler.",
        "Könnte man sie gezielt mit solchen Fällen trainieren?",
        "Im Prinzip ja. Aus Datenschutzgründen dürfen wir abgeschlossene Verfahren aber nur mit ausdrücklicher Einwilligung erneut verwenden. Die erhalten wir bislang selten.",
        "Wer trifft im Zweifelsfall die Entscheidung?",
        "Die zuständige Sachbearbeitung. Das Programm darf auf Unstimmigkeiten hinweisen, aber keinen Antrag zurückweisen.",
      ],
      questions: [
        .choice(
          2, "Wo liegen die Schwächen des Programms?",
          "Bei ungewöhnlichen Zusammenstellungen von Unterlagen.",
          "Bei der Berechnung des Durchschnitts.", "Bei den häufigsten Standardformularen.",
          answer: 0),
        .choice(
          4, "Was erschwert ein gezieltes Training?",
          "Die alten Verfahren wurden nie abgeschlossen.",
          "Es fehlen Zustimmungen zur erneuten Datennutzung.",
          "Einwilligungen sind gesetzlich ausgeschlossen.", answer: 1),
        .choice(
          6, "Welche Befugnis hat die Software?",
          "Sie darf die Einwilligung der Antragsteller ersetzen.",
          "Sie darf Zweifelsfälle abschließend ablehnen.", "Sie darf mögliche Fehler markieren.",
          answer: 2),
      ]),
    .init(
      "Was zählt im Seminar?",
      turns: [
        "Sie haben die Abschlussklausur durch ein Portfolio ersetzt. Ist das nicht einfach eine Sammlung besonders gelungener Arbeiten?",
        "Genau das wollten wir vermeiden. Zu jedem fertigen Text muss ein früher Entwurf eingereicht werden, zusammen mit einer Begründung der wichtigsten Änderungen.",
        "Bewerten Sie dann die Zahl der Korrekturen?",
        "Nein. Auch wer einen Einwand begründet zurückweist, zeigt, dass er sich mit der Rückmeldung auseinandergesetzt hat. Entscheidend ist die Qualität der Begründung.",
        "Ist das für die Lehrenden aufwendiger?",
        "Die Lektüre schon. Dafür entfallen die mündlichen Nachprüfungen. Über das ganze Semester gerechnet ist der Aufwand nahezu gleich geblieben.",
      ],
      questions: [
        .choice(
          2, "Was müssen die Studierenden zusätzlich zur Endfassung einreichen?",
          "Nur die beste Rückmeldung aus der Gruppe.", "Eine Liste sämtlicher besuchter Sitzungen.",
          "Eine Vorfassung und eine Erläuterung der Überarbeitung.", answer: 2),
        .choice(
          4, "Wie kann man auch ohne Übernahme eines Vorschlags überzeugen?",
          "Indem man die Ablehnung nachvollziehbar begründet.",
          "Indem man keine Rückmeldung einholt.",
          "Indem man möglichst viele andere Stellen ändert.", answer: 0),
        .choice(
          6, "Was gleicht die längere Lektüre weitgehend aus?", "Die geringere Teilnehmerzahl.",
          "Die Verkürzung des Semesters.", "Der Wegfall weiterer Prüfungen.", answer: 2),
      ]),
    .init(
      "Das Los entscheidet",
      turns: [
        "Die Mitglieder Ihres Bürgerrats werden ausgelost. Ist die Gruppe damit automatisch repräsentativ?",
        "Nur die Einladung beruht auf Zufall. Ob jemand zusagt, hängt unter anderem davon ab, ob er sich einen freien Samstag leisten kann.",
        "Wie wirken Sie dem entgegen?",
        "Wir übernehmen Fahrtkosten und bieten Kinderbetreuung an. Seitdem beteiligen sich mehr Alleinerziehende. Menschen im Schichtdienst bleiben allerdings unterrepräsentiert.",
        "Und was passiert mit den Empfehlungen des Bürgerrats?",
        "Die Gemeinde muss sie nicht umsetzen. Weicht sie davon ab, muss sie die Gründe jedoch in einer öffentlichen Sitzung darlegen.",
      ],
      questions: [
        .choice(
          2, "Was relativiert den Effekt der Auslosung?",
          "Die Beratungen finden ausschließlich online statt.",
          "Die Eingeladenen entscheiden selbst über ihre Teilnahme.",
          "Die Gemeinde bestimmt alle Teilnehmer im Voraus.", answer: 1),
        .choice(
          4, "Welche Veränderung wurde beobachtet?",
          "Die Gemeinde hat die Fahrtkostenerstattung beendet.",
          "Schichtarbeitende bilden inzwischen die Mehrheit.",
          "Mehr Menschen, die allein Kinder erziehen, nehmen teil.", answer: 2),
        .choice(
          6, "Wozu ist die Gemeinde bei einer Abweichung verpflichtet?",
          "Zur verbindlichen Übernahme des Vorschlags.", "Zur öffentlichen Begründung.",
          "Zur Durchführung eines zweiten Losverfahrens.", answer: 1),
      ]),
    .init(
      "Lernort Bibliothek",
      turns: [
        "Die Bibliothek zählt seit Einführung der Sonntagsöffnung deutlich mehr Besuche, aber kaum zusätzliche Ausleihen. Ist das kein Widerspruch?",
        "Nur wenn man unseren Erfolg an der Zahl verliehener Bücher misst. Gerade am Wochenende sind die Arbeitsplätze schon kurz nach Öffnung belegt.",
        "Steht den Lernenden dann auch Fachpersonal zur Verfügung?",
        "Sonntags ist lediglich ein Sicherheitsdienst vor Ort. Fragen können die Nutzer digital hinterlassen. Die Antworten erhalten sie am nächsten Werktag.",
        "Werden künftig weitere Zweigstellen sonntags öffnen?",
        "Die dafür nötigen Mittel sind beantragt, aber noch nicht bewilligt. Bis zur Entscheidung verlängern wir versuchsweise die Öffnung am Freitagabend.",
      ],
      questions: [
        .choice(
          2, "Womit erklärt die Leitung das Ergebnis?",
          "Die Zahl der Arbeitsplätze wurde erheblich reduziert.",
          "Die Ausleihstatistik erfasst das Wochenende nicht.",
          "Die Räume werden verstärkt zum Arbeiten genutzt.", answer: 2),
        .choice(
          4, "Wann ist mit einer fachlichen Antwort auf eine Sonntagsanfrage zu rechnen?",
          "Erst am darauffolgenden Sonntag.", "Noch am selben Vormittag.", "Am nächsten Werktag.",
          answer: 2),
        .choice(
          6, "Was ist bereits beschlossen?", "Die Sonntagsöffnung aller Zweigstellen.",
          "Die dauerhafte Einstellung zusätzlicher Fachkräfte.",
          "Ein Versuch mit längeren Öffnungszeiten am Freitag.", answer: 2),
      ]),
  ]
}
