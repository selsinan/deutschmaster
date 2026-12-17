extension ListeningDialogue {
  static let professional: [ListeningDialogue] = [
    .init(
      "Übergabe in der Spätschicht",
      turns: [
        "Können wir die Übergabe heute eine halbe Stunde vorziehen? Ich müsste um zwei in der Montage sein.",
        "Das geht leider nicht. Die Frühschicht wartet noch auf die Messwerte. Vor halb drei kann ich die Anlage nicht übergeben.",
        "Dann schicke ich meine Kollegin in die Montage. Soll ich den Prüfbericht ausdrucken?",
        "Nur falls der Wert außerhalb des erlaubten Bereichs liegt. Sonst genügt der Eintrag im System.",
        "Alles klar. Und bei einer Abweichung rufe ich zusätzlich die Schichtleitung an?",
        "Ja, bitte sofort. Mit der nächsten Messung warten wir dann auf ihre Rückmeldung.",
      ],
      questions: [
        .statement(2, false, "Die beiden einigen sich auf eine frühere Übergabe."),
        .choice(
          4, "Wann ist eine Papierfassung des Berichts nötig?",
          "Wenn die Schichtleitung nicht erreichbar ist.", "Bei jeder Übergabe.",
          "Bei einem Messwert außerhalb der Toleranz.", answer: 2),
        .choice(
          6, "Was soll bei einer Abweichung vor der nächsten Messung passieren?",
          "Die Frühschicht soll die Anlage freigeben.",
          "Die Montage soll einen neuen Bericht schreiben.",
          "Die Schichtleitung soll sich dazu äußern.", answer: 2),
      ]),
    .init(
      "Teilnahme an der Fortbildung",
      turns: [
        "Ich bin am Dienstag bei einem Kunden in Bremen. Kann ich mich zur Schulung online dazuschalten?",
        "Für den Vortrag schon. Für die praktische Übung müssen Sie aber persönlich da sein.",
        "Soll ich dann den Kundentermin absagen?",
        "Nein, die Übung können Sie am Donnerstag nachholen. Melden Sie sich dafür bis morgen bei der Personalabteilung an.",
        "Ich habe der Seminarleitung schon geschrieben. Reicht das nicht?",
        "Leider nicht. Die Personalabteilung führt die verbindliche Liste.",
      ],
      questions: [
        .statement(2, true, "Ein Teil der Fortbildung kann aus der Ferne besucht werden."),
        .choice(
          4, "Was soll die Person bis morgen tun?", "Sich für den Praxistermin anmelden.",
          "Eine Reise stornieren.", "Einen neuen Kunden besuchen.", answer: 0),
        .choice(
          6, "Wer führt die verbindliche Anmeldeliste?", "Der Kunde in Bremen.",
          "Die Seminarleitung vor Ort.", "Die Personalabteilung.", answer: 2),
      ]),
    .init(
      "Beschädigte Ware",
      turns: [
        "Aus der Filiale kommt gerade eine Reklamation. Bei sechs Tischen sind die Kanten beschädigt. Soll ich gleich Ersatz losschicken?",
        "Warte bitte. Die Filiale braucht am Freitag nur zwei davon für die Ausstellung. Vier können wir vor Ort reparieren.",
        "Dann reserviere ich zwei Tische. Muss der Fahrer die beschädigten gleich mitnehmen?",
        "Nein, unser Techniker sieht sich zuerst alle sechs an. Schick ihm heute noch die Bilder.",
        "Die Fotos habe ich. Und wer sagt der Filiale Bescheid?",
        "Das übernehme ich, sobald du den Versand bestätigt hast.",
      ],
      questions: [
        .statement(2, false, "Die Filiale benötigt bis Freitag sechs neue Tische."),
        .choice(
          4, "Was ist noch heute zu erledigen?", "Alle Möbel abholen lassen.",
          "Einen Besuch in der Filiale durchführen.", "Fotos an den Techniker weiterleiten.",
          answer: 2),
        .choice(
          6, "Wann wird die Filiale informiert?", "Nach der Versandbestätigung.",
          "Erst nach der Reparatur.", "Vor der Reservierung der Ersatzware.", answer: 0),
      ]),
    .init(
      "Urlaub im Dezember",
      turns: [
        "Mein Antrag für die Woche vor Weihnachten ist noch offen. Gibt es ein Problem mit dem Dienstplan?",
        "Zwei Anträge überschneiden sich. Die Spätschicht am Mittwoch wäre nicht besetzt.",
        "Ich könnte am Mittwoch arbeiten, wenn ich dafür den Montag nach Weihnachten freibekomme.",
        "Den Montag kann ich Ihnen zusagen. Tragen Sie die Änderung bitte selbst im Portal ein.",
        "Muss ich für die übrigen Tage einen neuen Antrag stellen?",
        "Nein, korrigieren Sie nur den Mittwoch. Danach gebe ich den Antrag frei.",
      ],
      questions: [
        .statement(2, true, "Für eine Schicht fehlt bisher eine Vertretung."),
        .choice(
          4, "Welche Vereinbarung treffen die beiden?",
          "Der gesamte Urlaub wird in den Januar verlegt.",
          "Die Spätschicht wird am Montag gestrichen.",
          "Ein freier Montag gleicht die Arbeit am Mittwoch aus.", answer: 2),
        .choice(
          6, "Wie wird der Antrag bearbeitet?",
          "Ein einzelner Tag im bestehenden Antrag wird geändert.",
          "Ein zweiter Antrag wird auf Papier eingereicht.",
          "Die Personalabteilung nimmt alle Einträge selbst vor.", answer: 0),
      ]),
    .init(
      "Eine unklare Rechnung",
      turns: [
        "Ich wollte die Rechnung für den Druckauftrag freigeben. Der Gesamtbetrag ist höher als im Angebot.",
        "Die zusätzlichen hundert Exemplare haben wir nachträglich bestellt. Der Aufpreis dafür ist in Ordnung.",
        "Mir ist aber auch aufgefallen, dass der Versand zweimal berechnet wurde.",
        "Dann bitte noch nicht überweisen. Fordern Sie bei der Druckerei eine korrigierte Rechnung an.",
        "Schicke ich Ihnen die neue Fassung zur Kontrolle?",
        "Ja, zusammen mit der Bestätigung für die zusätzlichen Exemplare.",
      ],
      questions: [
        .statement(2, false, "Die zusätzlichen Exemplare wurden ohne Auftrag geliefert."),
        .choice(
          4, "Warum soll die Rechnung vorerst nicht bezahlt werden?", "Die Auflage ist zu klein.",
          "Die Druckerei hat keine Zahlungsfrist genannt.",
          "Die Versandkosten stehen doppelt darauf.", answer: 2),
        .choice(
          6, "Welche Unterlage wird neben der neuen Rechnung benötigt?",
          "Der Nachweis der Nachbestellung.", "Der ursprüngliche Lieferschein.",
          "Ein Kontoauszug der Druckerei.", answer: 0),
      ]),
    .init(
      "Störung an der Maschine",
      turns: [
        "Die Warnlampe an der Schneidemaschine ist wieder aus. Können wir die Produktion fortsetzen?",
        "Nein. Auch wenn die Lampe nicht mehr leuchtet, brauchen wir die schriftliche Freigabe vom technischen Dienst.",
        "Der hat mir am Telefon gesagt, dass der Fehler behoben ist.",
        "Das genügt leider nicht. Nutzen Sie bis dahin die Maschine in Halle drei, die ist gerade frei.",
        "Was ist mit dem Eilauftrag für Köln?",
        "Der hat Vorrang. Den Auftrag für Bonn habe ich auf morgen verschoben.",
      ],
      questions: [
        .statement(2, false, "Nach dem Anruf darf die betroffene Maschine wieder benutzt werden."),
        .choice(
          4, "Wie soll die Arbeit weitergehen?", "Mit einer kleineren Bestellung aus Bonn.",
          "Erst nach einer neuen telefonischen Zusage.", "An einem anderen Standort im Betrieb.",
          answer: 2),
        .choice(
          6, "Was wird zuerst bearbeitet?", "Die Wartung der Ersatzmaschine.",
          "Die eilige Bestellung aus Köln.", "Die Bestellung aus Bonn.", answer: 1),
      ]),
    .init(
      "Ein neuer Kollege",
      turns: [
        "Unser neuer Kollege fängt am Montag an. Hat er bereits Zugang zum Buchungssystem?",
        "Die Kennung ist eingerichtet, aber er muss sie beim ersten Anmelden selbst aktivieren.",
        "Dann zeige ich ihm morgens gleich die Software.",
        "Bitte erst nach der Sicherheitsunterweisung. Die beginnt um neun und dauert ungefähr eine Stunde.",
        "Und den Rundgang durch das Lager mache ich mit ihm nach dem Mittagessen?",
        "Gern. Die Schutzschuhe hole ich vorher in der Verwaltung ab.",
      ],
      questions: [
        .statement(2, true, "Der neue Mitarbeiter muss seinen Zugang noch aktivieren."),
        .choice(
          4, "Womit beginnt die Einführung am Montag?", "Mit der Buchungssoftware.",
          "Mit den Sicherheitsregeln.", "Mit der Besichtigung des Lagers.", answer: 1),
        .choice(
          6, "Was wird vor dem Rundgang besorgt?", "Ein neuer Zugangscode.", "Schutzausrüstung.",
          "Eine Liste der Lagerbestände.", answer: 1),
      ]),
    .init(
      "Besetzung am Empfang",
      turns: [
        "Könntest du heute schon um zwölf den Empfang übernehmen? Ich muss kurzfristig in eine Besprechung.",
        "Ab zwölf bin ich noch im Kundengespräch. Ich könnte dich ab Viertel nach zwölf ablösen.",
        "Das reicht. Die ersten fünfzehn Minuten übernimmt unsere Auszubildende. Sie darf nur keine Verträge unterschreiben.",
        "Und falls jemand mit einem Vertrag kommt?",
        "Bitte die Person, kurz zu warten. Ich bin spätestens um halb eins zurück.",
        "Gut, dann trage ich die Vertretung gleich in den Kalender ein.",
      ],
      questions: [
        .statement(3, true, "Die Auszubildende hilft für kurze Zeit am Empfang aus."),
        .choice(
          5, "Was soll bei einer Vertragsunterschrift geschehen?",
          "Der Kunde soll auf die zuständige Person warten.",
          "Man soll den Kunden auf morgen vertrösten.",
          "Die Auszubildende soll allein unterschreiben.", answer: 0),
        .choice(
          2, "Wann kann die zweite Person am Empfang beginnen?", "Um 12.15 Uhr.", "Um 12 Uhr.",
          "Um 12.30 Uhr.", answer: 0),
      ]),
    .init(
      "Doppelbuchung im Hotel",
      turns: [
        "Für die Reisegruppe ist ein Zimmer doppelt vergeben worden. Im Partnerhotel wäre noch ein Doppelzimmer frei.",
        "Haben Sie dort schon verbindlich gebucht?",
        "Bis jetzt habe ich das Zimmer nur bis achtzehn Uhr reservieren lassen. Es ist etwas teurer als unseres.",
        "Den Unterschied übernehmen wir. Fragen Sie erst die Gäste, ob sie mit dem Wechsel einverstanden sind.",
        "Soll ich ein Taxi für die Fahrt bestellen?",
        "Unser Hotelbus kann sie hinbringen. Bitte geben Sie dem Fahrer rechtzeitig Bescheid.",
      ],
      questions: [
        .statement(3, false, "Das Zimmer im Partnerhotel wurde bereits endgültig gebucht."),
        .choice(
          4, "Was soll vor der festen Buchung passieren?", "Die ganze Gruppe soll umziehen.",
          "Die Gäste sollen dem Wechsel zustimmen.", "Die Gäste sollen den Aufpreis bezahlen.",
          answer: 1),
        .choice(
          6, "Wie kommen die Gäste zur neuen Unterkunft?", "Mit einem bestellten Taxi.",
          "Mit dem hoteleigenen Bus.", "Mit öffentlichen Verkehrsmitteln.", answer: 1),
      ]),
    .init(
      "Mobiler Arbeitstag",
      turns: [
        "Am Donnerstag ist Inventur. Gilt mein vereinbarter Tag im Homeoffice trotzdem?",
        "Für die Zählung selbst brauchen wir alle vor Ort. Den Abgleich der Zahlen können Sie aber später zu Hause machen.",
        "Dann würde ich mittags nach Hause fahren und die Liste von dort schicken.",
        "Das passt, sofern die Zählung bis dahin abgeschlossen ist. Die endgültige Liste brauche ich erst Freitag früh.",
        "Soll ich bei Unterschieden bis Freitag warten?",
        "Auf keinen Fall. Auffälligkeiten melden Sie bitte noch am selben Tag telefonisch.",
      ],
      questions: [
        .statement(2, true, "Ein Teil der Inventur lässt sich von zu Hause erledigen."),
        .choice(
          6, "Wie sollen Abweichungen gemeldet werden?", "Bei der nächsten Teamsitzung.",
          "Am Freitag zusammen mit der Liste.", "Noch am Donnerstag per Telefon.", answer: 2),
        .choice(
          4, "Unter welcher Voraussetzung darf die Person mittags gehen?",
          "Alle Bestände sind bereits gezählt.", "Die nächste Inventur ist geplant.",
          "Die endgültige Liste ist verschickt.", answer: 0),
      ]),
  ]
}
