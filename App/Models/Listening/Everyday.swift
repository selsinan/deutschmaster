extension ListeningDialogue {
  static let everyday: [ListeningDialogue] = [
    .matching(
      "Hilfe in der Fahrradwerkstatt",
      turns: [
        "Wer macht heute was? Ich habe die Liste nicht dabei.",
        "Lea repariert die Bremsen. Tom wechselt diesmal die Reifen.",
        "Und wer spricht mit den Kunden? Wieder Tom?",
        "Nein, das macht Ada. Max bringt die fertigen Räder zu den Kunden.",
        "Bleibt dann nur noch die Kasse für Ben?",
        "Genau. Er kann erst ab zwei Uhr nachmittags. Bis dahin nehme ich das Geld an.",
      ],
      pairs: [
        (2, "Lea", "Bremsen reparieren"),
        (2, "Tom", "Reifen wechseln"),
        (4, "Ada", "Kunden beraten"),
        (4, "Max", "Räder ausliefern"),
        (6, "Ben", "Geld annehmen"),
      ], extras: ["Fenster putzen", "Räder bestellen", "Werkzeug kaufen"],
      alternatives: [
        .statement(4, false, "Tom spricht heute mit den Kunden."),
        .choice(
          6, "Wann übernimmt Ben die Kasse?", "Erst morgen.", "Am Vormittag.", "Ab 14 Uhr.",
          answer: 2),
      ]),
    .matching(
      "Für den Kochabend",
      turns: [
        "Wer bringt was zum Kochabend mit?",
        "Lara bringt Reis mit. Emir kauft die Tomaten und Paul besorgt das Brot.",
        "Ich dachte, Paul bringt Getränke mit.",
        "Das macht jetzt Mia. Sie kauft Wasser für alle.",
        "Fehlt noch etwas für den Nachtisch?",
        "Ja, aber darum kümmert sich Lin. Sie bringt Äpfel aus dem Garten mit.",
      ],
      pairs: [
        (2, "Lara", "Reis"),
        (2, "Emir", "Tomaten"),
        (2, "Paul", "Brot"),
        (4, "Mia", "Wasser"),
        (6, "Lin", "Äpfel"),
      ], extras: ["Milch", "Kaffee", "Butter"],
      alternatives: [
        .statement(2, true, "Emir soll Gemüse kaufen."),
        .choice(
          6, "Woher kommen die Äpfel?", "Aus dem Garten.", "Vom Markt.", "Aus dem Supermarkt.",
          answer: 0),
      ]),
    .matching(
      "Die Pakete im Haus",
      turns: [
        "Hier stehen fünf Pakete. Wo wohnen die Leute?",
        "Herr Kaya wohnt ganz oben im Dachgeschoss. Frau Kern wohnt unten im Erdgeschoss.",
        "Und Familie Lang? Noch im zweiten Stock?",
        "Nein, jetzt im dritten. Im zweiten Stock wohnt seit Mai Herr Kurz.",
        "Dann fehlt nur noch Frau Wolf.",
        "Sie wohnt nicht mehr in diesem Haus. Ihr Paket muss ins Nachbarhaus.",
      ],
      pairs: [
        (2, "Herr Kaya", "Im Dachgeschoss"),
        (2, "Frau Kern", "Im Erdgeschoss"),
        (4, "Familie Lang", "Im dritten Stock"),
        (4, "Herr Kurz", "Im zweiten Stock"),
        (6, "Frau Wolf", "Im Nachbarhaus"),
      ], extras: ["Im ersten Stock", "Im Keller", "Im Hinterhaus"],
      alternatives: [
        .statement(4, false, "Familie Lang wohnt noch im zweiten Stock."),
        .choice(
          6, "Wohin muss das letzte Paket?", "Zur Post.", "Ins Haus nebenan.", "In den Keller.",
          answer: 1),
      ]),
    .matching(
      "Sprachen in der Schule",
      turns: [
        "Welche Kurse machen die anderen eigentlich?",
        "Nina lernt jetzt Spanisch, und ihr Bruder Jan macht einen Französischkurs.",
        "Lernt Nina kein Englisch mehr?",
        "Nein. Aber Ali geht noch zum Englischkurs. Julia besucht seit März einen Italienischkurs.",
        "Und was lernt Max? Auch Italienisch?",
        "Er wollte erst, aber jetzt lernt er Türkisch. Seine Freundin kommt aus Ankara.",
      ],
      pairs: [
        (2, "Nina", "Spanisch"),
        (2, "Jan", "Französisch"),
        (4, "Ali", "Englisch"),
        (4, "Julia", "Italienisch"),
        (6, "Max", "Türkisch"),
      ], extras: ["Polnisch", "Arabisch", "Deutsch"],
      alternatives: [
        .statement(4, true, "Julia besucht seit März einen Sprachkurs."),
        .choice(
          6, "Warum lernt Max Türkisch?", "Er fährt in Urlaub.",
          "Seine Freundin kommt aus der Türkei.", "Er arbeitet in Ankara.", answer: 1),
      ]),
    .matching(
      "Die Gäste kommen an",
      turns: [
        "Wir müssen unsere Gäste abholen. Wie kommen sie in die Stadt?",
        "Lina nimmt den Zug und Peter den Bus. Die beiden kommen am Bahnhof an.",
        "Fliegt Frau Simon wieder?",
        "Nein, dieses Mal fährt sie mit dem Auto. Sie holt unterwegs niemanden ab.",
        "Und die zwei aus dem Dorf nebenan?",
        "Omar kommt zu Fuß. Das ist nicht weit. Eva nimmt lieber das Fahrrad.",
      ],
      pairs: [
        (2, "Lina", "Mit dem Zug"),
        (2, "Peter", "Mit dem Bus"),
        (4, "Frau Simon", "Mit dem Auto"),
        (6, "Omar", "Zu Fuß"),
        (6, "Eva", "Mit dem Fahrrad"),
      ], extras: ["Mit dem Flugzeug", "Mit dem Taxi", "Mit der Straßenbahn"],
      alternatives: [
        .statement(4, false, "Frau Simon nimmt einen Gast mit."),
        .choice(
          6, "Warum geht Omar zu Fuß?", "Es fährt kein Bus.", "Der Weg ist kurz.",
          "Sein Rad ist kaputt.", answer: 1),
      ]),
    .matching(
      "Training nach der Schule",
      turns: [
        "Wir machen diese Woche jeden Tag Sport. Wer trainiert wann?",
        "Montags kommt Daria. Dienstags hat Luis die Halle für seine Gruppe.",
        "Ben wollte doch auch am Dienstag kommen.",
        "Er hat jetzt am Donnerstag Zeit. Mittwochs trainiert Jana mit den Kindern.",
        "Und wer ist am Freitag da?",
        "Da kommt Alex. Am Wochenende bleibt die Halle zu.",
      ],
      pairs: [
        (2, "Daria", "Montag"),
        (2, "Luis", "Dienstag"),
        (4, "Ben", "Donnerstag"),
        (4, "Jana", "Mittwoch"),
        (6, "Alex", "Freitag"),
      ], extras: ["Samstag", "Sonntag", "Jeden Tag"],
      alternatives: [
        .statement(4, true, "Jana trainiert mit Kindern."),
        .choice(
          6, "Wann ist die Halle geschlossen?", "Am Freitag.", "Am Mittwoch.", "Am Wochenende.",
          answer: 2),
      ]),
    .matching(
      "Termine in der Praxis",
      turns: [
        "Kannst du mir die Termine für morgen vorlesen?",
        "Frau Roth kommt um acht und Herr Beck um halb neun.",
        "Wann haben wir den Termin mit Frau Yilmaz? Um neun?",
        "Sie hat angerufen und kommt erst um zehn. Um neun sehen wir Herrn Klein.",
        "Dann haben wir vor der Pause noch Frau Sommer.",
        "Richtig, sie kommt um halb zwölf. Danach machen wir eine Stunde Pause.",
      ],
      pairs: [
        (2, "Frau Roth", "8 Uhr"),
        (2, "Herr Beck", "8.30 Uhr"),
        (4, "Frau Yilmaz", "10 Uhr"),
        (4, "Herr Klein", "9 Uhr"),
        (6, "Frau Sommer", "11.30 Uhr"),
      ], extras: ["7 Uhr", "9.30 Uhr", "12 Uhr"],
      alternatives: [
        .statement(4, false, "Frau Yilmaz behält ihren Termin um neun."),
        .choice(
          6, "Wie lange dauert die Pause?", "Zwei Stunden.", "Eine Stunde.", "Eine halbe Stunde.",
          answer: 1),
      ]),
    .matching(
      "In der Bücherei",
      turns: [
        "Ich bin heute zum ersten Mal hier. Wer hilft mir wo?",
        "Am Eingang sitzt Frau Jung. Bei Herrn Falk bekommen Sie einen neuen Ausweis.",
        "Und wer hilft mir am Computer?",
        "Dafür ist Sara da. Ali arbeitet heute in der Kinderabteilung.",
        "Ich suche auch einen Film für heute Abend.",
        "Dann gehen Sie zu Lara. Sie steht dort hinten bei den Filmen.",
      ],
      pairs: [
        (2, "Frau Jung", "Eingang"),
        (2, "Herr Falk", "Ausweise"),
        (4, "Sara", "Computer"),
        (4, "Ali", "Kinderbücher"),
        (6, "Lara", "Filme"),
      ], extras: ["Zeitschriften", "Café", "Musik"],
      alternatives: [
        .statement(2, true, "Herr Falk gibt neue Ausweise aus."),
        .choice(
          6, "Was sucht die Person für den Abend?", "Eine CD.", "Einen Film.", "Ein Kinderbuch.",
          answer: 1),
      ]),
    .matching(
      "Stände beim Straßenfest",
      turns: [
        "Weißt du noch, was unsere Nachbarn beim Fest verkaufen?",
        "Frau Maier verkauft Blumen. Ihr Sohn Leo hat einen Stand mit alten Büchern.",
        "Und wer verkauft Kaffee? Herr Braun?",
        "Nein, Herr Braun verkauft Eis. Kaffee gibt es bei Kim.",
        "Ich möchte für meine Tochter noch ein Spiel kaufen.",
        "Dann frag Ayla. Sie verkauft Spielsachen direkt neben dem Eingang.",
      ],
      pairs: [
        (2, "Frau Maier", "Blumen"),
        (2, "Leo", "Bücher"),
        (4, "Herr Braun", "Eis"),
        (4, "Kim", "Kaffee"),
        (6, "Ayla", "Spielsachen"),
      ], extras: ["Kuchen", "Kleidung", "Obst"],
      alternatives: [
        .statement(4, false, "Bei Herrn Braun kann man Kaffee kaufen."),
        .choice(
          6, "Wo verkauft Ayla ihre Sachen?", "Am Bahnhof.", "Am Eingang.", "In der Schule.",
          answer: 1),
      ]),
    .matching(
      "Der Umzug am Samstag",
      turns: [
        "Haben wir jetzt genug Hilfe für den Umzug?",
        "Ja. Kai mietet den Wagen und fährt ihn. Lili packt die Bücher ein.",
        "Brauchen wir noch jemanden für die Lampen?",
        "Nein, Deniz hängt die Lampen auf. Toni streicht die Wände im Schlafzimmer.",
        "Wer passt auf die Kinder auf? Ich habe noch niemanden gefragt.",
        "Meine Schwester Mila nimmt sie mit auf den Spielplatz. Du kannst in Ruhe die Küche putzen.",
      ],
      pairs: [
        (2, "Kai", "Den Wagen fahren"),
        (2, "Lili", "Bücher einpacken"),
        (4, "Deniz", "Lampen aufhängen"),
        (4, "Toni", "Wände streichen"),
        (6, "Mila", "Kinder betreuen"),
      ], extras: ["Die Küche putzen", "Regale kaufen", "Essen bestellen"],
      alternatives: [
        .statement(2, true, "Kai kümmert sich um den Transport."),
        .choice(
          6, "Was macht Mila mit den Kindern?", "Sie putzen die Küche.",
          "Sie gehen auf den Spielplatz.", "Sie packen Bücher ein.", answer: 1),
      ]),
  ]
}
