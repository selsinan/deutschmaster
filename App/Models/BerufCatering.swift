import Foundation

extension BerufExam {
  static let catering = BerufExam(id: "catering-02", title: "02 · Stadtgarten Catering", sections: [
    [
      .match("Lesen 1", "Wählen Sie für jede Person den passenden Artikel aus dem Wirtschaftsmagazin. Jeder Artikel passt höchstens einmal.", [
        "Wenn Gäste absagen · Wie Veranstalter ihre Verträge gestalten, um auch bei kurzfristigen Stornierungen einen Teil der Einkaufskosten erstattet zu bekommen.",
        "Mit Erfahrung ins Ausland · Drei Küchenchefs erzählen, welche Papiere sie vor ihrer ersten Stelle außerhalb Europas beantragen mussten.",
        "Schreiben statt anrufen · Eine Personalberaterin vergleicht digitale Bewerbungsmappen und erklärt, wie Arbeitsproben auch ohne große Anhänge überzeugen.",
        "Sparen mit System · Eine Großküche erfasst übrig gebliebene Speisen nach Wochentagen und plant anhand der Daten ihre Einkaufsmengen neu.",
        "Mehr Platz für Ideen · Wie eine ehemalige Kantine in moderne Büroräume mit kleinen Besprechungsinseln umgebaut wurde.",
        "Liefern auf zwei Rädern · Ein Praxistest zeigt, mit welchen elektrisch unterstützten Lastenrädern sich warme Mahlzeiten in engen Altstadtgassen transportieren lassen.",
        "Von der Küche ins Büro · Eine verletzte Köchin beschreibt den Weg zur geförderten Umschulung und den Einstieg in die Lohnbuchhaltung.",
        "Pausen ohne Bildschirm · Warum schon kurze Spaziergänge in der Mittagspause die Konzentration im Büro verbessern können."
      ], 1, [
        "Niko sucht eine Alternative zum Lieferwagen für die Fußgängerzone.",
        "Frau Haase kann nicht mehr lange stehen. Sie möchte erfahren, wer einen Berufswechsel finanziert.",
        "Jeden Freitag bleibt in Tims Mensa viel Essen übrig. Er möchte schon bei der Bestellung gegensteuern.",
        "Sina möchte einem möglichen Arbeitgeber online Fotos ihrer Arbeiten zeigen, ohne die Größenbegrenzung für E-Mails zu überschreiten.",
        "Omar musste für mehrere abgesagte Feiern die Zutaten selbst bezahlen. Er will sich künftig rechtlich besser absichern."
      ], "fgdca"),
      BerufPart("Lesen 2", """
        Informationen für neue Teammitglieder · Materialausgabe

        Wer einen Lieferwagen übernimmt, kontrolliert vor Fahrtantritt den Bestand an Transportbehältern. Fehlende Behälter melden Sie bitte noch auf dem Betriebsgelände über das Diensthandy. Eine spätere Meldung ist nur zulässig, wenn das Netz nachweislich ausgefallen ist. In diesem Fall ist die Anzahl auf dem Übergabebogen einzutragen und von einer zweiten Person zu bestätigen.

        Weiterbildungsbudget

        Nach Ablauf der Probezeit stehen jeder beschäftigten Person jährlich 350 Euro für fachbezogene Kurse zur Verfügung, unabhängig von der vereinbarten Stundenzahl. Die Kursgebühr wird gegen Vorlage der Teilnahmebescheinigung erstattet, sofern der Antrag vor der Buchung bewilligt wurde. Für die Anreise gibt es keinen Zuschuss. Nicht verbrauchte Beträge verfallen Ende Dezember, selbst wenn ein geplanter Kurs vom Veranstalter verschoben wurde.
        """, [
          .binary(6, "Normalerweise muss ein Fehlbestand vor Verlassen des Betriebsgeländes gemeldet werden.", true, "Die Meldung erfolgt noch auf dem Gelände."),
          .init(7, "Was ist bei einem Netzausfall erforderlich?", ["Die Fahrt fällt grundsätzlich aus.", "Eine mündliche Mitteilung am Abend genügt.", "Jemand muss die schriftliche Angabe bestätigen."], "c", "Eine zweite Person bestätigt den Eintrag."),
          .binary(8, "Auch Teilzeitkräfte erhalten nach der Probezeit das volle Kursbudget.", true, "Die Stundenzahl spielt keine Rolle."),
          .init(9, "Was muss bereits vor der Buchung vorliegen?", ["Der Fahrschein", "Die Genehmigung", "Der Teilnahmenachweis"], "b", "Der Antrag muss zuvor bewilligt sein.")
        ]),
      .match("Lesen 3", "Welche Antwort im Forum hilft bei welchem Anliegen? Für ein Anliegen gibt es keine passende Antwort. Wählen Sie dann x.", [
        "Für die Nutzung des eigenen Wagens bei Dienstfahrten musste ich vorher eine Genehmigung einholen. Danach konnte ich die Kilometer abrechnen.",
        "Unsere Verwaltung verschickt die Abrechnungen verschlüsselt. Das Kennwort bekommt man persönlich im Personalbüro, nicht per E-Mail.",
        "Ich habe mit meiner Chefin einen späteren Schichtbeginn vereinbart. Die fehlende Stunde hole ich immer am selben Abend nach.",
        "Frag die Hausverwaltung nach dem Chip für den Fahrradraum. Hinter der Rampe gibt es einen überdachten und abschließbaren Bereich.",
        "Ich habe die Bestellung über die Funktion „Verlauf“ wiedergefunden. Dort kann man die Mengen bis zur Bestätigung durch den Lieferanten noch korrigieren.",
        "Wir haben für jede Veranstaltung eine gemeinsame Liste angelegt. Sobald jemand etwas erledigt hat, setzt er einen Haken. So vermeiden wir doppelte Arbeit."
      ], 10, [
        "Die Lohnabrechnung ist da, aber die Datei lässt sich ohne Passwort nicht öffnen.",
        "Ich möchte im nächsten Jahr länger unbezahlt freinehmen. An wen muss ich den Antrag richten?",
        "Ich habe versehentlich zehn statt zwei Kisten bestellt. Die Bestätigung steht noch aus.",
        "Wir organisieren das Sommerfest. Letztes Mal haben zwei Kolleginnen unabhängig voneinander dieselbe Dekoration besorgt."
      ], "bxef"),
      BerufPart("Lesen 4", """
        Ergebnisprotokoll · Besprechung Veranstaltungsservice, 3. September
        Sitzungsleitung: Ilka Haas. Protokoll: Yasin Kurt. Vertreten sind Küche, Einkauf, Disposition und Verkauf.

        TOP 1 · Stadtlauf. Von den ursprünglich erwarteten 900 Gästen haben sich bisher 680 angemeldet. Da die Anmeldefrist noch eine Woche läuft, will die Küche vorerst mit 750 Portionen kalkulieren. Der Einkauf bestellt haltbare Getränke dagegen bereits für die ursprünglich genannte Personenzahl. Ungeöffnete Getränkekisten nimmt der Händler zurück.

        TOP 2 · Abholung. Die Stadt erlaubt das Befahren des Marktplatzes nur bis acht Uhr. Dem Vorschlag, das Material am Vorabend anzuliefern, widerspricht die Disposition wegen fehlender Bewachung. Man einigt sich darauf, den ersten Wagen um sechs Uhr zu beladen. Die Fahrer erhalten eine Skizze der Ausweichroute.

        TOP 3 · Personal. Für die Ausgabe werden noch drei Aushilfen benötigt. Bevor der Verkauf eine Anzeige veröffentlicht, fragt die Küchenleitung bei den Auszubildenden nach. Falls bis Freitag nicht alle Plätze besetzt sind, geht die Anzeige am Montag online.

        TOP 4 · Mehrwegbecher. Beim letzten Fest waren knapp hundert Becher verschwunden. Das Pfand bleibt trotzdem unverändert. Statt einer zentralen Rückgabe wird es an beiden Ausgängen Sammelstellen geben. Den Aufbau übernimmt der Veranstalter, das Personal stellt unser Betrieb.

        TOP 5 · Auswertung. Rückmeldungen der Gäste werden erstmals über einen QR-Code erfasst. Der Verkauf fasst die Kommentare zusammen. Zahlen zu den Restmengen liefert die Küche spätestens zwei Werktage nach dem Lauf. Erst wenn beide Berichte vorliegen, legt die Leitung einen Termin für die Auswertung fest.
        """, [
          .init(14, "Für wie viele Personen werden Getränke bestellt?", ["680", "900", "750"], "b", "TOP 1 · Für Getränke gilt die ursprüngliche Zahl."),
          .init(15, "Warum scheidet die Anlieferung am Vorabend aus?", ["Niemand bewacht das Material.", "Die Stadt verbietet jede Anfahrt.", "Die Wagen sind nicht verfügbar."], "a", "TOP 2 · Es fehlt eine Bewachung."),
          .init(16, "Eine Stellenanzeige erscheint", ["noch am Freitag.", "unabhängig von internen Zusagen.", "nur bei weiterem Personalbedarf."], "c", "TOP 3 · Zuerst werden die Auszubildenden gefragt."),
          .init(17, "Was wird bei der Becherrückgabe geändert?", ["Die Höhe des Pfands", "Die Anzahl der Rückgabestellen", "Die Art der Becher"], "b", "TOP 4 · Es gibt zwei Stellen statt einer."),
          .init(18, "Wann wird der nächste Termin vereinbart?", ["Unmittelbar nach dem Lauf", "Sobald die Kommentare vorliegen, auch ohne Zahlen", "Nach Eingang beider Berichte"], "c", "TOP 5 · Kommentare und Restmengen sind erforderlich.")
        ])
    ],
    [
      BerufPart("Lesen und Schreiben", """
        Interne Nachricht · Von: David Reim, Verkauf
        Bitte antworten Sie der Kundin noch heute. Bei der Übertragung des Angebots in die Rechnung hat unser System die Rückholung der Behälter doppelt berechnet. Die Servicepauschale für den Aufbau ist dagegen korrekt, siehe Punkt 4 des Angebots. Die Kundin soll mit der Zahlung warten. Morgen schicken wir ihr eine um 65 Euro reduzierte Rechnung mit einer neuen Zahlungsfrist von 14 Tagen. Künftig prüfen wir jede Position vor dem Versand manuell.

        Von: Hannah Lenz, Praxisgemeinschaft Süd
        Betreff: Rechnung zum Praxistag

        Guten Tag,
        vielen Dank für das gelungene Buffet. Beim Prüfen Ihrer Rechnung sind uns zwei Positionen aufgefallen. Obwohl Ihr Mitarbeiter alle Behälter auf einmal abgeholt hat, taucht die Rückfahrt zweimal auf. Außerdem können wir die Pauschale für den Aufbau nicht zuordnen. Bitte erklären Sie beide Posten. Die ursprüngliche Zahlungsfrist endet heute. Sollen wir den unstrittigen Betrag schon überweisen?
        Freundliche Grüße
        Hannah Lenz
        """, [
          .init(19, "Worüber möchte die Kundin Auskunft?", ["Über zwei Rechnungsposten", "Über die Auswahl der Speisen", "Über die Rückgabe fehlender Behälter"], "a", "Sie fragt nach Rückfahrt und Aufbau."),
          .init(20, "Was soll die Kundin tun?", ["Heute einen Teil überweisen", "Die neue Rechnung abwarten", "Den Aufbau aus der Rechnung streichen"], "b", "Die Zahlung soll erst nach der Korrektur erfolgen."),
          .open(21, "Schreiben Sie Frau Lenz eine angemessene Antwort. Erklären Sie die beiden Posten und das weitere Verfahren anhand der internen Nachricht.", "Sehr geehrte Frau Lenz, vielen Dank für Ihren Hinweis. Bitte entschuldigen Sie, dass wir die Rückfahrt bei der Datenübertragung doppelt berechnet haben. Die Aufbaupauschale entspricht Punkt 4 unseres Angebots. Bitte überweisen Sie heute noch nichts. Morgen erhalten Sie eine um 65 Euro reduzierte Rechnung mit einer neuen Zahlungsfrist von 14 Tagen. Wir werden künftig alle Positionen vor dem Versand einzeln prüfen. Mit freundlichen Grüßen, Ihr Veranstaltungsteam")
        ])
    ],
    [
      BerufPart("Hören 1", "Hören Sie jedes Gespräch einmal und lösen Sie die beiden zugehörigen Aufgaben.", audio: [
        ["Ich habe eben mit der Schule gesprochen. Die Abschlussfeier kann doch im Garten stattfinden.",
         "Dann können wir die Reservierung für den Saal ja stornieren.",
         "Lieber nicht. Bei starkem Wind können wir draußen keine Schirme aufstellen. Die Schulleitung hält uns den Saal ohne Aufpreis frei.",
         "Gut, dann plane ich beide Möglichkeiten ein und frage nach den Maßen der Türen."],
        ["Du wolltest doch im Oktober den Kurs für Veranstaltungsplanung besuchen. Hast du schon eine Zusage?",
         "Der Termin war ausgebucht. Im November gibt es aber einen Zusatzkurs, und für den habe ich gestern die Bestätigung bekommen.",
         "Übernimmt der Betrieb wieder die Fahrtkosten?",
         "Diesmal findet alles online statt. Ich brauche nur einen ruhigen Raum. Kannst du mir das kleine Büro reservieren?"],
        ["Die neuen Kühlboxen sind heute angekommen. Beim Auspacken ist mir aufgefallen, dass zwei Deckel nicht richtig schließen.",
         "Hast du schon beim Lieferanten angerufen?",
         "Ja, er schickt uns morgen Ersatzdeckel. Die Boxen selbst sollen wir behalten.",
         "Prima. Kennzeichne die beiden Boxen bitte deutlich, damit niemand sie vorher auf eine Tour mitnimmt."]
      ], [
        .binary(22, "Der Saal steht als Ausweichmöglichkeit zur Verfügung.", true, "Die Schule hält ihn frei."),
        .init(23, "Was möchte die zweite Person noch wissen?", ["Wie viel der Saal kostet", "Wie viele Schirme fehlen", "Wie groß die Türen sind"], "c", "Sie fragt nach den Türmaßen."),
        .binary(24, "Der Mitarbeiter kann am ursprünglich geplanten Termin teilnehmen.", false, "Die Zusage gilt für November."),
        .init(25, "Worum bittet der Mitarbeiter?", ["Um eine Raumbuchung", "Um einen Fahrtkostenzuschuss", "Um die Kursanmeldung"], "a", "Er braucht das kleine Büro."),
        .binary(26, "Der Lieferant verlangt die Rücksendung der beiden Boxen.", false, "Nur die Deckel werden ersetzt."),
        .init(27, "Wie soll eine versehentliche Nutzung verhindert werden?", ["Durch Rücktransport", "Durch eine Markierung", "Durch eine Änderung des Tourenplans"], "b", "Die Boxen sollen gekennzeichnet werden.")
      ]),
      .match("Hören 2", "Lesen Sie die Aussagen. Ordnen Sie jedem der vier Gespräche eine passende Aussage zu.", [
        "Eine Tätigkeit wird auf mehrere Personen verteilt.", "Ein Angebot wird wegen zu hoher Kosten abgelehnt.",
        "Eine Rückmeldung führt zu einer Änderung.", "Ein Arbeitsweg wird durch einen Umzug kürzer.",
        "Eine private Verpflichtung macht einen Tausch nötig.", "Eine technische Störung wird vorübergehend überbrückt."
      ], 28, ["Gespräch 1", "Gespräch 2", "Gespräch 3", "Gespräch 4"], "feac", audio: [
        ["Der Kartenleser fällt schon wieder aus. Sollen wir den Verkauf unterbrechen?", "Bis der Techniker da ist, nehmen wir Bargeld und schreiben die Beträge auf den Block."],
        ["Meine Tochter hat am Donnerstag ihren ersten Auftritt. Würdest du meinen Spätdienst übernehmen?", "Gern, wenn du dafür am Freitagabend einspringst."],
        ["Ich dachte, ich müsste die ganze Inventur allein machen.", "Auf keinen Fall. Jede Schicht zählt einen eigenen Bereich, und am Ende tragen wir alles zusammen."],
        ["Warum steht der Nachtisch plötzlich am Anfang der Ausgabe?", "Mehrere Gäste haben uns geschrieben, dass sie ihn am alten Platz übersehen haben. Jetzt probieren wir es so."]
      ]),
      BerufPart("Hören 3", "Lesen Sie die vier Fragen und hören Sie anschließend die Präsentation einmal.", audio: [[
        "Guten Tag zusammen. Heute geht es um die neue Planung unserer Liefertouren. Viele von Ihnen haben vermutet, dass wir mit dem Programm vor allem Kilometer sparen wollen. Das ist ein willkommener Nebeneffekt. Entscheidend ist aber, dass die Mahlzeiten zur vereinbarten Zeit bei den Gästen ankommen. In den letzten Wochen haben uns mehrere Schulen gemeldet, dass die Kinder einen Teil ihrer Pause mit Warten verbracht haben. Deshalb testen wir das Programm im April zunächst auf den drei Schultouren. Die Lieferungen an Firmen bleiben vorerst unverändert. Sie bekommen morgens einen Vorschlag auf Ihr Diensthandy. Wenn Sie wegen einer Baustelle davon abweichen müssen, entscheiden Sie selbst. Geben Sie den Grund bitte erst nach der Rückkehr im Büro ein. Eine telefonische Meldung während der Fahrt ist ausdrücklich nicht nötig. Für die Auswertung speichern wir nur die Ankunftszeit am Ziel und die Nummer der Tour. Wer gefahren ist, wird im Bericht nicht angezeigt. Nach vier Wochen ziehen wir gemeinsam mit den Schulen Bilanz. Falls sich die Wartezeiten deutlich verkürzt haben, nehmen wir im Sommer die Firmenkunden dazu. Fragen zum Programm beantwortet Ihnen die Disposition jeden Dienstag in einer offenen Sprechstunde."
      ]], [
        .init(32, "Was ist das wichtigste Ziel?", ["Weniger Fahrzeuge einsetzen", "Personalkosten senken", "Pünktlicher liefern"], "c", "Die Ankunft zur vereinbarten Zeit ist entscheidend."),
        .init(33, "Die Testphase betrifft", ["nur Schultouren.", "alle Lieferungen.", "nur Firmenkunden."], "a", "Drei Schultouren nehmen teil."),
        .init(34, "Wann wird eine Abweichung begründet?", ["Vor der Abfahrt", "Nach der Rückkehr", "Sofort per Telefon"], "b", "Der Grund wird später im Büro eingetragen."),
        .init(35, "Wovon hängt die Erweiterung im Sommer ab?", ["Von kürzeren Wartezeiten", "Von der Zahl der Diensthandys", "Von einer neuen Baustelle"], "a", "Die Auswertung mit den Schulen entscheidet.")
      ]),
      BerufPart("Hören 4", "Sie hören fünf Anrufe jeweils einmal. Wählen Sie die passende Antwort.", audio: [
        ["Hallo, hier ist Vera aus der Küche. Der Marktstand hat keine frischen Birnen mehr. Äpfel hätten wir genug im Lager. Schau bitte nach, ob der Kunde einem Wechsel zustimmt, bevor ich mit dem Dessert anfange."],
        ["Guten Morgen, Gebäudeverwaltung hier. Die Arbeiten an der Wasserleitung beginnen nicht wie angekündigt um sieben, sondern erst um neun. Bis elf Uhr soll alles wieder funktionieren. Füllen Sie die Behälter bitte vorher."],
        ["Hier ist die Personalabteilung. Die Bewerbungsunterlagen sind vollständig. Für das Gespräch am Freitag fehlt uns nur noch Ihre Zusage. Eine kurze Nachricht per E-Mail genügt."],
        ["Guten Tag, Wäscherei Friedrich. Die bestellten Tischdecken liegen bereit. Da unsere Zufahrt gesperrt ist, holen Sie die Ware bitte nicht wie üblich am Tor ab. Wir bringen sie zum Parkplatz gegenüber der Post."],
        ["Hallo, Ben hier. Ich habe das Angebot für die Messe überarbeitet. An den Preisen habe ich nichts geändert, aber die Frist für die endgültige Gästezahl habe ich auf Wunsch der Kundin um drei Tage verlängert. Bitte schick ihr die neue Fassung."]
      ], [
        .init(36, "Was soll geklärt werden?", ["Der Preis der Birnen", "Die Zustimmung zu einer anderen Obstsorte", "Der Bestand an Äpfeln"], "b", "Der Kunde muss mit dem Wechsel einverstanden sein."),
        .init(37, "Wann beginnen die Arbeiten?", ["Um sieben", "Um elf", "Um neun"], "c", "Der Beginn wurde von sieben auf neun verschoben."),
        .init(38, "Was wird von der angerufenen Person erwartet?", ["Eine Bestätigung per E-Mail", "Ein neues Zeugnis", "Eine Absage für Freitag"], "a", "Nur die Zusage fehlt."),
        .init(39, "Wo findet die Übergabe statt?", ["In der Post", "Auf dem Parkplatz", "Am Tor"], "b", "Der Parkplatz liegt gegenüber der Post."),
        .init(40, "Was wurde im Angebot geändert?", ["Die Gästezahl", "Der Preis", "Ein Abgabetermin"], "c", "Die Kundin hat drei Tage mehr Zeit.")
      ])
    ],
    [.call("Guten Tag, hier spricht Herr Arno Falk, ich buchstabiere, F, A, L, K, vom Tagungshaus Ufer. Leider wurden heute für unsere Tagung nur acht statt der vereinbarten zwölf Kaffeekannen geliefert. Die nächste Pause beginnt um halb drei. Wir brauchen die vier fehlenden Kannen spätestens um vierzehn Uhr im Saal zwei. Bitte rufen Sie mich gleich zurück und teilen Sie mir mit, ob Sie das schaffen. Meine Nummer ist null vier null, acht drei, sieben fünf, zwei sechs. Ich wiederhole, null vier null, acht drei, sieben fünf, zwei sechs.", "c", ["Arno Falk · Tagungshaus Ufer", "040 837526", "8 statt 12 Kaffeekannen, 4 fehlen, Saal 2, bis 14 Uhr, Pause 14.30 Uhr", "Sofort zurückrufen und rechtzeitige Nachlieferung klären."])],
    [
      .match("Sprachbausteine 1", """
        Ergänzen Sie den Text mit sechs verschiedenen Wörtern aus der Liste.

        Sehr geehrter Herr Gärtner,
        wir bedanken uns [46] Ihre Anfrage. Die Räume, in [47] Sie die Feier planen, haben wir bereits besichtigt. [48] die Küche sehr klein ist, können wir dort keine warmen Speisen zubereiten. Wir schlagen [49] vor, das Essen fertig anzuliefern. Bitte nennen Sie uns die genaue Gästezahl, [50] wir die benötigte Menge berechnen können. Wir freuen uns [51] Ihre Rückmeldung.
        Mit freundlichen Grüßen
        Jana Reuter
        """, ["damit", "auf", "denen", "trotz", "für", "deshalb", "da", "dessen", "sondern", "vom"], 46,
        ["46", "47", "48", "49", "50", "51"], "ecgfab"),
      BerufPart("Sprachbausteine 2", """
        Ergänzen Sie die geschäftliche Nachricht.

        Sehr geehrte Frau Walter,
        hiermit nehmen wir [52] auf Ihre Nachricht vom Montag. Dass die Lieferung verspätet eingetroffen ist, [53] wir sehr. Die Verzögerung ist auf einen Fehler bei der Tourenplanung [54]. Als Ausgleich schreiben wir Ihnen die Liefergebühr [55]. Den Betrag können Sie bei der nächsten Zahlung in [56] bringen. Für Rückfragen stehen wir Ihnen jederzeit [57].
        Mit freundlichen Grüßen
        Kundenservice Stadtgarten
        """, [
          .init(52, "52", ["Rücksichtnahme", "Bezug", "Auskunft"], "b", "Bezug nehmen auf"),
          .init(53, "53", ["bedauern", "entschuldigt", "vermissen"], "a", "Wir bedauern, dass …"),
          .init(54, "54", ["vorauszusetzen", "abzunehmen", "zurückzuführen"], "c", "auf einen Fehler zurückzuführen sein"),
          .init(55, "55", ["fest", "gut", "vor"], "b", "einen Betrag gutschreiben"),
          .init(56, "56", ["Abzug", "Auftrag", "Einsatz"], "a", "in Abzug bringen"),
          .init(57, "57", ["in Aussicht", "zur Auswahl", "zur Verfügung"], "c", "für Rückfragen zur Verfügung stehen")
        ]),
      .forum("Die Kantine möchte künftig nur noch Essen für Beschäftigte anbieten, die bis zum Vortag bestellt haben. So soll weniger weggeworfen werden.",
             "Wer freiwillig am Wochenende arbeitet, soll statt eines Zuschlags künftig zwei zusätzliche freie Nachmittage bekommen.",
             "A · Abfallvermeidung und spontane Schichtwechsel abwägen. B · Finanzielle Bedürfnisse und Planbarkeit der Freizeit vergleichen. Eine konkrete Alternative nennen.")
    ],
    oral(["Schildern Sie die Stellensuche in einem Land Ihrer Wahl. Welche Kontakte und Unterlagen helfen dabei?",
          "Erklären Sie, wie Sie sich auf ein Vorstellungsgespräch vorbereiten und welche Fehler Sie vermeiden würden.",
          "Beschreiben Sie eine Dienstleistung, die Sie gut kennen. Welchen Nutzen hat sie und wo liegen ihre Grenzen?",
          "Stellen Sie eine eigene Geschäftsidee vor. Wen möchten Sie erreichen und wodurch unterscheidet sich Ihr Angebot?"],
         ["Ich würde gern öfter mit dem Rad zur Arbeit fahren. Wie kommst du morgens hierher?", "Ich suche einen Kurs für den Feierabend. Was würdest du gern lernen?"],
         "Für eine Tagung mit 60 Gästen wurde der Speisesaal wegen eines Wasserschadens gesperrt. Zwei kleinere Räume sind frei, einer davon nur über Treppen erreichbar. In einer Stunde beginnt das Mittagessen. Planen Sie eine zugängliche Ausgabe, die Information der Gäste und die Abstimmung mit der Küche.")
  ])
}
