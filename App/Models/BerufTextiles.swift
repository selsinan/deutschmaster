import Foundation

extension BerufExam {
  static let textiles = BerufExam(id: "werkstatt-01", title: "01 · Textilservice Nord", sections: [
    [
      .match("Lesen 1", "Welche Artikel empfehlen Sie den fünf Personen? Ordnen Sie jeder Person eine andere Überschrift mit Kurztext zu. Drei Texte bleiben übrig.", [
        "Wenn die Rechnung offen bleibt · Eine Gründerin berichtet, wie sie trotz langer Zahlungsfristen ihre laufenden Ausgaben deckt und wann sich ein Bankkredit lohnt.",
        "Lernen nach Feierabend? · Betriebe zeigen, wie Teilzeitkräfte auch während ihrer regulären Schicht an betrieblichen Fortbildungen teilnehmen können.",
        "Zwei Chefs für eine Stelle · Wie ein Führungstandem Entscheidungen dokumentiert und die Verantwortung für ein ganzes Team auf zwei Personen verteilt.",
        "Schutz vor dem ersten Schnitt · Eine Fachkraft erklärt die jährliche Sicherheitsunterweisung an automatischen Schneidetischen.",
        "Ein Berufsabschluss auf Umwegen · Wer jahrelang ohne Ausbildung im Betrieb gearbeitet hat, kann unter bestimmten Voraussetzungen direkt zur Abschlussprüfung zugelassen werden.",
        "Der Preis der kurzen Wege · Eine Untersuchung vergleicht Fahrtkosten und Mieten in Gewerbegebieten am Stadtrand.",
        "Vom Reststoff zum Rucksack · Eine Initiative vermittelt ungenutzte Stoffbahnen an Werkstätten, die daraus neue Produkte entwickeln.",
        "Der erste Tag im neuen Land · Wie Betriebe zugewanderte Fachkräfte bei der Wohnungssuche unterstützen."
      ], 1, [
        "Elif näht seit acht Jahren beruflich und möchte ihre Kenntnisse offiziell nachweisen, ohne eine komplette Lehre zu machen.",
        "Bruno hat gerade eine Werkstatt eröffnet. Ein Großkunde zahlt erst in drei Monaten, die Miete ist aber jetzt fällig.",
        "Lea möchte die Abteilungsleitung übernehmen, kann jedoch nur an drei Tagen arbeiten. Ein Kollege wäre als Partner bereit.",
        "Murat sucht Abnehmer für brauchbare Zuschnittreste, die bisher entsorgt wurden.",
        "Ines arbeitet nur vormittags und konnte deshalb bisher keinen der internen Kurse besuchen."
      ], "eacgb"),
      BerufPart("Lesen 2", """
        Willkommen im Betrieb · Schichttausch

        Tauschwünsche tragen Sie spätestens 48 Stunden vor Schichtbeginn ins Portal ein. Auch wenn beide Seiten bereits zugestimmt haben, bleibt der ursprüngliche Plan gültig, bis die Schichtleitung die Änderung freigibt. Bei einem kurzfristigen Betreuungsproblem dürfen Sie den Wunsch ausnahmsweise telefonisch melden. Für die Freigabe gilt dasselbe Verfahren. Die Personalstelle erhält automatisch eine Kopie.

        Arbeitskleidung

        Neue Beschäftigte erhalten drei Garnituren gegen Unterschrift. Die Reinigung ist im Betrieb kostenlos. Geben Sie getragene Kleidung bis Dienstag um zehn Uhr ab, liegt sie am Donnerstag wieder im Fach. Spätere Abgaben werden erst in der Folgewoche berücksichtigt. Wer wegen eines Defekts sofort Ersatz braucht, meldet sich direkt bei der Ausgabe. Normale Abnutzung wird nicht berechnet.
        """, [
          .binary(6, "Die Zustimmung beider Beschäftigten reicht für einen Schichttausch aus.", false, "Die Schichtleitung muss den Tausch freigeben."),
          .init(7, "Was ist bei einem unerwarteten Betreuungsproblem möglich?", ["Eine Schicht ohne Rückmeldung auslassen", "Den Tausch telefonisch beantragen", "Die Freigabe selbst im Portal erteilen"], "b", "Nur die Form der Meldung ändert sich."),
          .binary(8, "Wer am Dienstag um elf Uhr Kleidung abgibt, bekommt sie regulär noch in derselben Woche zurück.", false, "Die Frist endet um zehn Uhr."),
          .init(9, "Ihre Jacke ist bei der Arbeit gerissen. Was tun Sie, wenn Sie gleich eine neue brauchen?", ["Zur Kleiderausgabe gehen", "Bis Donnerstag warten", "Die Personalstelle um Geld bitten"], "a", "Defekte Kleidung kann sofort ersetzt werden.")
        ]),
      .match("Lesen 3", "Im Berufsforum suchen vier Personen Rat. Welcher Beitrag passt jeweils? Für eine Person fehlt eine passende Antwort. Markieren Sie dort x.", [
        "Bei uns dürfen wir Resturlaub nur nach schriftlicher Vereinbarung ins nächste Jahr übertragen. Frag nach dem Formular für die Übertragung.",
        "Für jedes Werkzeug gibt es eine Inventarnummer. Damit lässt sich im Portal feststellen, in welcher Abteilung es zuletzt benutzt wurde.",
        "Ich habe mit der Ausbilderin eine feste Lernstunde vereinbart. In dieser Zeit übernimmt ein Kollege mein Telefon, sodass ich ungestört üben kann.",
        "Unser Betriebsarzt hat die Höhe des Tisches prüfen lassen. Seit der Anpassung kann ich im Wechsel stehend und sitzend arbeiten.",
        "Wir bekommen den Zuschuss auch für gebrauchte Fahrräder. Entscheidend ist, dass die Rechnung auf deinen Namen ausgestellt ist.",
        "Für Fahrten zwischen zwei Standorten kannst du beim Empfang eine Monatskarte ausleihen. Für den Weg von zu Hause gilt sie allerdings nicht."
      ], 10, [
        "Trotz guter Beleuchtung tut mir nach der Arbeit am zu niedrigen Packtisch der Rücken weh.",
        "Ich wechsle mittags oft zur Außenstelle. Wie komme ich ohne eigenes Auto und ohne zusätzliche Kosten dorthin?",
        "Ich habe meinen Spindschlüssel verloren. Wer darf mir einen Ersatzschlüssel ausstellen?",
        "Ich bereite mich im Betrieb auf die Prüfung vor, werde aber ständig durch Kundenanrufe unterbrochen."
      ], "dfxc"),
      BerufPart("Lesen 4", """
        Protokoll · Produktionsrunde am 7. März
        Anwesend: Einkauf, Versand, Qualitätssicherung, Betriebsrat. Leitung: Frau Stein. Protokoll: Herr Voß.

        TOP 1 · Rückblick. Die Fehlerquote beim Verpacken ist seit Januar gesunken. Bei den Rücksendungen ist allerdings noch keine Verbesserung erkennbar. Um die Ursache zu klären, wertet der Versand bis Monatsende die Rückmeldebögen aus. Die Qualitätssicherung stellt dafür eine Vorlage bereit.

        TOP 2 · Verpackung. Der Einkauf schlägt vor, vollständig auf Mehrwegkisten umzusteigen. Da zwei Großkunden noch keine Lagerfläche für leere Kisten haben, wird zunächst ausschließlich die Route West umgestellt. Die Entscheidung über die übrigen Routen fällt nach einem achtwöchigen Probelauf.

        TOP 3 · Schulung. Der ursprünglich für den 14. März vorgesehene Termin entfällt. Stattdessen bietet der Hersteller am 21. März zwei inhaltlich identische Einführungen an. Pro Schicht muss mindestens eine Person teilnehmen. Die Schichtleitungen melden die Namen bis zum 15. März.

        TOP 4 · Lärm. Der Betriebsrat beantragt eine weitere Messung, weil die bisherigen Werte bei stillstehender Presse ermittelt wurden. Die Geschäftsleitung stimmt zu. Die Messung erfolgt während des normalen Betriebs durch eine externe Fachkraft.

        TOP 5 · Verschiedenes. Die nächste Runde wird ausnahmsweise online abgehalten. Anträge müssen der Sitzungsleitung spätestens drei Werktage vorher vorliegen. Das Protokoll wird wie gewohnt anschließend im Intranet veröffentlicht.
        """, [
          .init(14, "Wer untersucht die Gründe für die Rücksendungen?", ["Der Einkauf", "Die Qualitätssicherung", "Der Versand"], "c", "TOP 1 · Die Qualitätssicherung liefert nur die Vorlage."),
          .init(15, "Warum beginnt der Versuch auf nur einer Route?", ["Kunden fehlt Platz.", "Die Kisten sind zu teuer.", "Die Testphase wurde verkürzt."], "a", "TOP 2 · Zwei Kunden können leere Kisten noch nicht lagern."),
          .init(16, "Am 21. März", ["endet die Anmeldefrist.", "wird derselbe Kurs zweimal angeboten.", "müssen alle Beschäftigten erscheinen."], "b", "TOP 3 · Zwei identische Einführungen."),
          .init(17, "Was soll bei der neuen Messung anders sein?", ["Der Betriebsrat führt sie durch.", "Die Presse läuft.", "Sie findet außerhalb der Arbeitszeit statt."], "b", "TOP 4 · Die erste Messung war bei Stillstand."),
          .init(18, "Was ändert sich bei der nächsten Runde?", ["Die Form der Sitzung", "Der Ort der Veröffentlichung", "Die Leitung"], "a", "TOP 5 · Die Runde findet ausnahmsweise online statt.")
        ])
    ],
    [
      BerufPart("Lesen und Schreiben", """
        Von: Jule Ott, Kundenservice
        Betreff: WG · Pflegezentrum Birkenhof

        Bitte übernehmen Sie die Antwort an Frau Urban. Die Etiketten für zwei Häuser wurden bei uns vertauscht. Ein Kurier kann morgen um 7.30 Uhr alle fehlenden Jacken bringen und die falschen mitnehmen. Wir tragen die Fahrtkosten. Einen Preisnachlass darf ich nicht genehmigen. Bitte klären Sie noch, welcher Eingang so früh geöffnet ist. Ab sofort vergleicht eine zweite Person die Etiketten mit dem Lieferschein.

        Weitergeleitete Nachricht
        Guten Tag,
        statt der bestellten 24 blauen Pflegejacken sind gestern 24 grüne Küchenjacken angekommen. Die Anzahl stimmt also, die Ware können wir jedoch nicht einsetzen. Ab morgen um neun Uhr beginnt unser Einführungskurs. Bis dahin benötigen wir den Ersatz. Ist eine Abholung der falschen Ware beim Austausch möglich? Angesichts des Aufwands halten wir fünf Prozent Rabatt für angemessen.
        Mit freundlichen Grüßen
        Nadja Urban
        """, [
          .init(19, "Was beanstandet die Kundin?", ["Die Lieferung kam zu spät.", "Die Stückzahl ist zu gering.", "Sie erhielt Kleidung für einen anderen Zweck."], "c", "Die Küchenjacken sind für die Pflege ungeeignet."),
          .init(20, "Was dürfen Sie zusichern?", ["Kostenlosen Austausch per Kurier", "Eine Gutschrift von fünf Prozent", "Eine Lieferung noch heute Abend"], "a", "Der Betrieb übernimmt die Fahrtkosten, keinen Rabatt."),
          .open(21, "Antworten Sie Frau Urban höflich per E-Mail. Berücksichtigen Sie ihre Anliegen und alle Hinweise der Teamleitung.", "Sehr geehrte Frau Urban, bitte entschuldigen Sie die Verwechslung der Versandetiketten. Morgen um 7.30 Uhr bringt unser Kurier die 24 blauen Pflegejacken und nimmt die Küchenjacken kostenfrei mit. Welchen Eingang kann er nutzen? Einen Rabatt können wir leider nicht gewähren. Damit sich der Fehler nicht wiederholt, prüft künftig eine zweite Person die Etiketten anhand des Lieferscheins. Mit freundlichen Grüßen, Kundenservice")
        ])
    ],
    [
      BerufPart("Hören 1", "Hören Sie drei Gespräche jeweils einmal. Bearbeiten Sie pro Gespräch zwei Aufgaben.", audio: [
        ["Ist die neue Stickmaschine schon einsatzbereit? Die Technikerin war doch gestern da.",
         "Sie hat die Maschine angeschlossen. Beim Probelauf ist aber der Faden gerissen. Sie vermutet, dass die Spannung falsch eingestellt ist.",
         "Dann verschiebe ich den Auftrag für die Hotelwäsche lieber auf morgen.",
         "Das ist nicht nötig. Nimm die alte Maschine im Nebenraum. Ich kümmere mich um den zweiten Probelauf."],
        ["Mein Urlaub beginnt am Montag. Haben wir eigentlich schon geklärt, wer die Lieferungen annimmt?",
         "Ja, Frau Kern übernimmt das. Sie hat allerdings keinen Zugang zum Lager.",
         "Ich könnte ihr meinen Schlüssel überlassen.",
         "Bitte nicht. Lass ihr lieber heute noch beim Empfang eine eigene Karte ausstellen."],
        ["Unser Lieferant bietet uns auf die nächste Stoffbestellung zehn Prozent Nachlass an.",
         "Das klingt gut. Gilt das auch für unsere übliche Menge?",
         "Leider erst ab fünfhundert Metern. Normalerweise brauchen wir dreihundert. Die Filiale in Kiel würde aber zweihundert übernehmen.",
         "Dann bestellen wir gemeinsam. Klär vorher bitte noch, ob die Ware getrennt verschickt werden kann."]
      ], [
        .binary(22, "Die neue Maschine hat den Test problemlos bestanden.", false, "Der Faden ist gerissen."),
        .init(23, "Was geschieht mit dem Hotelauftrag?", ["Er wird abgesagt.", "Er wird an einer anderen Maschine ausgeführt.", "Er wird um einen Tag verschoben."], "b", "Die alte Maschine steht zur Verfügung."),
        .binary(24, "Die Vertretung für die Warenannahme steht fest.", true, "Frau Kern übernimmt."),
        .init(25, "Was soll der Mitarbeiter veranlassen?", ["Einen Schlüssel kopieren lassen", "Urlaub verschieben", "Eine Zugangskarte beantragen"], "c", "Der Empfang stellt eine eigene Karte aus."),
        .binary(26, "Die bisherige Bestellmenge genügt für den Rabatt.", false, "300 Meter liegen unter der Mindestmenge."),
        .init(27, "Welche Frage ist noch offen?", ["Sind zwei Lieferadressen möglich?", "Wie hoch ist der Rabatt?", "Wie viel Stoff braucht Kiel?"], "a", "Der getrennte Versand ist noch zu klären.")
      ]),
      .match("Hören 2", "Ordnen Sie den vier Gesprächen je eine Aussage zu. Zwei Aussagen bleiben übrig.", [
        "Ein früherer Arbeitsbeginn erleichtert die Anfahrt.", "Ein Kollege hilft bei der Einarbeitung.",
        "Eine digitale Lösung spart Papier.", "Eine gemeinsame Pause fördert den Austausch.",
        "Eine Besprechung dauert länger als geplant.", "Eine Aufgabe wird außer Haus erledigt."
      ], 28, ["Gespräch 1", "Gespräch 2", "Gespräch 3", "Gespräch 4"], "dbfc", audio: [
        ["Seit beide Schichten mittags zusammen in der Kantine sitzen, erfahre ich viel früher, wo es Schwierigkeiten gibt.", "Stimmt. Früher haben wir uns höchstens auf dem Parkplatz gesehen."],
        ["Die vielen Artikelnummern werde ich mir nie merken.", "Keine Sorge. Diese Woche gehe ich jeden Auftrag mit dir durch. Danach findest du dich im System bestimmt allein zurecht."],
        ["Reinigen wir die Vorhänge diesmal selbst?", "Nein, für die besondere Beschichtung fehlt uns das passende Gerät. Eine Spezialfirma holt sie morgen ab."],
        ["Soll ich die Laufzettel wieder ausdrucken?", "Seit wir an jedem Tisch ein Tablet haben, tragen wir die Mengen direkt dort ein. Den ganzen Stapel kannst du dir sparen."]
      ]),
      BerufPart("Hören 3", "Lesen Sie zuerst die Aufgaben. Sie hören einen Vortrag einmal.", audio: [[
        "Guten Morgen, ich stelle Ihnen unser neues Rücknahmesystem vor. Wir haben es zunächst für die Berufskleidung unserer eigenen Beschäftigten entwickelt. Inzwischen möchten auch mehrere Kunden daran teilnehmen. Im ersten Halbjahr bleibt das Angebot aber auf unsere Belegschaft beschränkt. Wir wollen vor allem brauchbare Kleidung länger im Einsatz halten. Bisher sind sogar Jacken mit einem einzigen fehlenden Knopf aussortiert worden. Stellen Sie bitte keine Säcke mehr vor die Wäscherei. In jeder Umkleide steht ab Montag eine verschließbare Box. Vor dem Einwurf entfernen Sie persönliche Gegenstände und befestigen einen gelben Zettel mit der Personalnummer am Kleidungsstück. Eine Fehlerbeschreibung ist hilfreich, aber freiwillig. Jeden Mittwoch prüfen zwei Schneiderinnen den Inhalt. Kleinere Schäden beheben sie sofort. Alles, was mehr als eine halbe Stunde Arbeit erfordert, wird zunächst fotografiert. Anhand der Bilder entscheidet die Werkstattleitung, ob sich eine Reparatur lohnt. Über das Ergebnis erhalten Sie eine Nachricht im Mitarbeiterportal. Wer dort keinen Zugang hat, bekommt die Information mit der nächsten Lohnabrechnung. Im Juni vergleichen wir die Zahl der Neuanschaffungen mit dem Vorjahr und entscheiden über die Öffnung für Kunden."
      ]], [
        .init(32, "Wer darf das System zunächst nutzen?", ["Alle Kunden", "Nur die Belegschaft", "Nur die Schneiderei"], "b", "Die Öffnung für Kunden wird später geprüft."),
        .init(33, "Was muss auf dem Zettel stehen?", ["Die Personalnummer", "Eine Schadensbeschreibung", "Der Kaufpreis"], "a", "Die Beschreibung ist freiwillig."),
        .init(34, "Bei aufwendigen Reparaturen", ["entscheiden die Kunden.", "wird sofort Ersatz bestellt.", "prüft die Leitung Fotos."], "c", "Die Leitung beurteilt den Aufwand anhand der Bilder."),
        .init(35, "Wie werden Personen ohne Portalzugang informiert?", ["Per Telefon", "Mit der Lohnabrechnung", "Durch einen Aushang"], "b", "Die Information wird der Abrechnung beigelegt.")
      ]),
      BerufPart("Hören 4", "Sie hören fünf telefonische Mitteilungen jeweils einmal.", audio: [
        ["Hier ist der Empfang. Der Bewerber für die Stelle im Versand wartet schon unten. Der Besprechungsraum ist noch belegt. Holen Sie ihn bitte ab und gehen Sie mit ihm direkt in die Ausstellung."],
        ["Guten Tag, hier ist die Druckerei. Die Farbe der neuen Etiketten haben Sie bereits freigegeben. Uns fehlt nur noch das Logo in höherer Auflösung. Schicken Sie uns die Datei bitte bis mittags."],
        ["Hallo, Sven hier. Wegen der Straßensperrung kommt der Lastwagen erst gegen zwölf. Das Lager weiß Bescheid. Bitte informieren Sie noch die beiden Aushilfen, damit sie nicht zu früh anfangen."],
        ["Hier ist das Schulungszentrum. Für den Montagskurs ist doch noch ein Platz frei geworden. Wir halten ihn bis morgen um zehn Uhr für Sie frei. Danach rückt die nächste Person auf der Warteliste nach."],
        ["Frau Meier von der Buchhaltung. Die Rechnung ist inzwischen bezahlt. Bitte schicken Sie keine weitere Mahnung. Ich brauche aber für die Ablage noch eine Kopie des unterschriebenen Lieferscheins."]
      ], [
        .init(36, "Wohin soll der Bewerber gebracht werden?", ["Zur Ausstellung", "In den Versand", "In den Besprechungsraum"], "a", "Der Besprechungsraum ist belegt."),
        .init(37, "Die Druckerei benötigt", ["die Farbauswahl.", "eine bessere Grafikdatei.", "die Stückzahl."], "b", "Die Auflösung des Logos reicht nicht aus."),
        .init(38, "Wer muss noch benachrichtigt werden?", ["Der Fahrer", "Das Lager", "Die Aushilfen"], "c", "Das Lager ist schon informiert."),
        .init(39, "Was endet morgen um zehn Uhr?", ["Die Reservierung", "Die Schulung", "Die Warteliste"], "a", "Danach erhält jemand anderes den Platz."),
        .init(40, "Was fehlt der Buchhaltung?", ["Der Zahlungsbeleg", "Eine Mahnung", "Der bestätigte Lieferschein"], "c", "Sie benötigt eine Kopie für die Ablage.")
      ])
    ],
    [.call("Guten Tag, hier ist Silke Dorn, D wie Dora, O, R, N, von der Pension Seeblick. Ich möchte für den zwölften Mai vierzig weiße Tischdecken bestellen, jeweils zwei Meter lang und einen Meter breit. Bitte liefern Sie vor elf Uhr an den Seiteneingang. Bestätigen Sie mir heute noch telefonisch, ob der Termin klappt. Meine Nummer lautet null drei null, fünf sechs, eins zwei, acht vier. Noch einmal, null drei null, fünf sechs, eins zwei, acht vier. Danke.", "b", ["Silke Dorn · Pension Seeblick", "030 561284", "40 weiße Tischdecken, 2 × 1 m, 12. Mai vor 11 Uhr, Seiteneingang", "Heute telefonisch den Liefertermin bestätigen."])],
    [
      .match("Sprachbausteine 1", """
        Ergänzen Sie die E-Mail. Verwenden Sie jedes Wort höchstens einmal.

        Sehr geehrte Frau Schulze,
        vielen Dank für die Einladung zum Gespräch, über [46] ich mich sehr gefreut habe. Leider muss ich an diesem Tag eine Kollegin vertreten, [47] sie kurzfristig erkrankt ist. Wäre es möglich, den Termin [48] eine Woche zu verschieben? Am Dienstag könnte ich sowohl vormittags [49] auch nachmittags kommen. Bitte teilen Sie mir mit, [50] einer dieser Zeiträume für Sie infrage kommt. Für Ihr Verständnis bedanke ich mich schon [51].
        Mit freundlichen Grüßen
        Mara Wegner
        """, ["als", "ob", "die", "vorab", "deren", "um", "weil", "bis", "denn", "damit"], 46,
        ["46", "47", "48", "49", "50", "51"], "cgfabd"),
      BerufPart("Sprachbausteine 2", """
        Wählen Sie für jede Lücke die passende Formulierung.

        Sehr geehrter Herr Wolf,
        wie telefonisch [52], erhalten Sie unser Angebot für die Ausstattung Ihrer Praxis. Die angegebenen Preise [53] bereits die Kosten für das Aufnähen der Namensschilder. Für die Auswahl der Größen stellen wir Ihnen ein Musterset [54]. Bitte senden Sie es innerhalb von zehn Tagen [55]. Bei einer Bestellung ab fünfzig Stück [56] wir Ihnen einen Mengenrabatt von acht Prozent. An dieses Angebot halten wir uns bis Ende Juni [57].
        Mit freundlichen Grüßen
        Vertrieb Nord
        """, [
          .init(52, "52", ["besprochen", "gesprochen", "versprochenen"], "a", "wie telefonisch besprochen"),
          .init(53, "53", ["bestehen", "enthalten", "betragen sich"], "b", "Der Preis enthält die Kosten."),
          .init(54, "54", ["in Betrieb", "zur Sprache", "zur Verfügung"], "c", "etwas zur Verfügung stellen"),
          .init(55, "55", ["zurück", "dagegen", "vorherig"], "a", "das Musterset zurücksenden"),
          .init(56, "56", ["erheben", "gewähren", "verfügen"], "b", "jemandem einen Rabatt gewähren"),
          .init(57, "57", ["verbunden", "belegt", "gebunden"], "c", "sich an ein Angebot gebunden halten")
        ]),
      .forum("Die Geschäftsleitung möchte Reststoffe kostenlos an Beschäftigte abgeben. Die Verteilung soll ausschließlich freitags um 15 Uhr stattfinden.",
             "Alle Abteilungen sollen einmal im Monat für einen Vormittag die Arbeitsplätze tauschen. An diesem Tag entfallen die regulären Teambesprechungen.",
             "A · Zugang für alle Schichten, Verteilung und Wiederverwendung abwägen. B · Lernerfolg, Sicherheit und Ersatz für die Besprechung berücksichtigen.")
    ],
    oral(["Beschreiben Sie einen Arbeitgeber, bei dem Sie sich gut entwickeln konnten. Gehen Sie auf Aufgaben und Unterstützung ein.",
          "Beschreiben Sie, was ein gutes Arbeitsumfeld ausmacht. Wie lassen sich Sicherheit und Eigenverantwortung verbinden?",
          "Schildern Sie ein Ereignis, das Ihre Berufswahl beeinflusst hat. Welche Alternativen gab es?",
          "Stellen Sie eine Person vor, die Ihr berufliches Handeln geprägt hat. Beschreiben Sie eine konkrete Situation."],
         ["Ich überlege, meinen Urlaub aufzuteilen. Wie erholst du dich am besten?", "Bei uns soll es ein Frühstück für alle Schichten geben. Was würdest du mitbringen?"],
         "Bei der Ausgabe der Arbeitskleidung fehlen kurz vor Schichtbeginn zwölf Schutzjacken. Ohne Jacke darf niemand an die Maschinen. Ein anderer Standort hat Ersatz, aber der Fahrer ist unterwegs. Klären Sie Arbeitsverteilung, Transport und Information der Schichtleitung.")
  ])
}
