extension ListeningDialogue {
  static let debates: [ListeningDialogue] = [
    .init(
      "Zweifel als Methode",
      turns: [
        "Ihr Gutachten räumt der Gegenthese ungewöhnlich viel Raum ein. Ist Ihnen das Vertrauen in Ihre eigenen Befunde abhandengekommen?",
        "Das Gegenteil trifft zu. Eine These, die nur unter Ausschluss der stärksten Einwände Bestand hat, verdiente mein Vertrauen von vornherein nicht.",
        "Aber Ihre Kritiker werfen Ihnen vor, Sie hätten die Einwände durch die Auswahl bereits entschärft.",
        "Der Vorwurf träfe zu, hätte ich die Auswahl selbst getroffen. Die Passagen hat eine Kollegin zusammengestellt, die meinen Ansatz seit Jahren öffentlich bestreitet.",
        "Dann betrachten Sie die Kontroverse als erledigt?",
        "Allenfalls den Streit über die Auswahl. Was aus den Befunden folgt, steht auf einem anderen Blatt.",
      ],
      questions: [
        .choice(
          2, "Welche Funktion haben die Einwände für den Gast?",
          "Sie ersetzen eine Überprüfung der Befunde.",
          "Sie sollen den Rückzug aus der Debatte vorbereiten.",
          "Sie dienen als Belastungsprobe für die eigene These.", answer: 2),
        .choice(
          4, "Was entkräftet der Hinweis auf die Kollegin?",
          "Die Behauptung, die Kollegin vertrete einen Gegenstandpunkt.",
          "Den Verdacht, nur leicht widerlegbare Kritik sei ausgewählt worden.",
          "Die Annahme, es gebe überhaupt empirische Befunde.", answer: 1),
        .choice(
          6, "Worauf beschränkt sich die beanspruchte Klärung?",
          "Auf die Gültigkeit aller Schlussfolgerungen.", "Auf eine Frage des Verfahrens.",
          "Auf die Unabhängigkeit der gesamten Forschung.", answer: 1),
      ]),
    .init(
      "Die fehlende Hälfte eines Briefwechsels",
      turns: [
        "In Ihrer Edition fehlen sämtliche Antworten. Spricht das nicht für einen recht einseitigen Austausch?",
        "Einseitig ist zunächst nur das, was uns überliefert ist. Mehrfach bedankt sich die Verfasserin ausdrücklich für Post, die uns nicht vorliegt.",
        "Weshalb verzichten Sie dann darauf, den wahrscheinlichen Inhalt dieser Briefe aus den Reaktionen zu erschließen?",
        "Im Kommentar habe ich das durchaus gewagt. Im Haupttext hätte eine solche Rekonstruktion den Anschein einer Gewissheit erweckt, die sich aus den Quellen nicht gewinnen lässt.",
        "Die Lücken bleiben also sichtbar?",
        "Ja. Sie sind ihrerseits ein Befund, allerdings einer über die Geschichte des Archivs.",
      ],
      questions: [
        .choice(
          2, "Worin liegt der Einwand gegen die Eingangsfrage?",
          "Sie verkennt die zeitliche Reihenfolge der erhaltenen Briefe.",
          "Sie hält eine ausdrücklich bestätigte Antwort für authentisch.",
          "Sie setzt die Quellenlage mit dem damaligen Geschehen gleich.", answer: 2),
        .choice(
          4, "Welches Prinzip leitet die editorische Trennung?",
          "Fehlende Briefe sollen im Haupttext sprachlich angeglichen werden.",
          "Im Kommentar dürfen nur Gewissheiten stehen.",
          "Vermutungen sollen als solche erkennbar bleiben.", answer: 2),
        .choice(
          6, "Worüber geben die Lücken nach Ansicht des Gastes Auskunft?",
          "Über die Motive des Adressaten.", "Über die Überlieferungsgeschichte.",
          "Über das Ende der persönlichen Beziehung.", answer: 1),
      ]),
    .init(
      "Wie weit darf Satire gehen?",
      turns: [
        "Ihrer Kritik zufolge ist die Darstellung völlig überzogen. Ist das nicht gerade der Witz an einer Karikatur?",
        "Wäre Überzeichnung mein Einwand, müsste ich der Gattung als solcher den Prozess machen. Mich stört, wohin die Zeichnung den Blick lenkt.",
        "Nämlich auf die Betroffenen statt auf die Verhältnisse?",
        "Genauer gesagt, sie erklärt die Betroffenen zur Ursache jener Verhältnisse, unter denen sie leiden. Die Bildunterschrift behauptet zwar das Gegenteil, doch gegen die Pointe kommt sie nicht an.",
        "Hätte eine ausführlichere Erläuterung geholfen?",
        "Sie hätte womöglich die Absicht gerettet. Ob damit auch die Zeichnung gerettet wäre, bezweifle ich.",
      ],
      questions: [
        .choice(
          2, "Wie begegnet der Gast der ersten Frage?",
          "Er erklärt jede Kritik an der Gattung für illegitim.",
          "Er bestreitet, dass Satire überzeichnen dürfe.",
          "Er weist die ihm zugeschriebene Begründung zurück.", answer: 2),
        .choice(
          4, "Welchen Effekt schreibt er der Zeichnung zu?",
          "Sie kehrt den Zusammenhang von Ursache und Betroffenheit um.",
          "Sie macht die Bildunterschrift zum eigentlichen Gegenstand der Kritik.",
          "Sie lenkt ausschließlich auf gesellschaftliche Strukturen.", answer: 0),
        .choice(
          6, "Was wird über eine zusätzliche Erklärung angedeutet?",
          "Sie hätte die Wirkung der Zeichnung mit Sicherheit umgekehrt.",
          "Sie hätte die Absicht erst recht verschleiert.",
          "Eine verständliche Absicht garantiert keine gelungene Darstellung.", answer: 2),
      ]),
    .init(
      "Eine teure Ersparnis",
      turns: [
        "Sie haben die Bilanz als Musterbeispiel einer geglückten Einsparung bezeichnet. Das klingt nach einem Sinneswandel.",
        "Ich sprach ausdrücklich von der Bilanz der Behörde. Seit die Anträge digital gestellt werden, fällt dort ein beträchtlicher Teil der Erfassung weg.",
        "Und die Arbeit ist damit verschwunden?",
        "Sie ist gewandert. Was früher eine Sachbearbeiterin in fünf Minuten erledigte, kostet einen ungeübten Antragsteller womöglich einen ganzen Abend.",
        "Sie plädieren also für die Rückkehr zum Papier?",
        "Keineswegs. Ich plädiere dafür, auch jenen Aufwand zu beziffern, der in keiner behördlichen Kostenstelle auftaucht. Das Ergebnis einer solchen Rechnung würde mich selbst interessieren.",
      ],
      questions: [
        .choice(
          2, "Wie ist das anfängliche Lob zu verstehen?",
          "Es widerruft die frühere Kritik uneingeschränkt.",
          "Es bezieht die Zeit der Antragsteller ausdrücklich ein.",
          "Es ist auf die Perspektive einer einzelnen Institution begrenzt.", answer: 2),
        .choice(
          4, "Welche Verschiebung beschreibt der Gast?",
          "Eine Tätigkeit wird auf die Nutzer verlagert.",
          "Das Verfahren ist für alle Beteiligten gleichermaßen kürzer.",
          "Die Behörde bearbeitet abends mehr Anträge.", answer: 0),
        .choice(
          6, "Welches Ergebnis nimmt der Gast vorweg?",
          "Er sagt einen sicheren finanziellen Verlust der Behörde voraus.",
          "Er lässt den Ausgang einer umfassenderen Rechnung offen.",
          "Er hält die Überlegenheit des Papierverfahrens für erwiesen.", answer: 1),
      ]),
    .init(
      "Die widerspenstige Übersetzung",
      turns: [
        "Der neue Roman liest sich auf Deutsch geradezu mühelos. Kann man einer Übersetzung ein größeres Kompliment machen?",
        "Das käme auf den Roman an. Hier muss man sich im Original durch ein Dickicht abgebrochener Sätze arbeiten. Der Erzähler ringt förmlich um jedes Wort.",
        "Aber wäre die Nachahmung dieser Brüche im Deutschen nicht gekünstelt?",
        "Eine mechanische Nachahmung gewiss. Nur hätte man den Widerstand auch mit anderen sprachlichen Mitteln spürbar machen können.",
        "Die viel gerühmte Eleganz der Übersetzung wäre demnach ein Mangel?",
        "An den Stellen, an denen dem Erzähler die Sprache versagt, schon. In den Landschaftsschilderungen halte ich sie für einen Glücksfall.",
      ],
      questions: [
        .choice(
          2, "Was stellt der Gast grundsätzlich infrage?",
          "Dass literarische Texte überhaupt übertragbar seien.",
          "Dass der Erzähler im Original sprachliche Schwierigkeiten habe.",
          "Dass leichte Lesbarkeit unabhängig vom Werk ein Qualitätsmerkmal sei.", answer: 2),
        .choice(
          4, "Welche Alternative deutet der Gast an?", "Eine durchgehende sprachliche Glättung.",
          "Eine möglichst genaue Übernahme jedes Satzabbruchs.",
          "Eine vergleichbare Wirkung mit abweichenden Mitteln.", answer: 2),
        .choice(
          6, "Wovon hängt das Urteil über die Eleganz ab?",
          "Von der jeweiligen erzählerischen Funktion.", "Vom Ruf des Übersetzers.",
          "Vom Umfang der übersetzten Passage.", answer: 0),
      ]),
    .init(
      "Keine Zeit gewonnen",
      turns: [
        "Ihre Beschäftigten beantworten Anfragen inzwischen doppelt so schnell. Wo bleibt die gewonnene Zeit?",
        "Sie steckt in den Anfragen, die uns früher niemand gestellt hätte. Wer innerhalb von Minuten eine Antwort erwartet, schreibt auch wegen einer Kleinigkeit.",
        "Liegt das Problem dann nicht eher bei den Absendern?",
        "Wir haben deren Erwartungen selbst erzeugt, indem wir jede Verkürzung der Antwortzeit als Fortschritt beworben haben.",
        "Und nun lassen Sie die Leute absichtlich warten?",
        "Wir nennen verbindliche Zeitfenster. Wer weiß, bis wann er mit einer Antwort rechnen kann, hakt erfahrungsgemäß seltener nach. Wann innerhalb dieser Frist wir antworten, bleibt uns überlassen.",
      ],
      questions: [
        .choice(
          2, "Wie erklärt sich der ausbleibende Zeitgewinn?",
          "Das beschleunigte Angebot hat zusätzliche Nachfrage erzeugt.",
          "Die Bearbeitung einzelner Anfragen ist aufwendiger geworden.",
          "Die Zahl der Beschäftigten hat sich halbiert.", answer: 0),
        .choice(
          4, "Wem schreibt der Gast Mitverantwortung zu?", "Der eigenen Außendarstellung.",
          "Ausschließlich den Absendern.", "Einer unzuverlässigen Technik.", answer: 0),
        .choice(
          6, "Was bezweckt die neue Regelung?", "Den Verzicht auf konkrete Fristen.",
          "Planbarkeit ohne den Zwang zur sofortigen Reaktion.",
          "Eine künstliche Verzögerung jeder einzelnen Antwort.", answer: 1),
      ]),
    .init(
      "Die Stadt in Zahlen",
      turns: [
        "Wenn eine Kommune ihre Ziele messbar macht, setzt sie sich doch der Kontrolle aus. Wo liegt Ihr Einwand?",
        "In der Reihenfolge. Man einigt sich längst nicht mehr auf ein Ziel und sucht dann nach einem Maßstab. Man schaut, welche Zahlen verfügbar sind, und erklärt deren Verbesserung zum Ziel.",
        "Können Sie das an einem Beispiel erläutern?",
        "Die Zahl neu gepflanzter Bäume lässt sich bequem erfassen. Ob man an einem heißen Nachmittag einen schattigen Weg zur Schule findet, steht in dieser Statistik nicht.",
        "Würden Sie die Statistik streichen?",
        "Ich würde ihr eine Karte der tatsächlich beschatteten Wege zur Seite stellen. Schon die Abweichung zwischen beiden wäre aufschlussreich.",
      ],
      questions: [
        .choice(
          2, "Welche Entwicklung wird kritisiert?",
          "Die Verwaltung veröffentlicht zu wenige Zahlen.",
          "Die Verfügbarkeit von Daten bestimmt zunehmend die Zielsetzung.",
          "Kommunale Ziele werden der Kontrolle vollständig entzogen.", answer: 1),
        .choice(
          4, "Was illustriert das Beispiel der Bäume?",
          "Die Unmöglichkeit, Pflanzungen zuverlässig zu zählen.",
          "Den nachgewiesenen Rückgang schattiger Schulwege.",
          "Die Differenz zwischen einer Maßnahme und ihrem erfahrbaren Nutzen.", answer: 2),
        .choice(
          6, "Was verspricht sich der Gast vom zweiten Instrument?",
          "Erkenntnisse aus dem Vergleich zweier Perspektiven.",
          "Den Verzicht auf quantitative Angaben.",
          "Eine Bestätigung, dass beide Größen immer übereinstimmen.", answer: 0),
      ]),
    .init(
      "Ein Denkmal im Streit",
      turns: [
        "Sie haben gegen den Abriss gestimmt, obwohl Sie die geehrte Person für denkbar ungeeignet halten. Wie passt das zusammen?",
        "Die Ehrung möchte ich beenden. Ob man dazu auch die Spur dieser Ehrung beseitigen muss, scheint mir eine ganz andere Frage.",
        "Ist ein Denkmal auf seinem Sockel nicht zwangsläufig eine Ehrung?",
        "Eben deshalb soll die Figur vom Sockel herunter. Ich würde sie dem leeren Sockel gegenüberstellen, auf Augenhöhe mit den Passanten.",
        "Ein Kompromiss, der es beiden Seiten recht macht?",
        "Damit rechne ich kaum. Ein Kompromiss würde den Streit beilegen. Mein Vorschlag soll ihn im Stadtbild lesbar halten.",
      ],
      questions: [
        .choice(
          2, "Welche Unterscheidung ist für den Gast zentral?",
          "Die zwischen fortgesetzter Würdigung und Zeugnis einer früheren Würdigung.",
          "Die zwischen privatem und öffentlichem Eigentum.",
          "Die zwischen der Person und ihrer künstlerischen Begabung.", answer: 0),
        .choice(
          4, "Was sieht der Vorschlag konkret vor?",
          "Eine räumliche Trennung von Figur und Sockel am bisherigen Ort.",
          "Die Verlagerung der Figur in ein Museum.", "Die unveränderte Bewahrung des Ensembles.",
          answer: 0),
        .choice(
          6, "Welches Ziel verfolgt der Gast?", "Die ursprüngliche Ehrung wiederherzustellen.",
          "Die Auseinandersetzung sichtbar zu halten.", "Den Konflikt endgültig zu befrieden.",
          answer: 1),
      ]),
    .init(
      "Spontan vor der Kamera",
      turns: [
        "Ihre Dokumentation wirkt gerade dort besonders unmittelbar, wo die Beteiligten die Kamera zu vergessen scheinen. Haben Sie einfach lange genug gewartet?",
        "Ausgerechnet diese Szenen haben wir mehrfach gedreht. Beim ersten Mal waren alle so sehr damit beschäftigt, ungezwungen zu wirken, dass kaum ein Gespräch zustande kam.",
        "Und beim vierten Mal wussten alle schon, was sie zu sagen hatten?",
        "Nein, wiederholt wurde nur die Situation, etwa das gemeinsame Frühstück. Was zur Sprache kam, hat sich von Mal zu Mal verändert.",
        "Müsste man den Zuschauern das nicht mitteilen?",
        "Das tun wir gleich zu Beginn. Ich möchte ihnen die Entscheidung darüber, was sie für glaubwürdig halten, nicht durch Verschweigen abnehmen.",
      ],
      questions: [
        .choice(
          2, "Welches Paradox schildert der Gast?",
          "Die spontansten Szenen gelangen ausschließlich beim ersten Versuch.",
          "Das Bemühen um Natürlichkeit verhinderte zunächst ein natürliches Gespräch.",
          "Eine versteckte Kamera machte alle besonders befangen.", answer: 1),
        .choice(
          4, "Was blieb bei den Wiederholungen konstant?",
          "Die Reihenfolge der angesprochenen Themen.", "Der genaue Wortlaut des Gesprächs.",
          "Der äußere Rahmen der Begegnung.", answer: 2),
        .choice(
          6, "Wie begründet der Gast die Offenlegung?",
          "Sie beweist die Echtheit jeder einzelnen Äußerung.",
          "Sie erspart dem Publikum eine Bewertung.",
          "Sie ermöglicht ein eigenständiges Urteil über die Glaubwürdigkeit.", answer: 2),
      ]),
    .init(
      "Was der Irrtum wert ist",
      turns: [
        "Ihre Stiftung zeichnet erstmals ein gescheitertes Forschungsprojekt aus. Wird der Misserfolg jetzt zum Gütesiegel?",
        "Das wäre eine ebenso bequeme wie absurde Umkehrung der bisherigen Praxis. Ausgezeichnet wird die Sorgfalt, mit der das Team die eigene Vermutung widerlegt hat.",
        "Hätte man das Geld nicht besser in ein aussichtsreicheres Vorhaben gesteckt?",
        "Dass dieser Weg nicht weiterführt, wissen wir ja gerade deshalb, weil ihn jemand unter kontrollierten Bedingungen bis zum Ende gegangen ist.",
        "Werden Sie künftig riskantere Projekte bevorzugen?",
        "Ein hohes Risiko allein ist kein Verdienst. Entscheidend ist, ob sich auch dann etwas in Erfahrung bringen lässt, wenn die erhoffte Wirkung ausbleibt.",
      ],
      questions: [
        .choice(
          2, "Wofür erhält das Team die Auszeichnung?", "Für die bloße Tatsache eines Fehlschlags.",
          "Für die methodisch überzeugende Widerlegung der eigenen Annahme.",
          "Für den nachträglichen Nachweis der erhofften Wirkung.", answer: 1),
        .choice(
          4, "Wie begegnet der Gast dem Einwand der Geldverschwendung?",
          "Auch der begründete Ausschluss eines Weges schafft Wissen.",
          "Der Weg verspreche langfristig doch noch Erfolg.",
          "Die Versuche hätten ohnehin nichts gekostet.", answer: 0),
        .choice(
          6, "Welches Kriterium soll bei der Förderung zählen?",
          "Eine Garantie für den unmittelbaren praktischen Nutzen.",
          "Die größtmögliche Unsicherheit des Vorhabens.",
          "Der mögliche Erkenntnisgewinn unabhängig vom gewünschten Ergebnis.", answer: 2),
      ]),
  ]
}
