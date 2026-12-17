extension ListeningDialogue {
  static let conversations: [ListeningDialogue] = [
    .init(
      "Ein Samstag am See",
      turns: [
        "Wir wollten am Samstag mit dem Zug zum See fahren. Bleibt es dabei?",
        "Der Zug fährt wegen der Baustelle nicht. Es gibt einen Bus, aber wir könnten auch mit dem Fahrrad fahren.",
        "Mit dem Fahrrad brauchen wir fast zwei Stunden. Nehmen wir lieber den Bus. Wo fährt der ab?",
        "Am Rathaus, nicht am Bahnhof. Wir treffen uns um Viertel vor neun. Der Bus kommt um neun.",
        "Gut. Sollen wir dort etwas essen gehen?",
        "Das Café macht erst im Juni wieder auf. Bring dir lieber ein Brot mit. Getränke kaufe ich für uns beide.",
      ],
      questions: [
        .statement(2, false, "Der Zug fährt am Samstag wie üblich."),
        .statement(3, true, "Die Fahrt mit dem Rad dauert der ersten Person zu lange."),
        .statement(4, false, "Der Bus hält vor dem Bahnhof."),
        .statement(4, true, "Die beiden wollen sich fünfzehn Minuten vor der Abfahrt treffen."),
        .statement(6, true, "Die zweite Person kümmert sich um die Getränke."),
        .choice(
          4, "Wo treffen sich die beiden?", "Am Bahnhof.", "Am Rathaus.", "Im Café.", answer: 1),
      ]),
    .init(
      "Freiwillig vorlesen",
      turns: [
        "Ich würde gern beim Vorlesen helfen, aber ich habe noch nie mit Kindern gearbeitet.",
        "Das ist kein Problem. Am Anfang lesen Sie zusammen mit jemandem, der schon länger dabei ist.",
        "Muss ich dafür jede Woche kommen? Ich arbeite im Schichtdienst.",
        "Im ersten Monat ja. Danach reicht es, wenn Sie alle zwei Wochen kommen. Die Termine sprechen wir vorher ab.",
        "Darf ich selbst ein Buch aussuchen?",
        "Gern. Es sollte nur nicht länger als zwanzig Minuten dauern. Den Rest der Stunde malen die Kinder.",
      ],
      questions: [
        .statement(2, true, "Auch ohne Erfahrung kann man mitmachen."),
        .statement(2, false, "Neue Helfer lesen gleich beim ersten Termin allein vor."),
        .statement(4, true, "Später sind zwei Wochen Abstand zwischen den Terminen möglich."),
        .statement(6, false, "Die Bücher werden immer von der Leitung ausgewählt."),
        .statement(6, false, "Die Kinder hören eine ganze Stunde lang zu."),
        .choice(
          4, "Wie oft kommt man am Anfang?", "Einmal pro Woche.", "Jeden Tag.", "Alle zwei Wochen.",
          answer: 0),
      ]),
    .init(
      "Der verlorene Schlüssel",
      turns: [
        "Guten Tag, ich glaube, ich habe gestern beim Einkaufen meinen Schlüssel verloren.",
        "Gestern wurden zwei Schlüssel abgegeben. Was hängt an Ihrem?",
        "Ein rotes Band und ein kleiner Fisch aus Holz.",
        "Dann haben wir Ihren wohl hier. Den können Sie noch bis Freitag an der Kasse abholen. Danach bringen wir alles ins Rathaus.",
        "Ich bin erst am Samstag wieder in der Stadt. Kann mein Bruder heute vorbeikommen?",
        "Ja, schreiben Sie ihm bitte eine Vollmacht. Er soll außerdem seinen Ausweis zeigen.",
      ],
      questions: [
        .statement(2, false, "Gestern hat man nur einen Schlüssel gefunden."),
        .statement(3, true, "Am gesuchten Schlüssel hängt ein Tier aus Holz."),
        .statement(4, false, "Der Schlüssel liegt schon im Rathaus."),
        .statement(5, true, "Die Person möchte ihren Bruder schicken."),
        .statement(6, true, "Der Bruder braucht eine schriftliche Erlaubnis."),
        .choice(
          4, "Wo ist der Schlüssel bis Freitag?", "Im Rathaus.", "An der Kasse.",
          "Bei der Polizei.", answer: 1),
      ]),
    .init(
      "Ein Auto für den Tag",
      turns: [
        "Ich brauche am Sonntag ein Auto für den Umzug. Hast du schon mal eins über die App gemietet?",
        "Ja. Die Anmeldung kostet nichts. Du zahlst für die Stunden und zusätzlich für jeden Kilometer.",
        "Muss ich den Wagen dahin zurückbringen, wo ich ihn abgeholt habe?",
        "Bei den kleinen Autos nicht. Einen Transporter musst du aber an derselben Station abgeben.",
        "Gut, ich brauche einen Transporter. Muss ich auch tanken?",
        "Nur wenn der Tank weniger als ein Viertel voll ist. Im Handschuhfach liegt die Tankkarte.",
      ],
      questions: [
        .statement(2, true, "Für die Anmeldung wird keine Gebühr verlangt."),
        .statement(2, false, "Die Zahl der Kilometer spielt beim Preis keine Rolle."),
        .statement(4, false, "Alle Fahrzeuge müssen an der Abholstation abgegeben werden."),
        .statement(5, true, "Für den Umzug wird ein großes Fahrzeug gebraucht."),
        .statement(6, false, "Vor jeder Rückgabe muss man volltanken."),
        .choice(
          6, "Womit bezahlt man den Kraftstoff?", "Über die App.", "Mit der Karte im Auto.",
          "Mit der eigenen Kreditkarte.", answer: 1),
      ]),
    .init(
      "Planung der Klassenfahrt",
      turns: [
        "Steht schon fest, ob die Klasse in Hamburg übernachten kann?",
        "Leider ist die Jugendherberge voll. Wir schlafen in Lübeck, fahren aber am Dienstag für einen Tag nach Hamburg.",
        "Ändert sich dadurch der Preis für die Eltern?",
        "Nein, das Zimmer ist günstiger. Damit bezahlen wir die zusätzliche Bahnfahrt.",
        "Und müssen die Kinder für das Museum noch Geld mitnehmen?",
        "Die Schule übernimmt den Eintritt. Nur für das Mittagessen am Dienstag brauchen die Kinder etwas Geld.",
      ],
      questions: [
        .statement(2, false, "Die Klasse übernachtet in Hamburg."),
        .statement(2, true, "Ein Tagesausflug ist weiterhin geplant."),
        .statement(4, true, "Die Eltern müssen wegen der Bahnfahrt nicht mehr bezahlen."),
        .statement(6, false, "Den Eintritt ins Museum bezahlt jede Familie selbst."),
        .statement(6, true, "Die Kinder sollen Geld für eine Mahlzeit dabeihaben."),
        .choice(
          4, "Wie wird die zusätzliche Fahrt bezahlt?", "Mit dem gesparten Geld für die Zimmer.",
          "Mit einem Zuschlag für die Eltern.", "Durch eine Spende.", answer: 0),
      ]),
    .init(
      "Ein Stand auf dem Flohmarkt",
      turns: [
        "Ist noch ein Stand für den Flohmarkt am Sonntag frei?",
        "Ja, draußen vor der Halle. Drinnen sind alle Plätze vergeben.",
        "Das macht nichts. Wir verkaufen alte Kinderbücher und ein paar neue Spielsachen.",
        "Gebrauchte Sachen sind in Ordnung. Für neue Waren brauchen Sie eine Genehmigung.",
        "Dann lassen wir die Spielsachen zu Hause. Wann können wir aufbauen?",
        "Ab sieben Uhr. Bitte seien Sie um acht fertig. Die Besucher dürfen erst um neun auf den Platz.",
      ],
      questions: [
        .statement(2, true, "Im Freien gibt es noch freie Plätze."),
        .statement(3, false, "Die Bücher sind neu."),
        .statement(4, false, "Neue Waren dürfen ohne Erlaubnis verkauft werden."),
        .statement(5, true, "Die Spielsachen werden nicht angeboten."),
        .statement(6, true, "Der Aufbau endet eine Stunde vor der Öffnung."),
        .choice(
          6, "Wann kommen die ersten Besucher auf das Gelände?", "Um acht Uhr.", "Um neun Uhr.",
          "Um sieben Uhr.", answer: 1),
      ]),
    .init(
      "Ein Tablet für den Unterricht",
      turns: [
        "Meine Tochter sagt, dass sie ab Montag ein Tablet braucht. Müssen wir sofort eins kaufen?",
        "Nein, wir leihen allen Kindern ein Gerät. Solange sie an der Schule sind, ist das kostenlos.",
        "Darf sie es am Wochenende mit nach Hause nehmen?",
        "Ja, das gehört sogar zu den Hausaufgaben. Wenn etwas kaputtgeht, müssen Sie sich aber gleich bei uns melden.",
        "Und wer bezahlt dann die Reparatur?",
        "Bei einem technischen Fehler die Schule. Wenn das Tablet herunterfällt, zahlen die Eltern.",
      ],
      questions: [
        .statement(2, false, "Die Familien müssen ein eigenes Gerät kaufen."),
        .statement(2, true, "Die Schule verlangt keine Leihgebühr."),
        .statement(4, true, "Die Kinder dürfen das Gerät auch zu Hause nutzen."),
        .statement(4, false, "Ein Schaden soll erst am Ende des Schuljahres gemeldet werden."),
        .statement(6, true, "Bei einem Sturz tragen die Eltern die Kosten."),
        .choice(
          6, "Wann übernimmt die Schule die Reparatur?", "Bei jedem Sturz.", "Bei Verlust.",
          "Bei einem technischen Defekt.", answer: 2),
      ]),
    .init(
      "Unser Garten",
      turns: [
        "Wir suchen ein kleines Beet für Gemüse. Gibt es noch eins?",
        "Im Moment nicht. Aber nächsten Monat zieht eine Familie weg. Ihr Beet wird dann frei.",
        "Dürfen wir dort auch Blumen pflanzen?",
        "Natürlich. Nur Bäume dürfen Sie nicht pflanzen, weil sie den anderen Beeten zu viel Sonne wegnehmen.",
        "Wer kümmert sich um die Wege?",
        "Jede Familie ist einmal im Monat dran. Geräte können Sie kostenlos aus dem Schuppen holen.",
      ],
      questions: [
        .statement(2, false, "Ein Beet ist sofort frei."),
        .statement(2, true, "Eine Familie verlässt den Garten."),
        .statement(4, false, "Auf dem Beet ist ausschließlich Gemüse erlaubt."),
        .statement(4, true, "Bäume würden den Nachbarn Licht nehmen."),
        .statement(6, false, "Für die Nutzung der Geräte bezahlt man extra."),
        .choice(
          6, "Welche Aufgabe hat jede Familie?", "Einmal im Monat die Wege pflegen.",
          "Die Geräte kaufen.", "Einen Baum pflanzen.", answer: 0),
      ]),
    .init(
      "Ein Gast kommt später",
      turns: [
        "Ich bin noch am Flughafen. Mein Flug fällt aus, und der nächste wäre erst übermorgen.",
        "Oh nein! Findest du noch einen Zug für heute?",
        "Ja, ich habe gerade einen Platz im Nachtzug bekommen. Ich bin morgen um halb acht da.",
        "Dann hole ich dich vor der Buchhandlung im Bahnhof ab. Am Gleis ist es morgens immer so voll.",
        "Danke. Können wir danach zuerst zu dir fahren? Ich möchte meinen Koffer loswerden.",
        "Klar. Für die Stadtführung haben wir noch Zeit, die fängt erst um elf an.",
      ],
      questions: [
        .statement(1, true, "Der geplante Flug findet nicht statt."),
        .statement(3, false, "Die Person hat noch keine Fahrkarte."),
        .statement(4, false, "Das Treffen soll direkt am Gleis stattfinden."),
        .statement(5, true, "Vor der Führung möchte der Gast sein Gepäck abstellen."),
        .statement(6, true, "Die Führung beginnt am späten Vormittag."),
        .choice(
          4, "Wo wartet die zweite Person?", "Vor dem Flughafen.", "Am Gleis.",
          "Vor der Buchhandlung.", answer: 2),
      ]),
    .init(
      "Ein Tandem finden",
      turns: [
        "Ich möchte flüssiger Deutsch sprechen. Wie läuft das Tandem bei euch ab?",
        "Wir sprechen eine halbe Stunde Deutsch und dann genauso lange Spanisch. Die Reihenfolge ändern wir jede Woche.",
        "Korrigiert ihr jeden Fehler sofort?",
        "Nein, wir schreiben uns die wichtigsten Fehler auf. Am Ende gehen wir die Notizen zusammen durch.",
        "Trefft ihr euch immer im Café?",
        "Normalerweise schon. Diese Woche machen wir eine Ausnahme, weil ich verreist bin. Wir sprechen per Video.",
      ],
      questions: [
        .statement(2, false, "Es wird länger Deutsch als Spanisch gesprochen."),
        .statement(2, true, "Die Sprache am Anfang wechselt."),
        .statement(4, false, "Während des Gesprächs wird jeder Fehler sofort korrigiert."),
        .statement(4, true, "Die Partner sehen sich die Notizen gemeinsam an."),
        .statement(6, false, "Die beiden treffen sich diese Woche im Café."),
        .choice(
          6, "Warum sprechen die beiden diesmal online?", "Das Café hat geschlossen.",
          "Sie wohnen jetzt in verschiedenen Ländern.", "Eine Person ist unterwegs.", answer: 2),
      ]),
  ]
}
