extension ListeningDialogue {
  static let elementary: [ListeningDialogue] = [
    .init(
      "Vor dem Deutschkurs",
      turns: [
        "Entschuldigung, ist hier der Deutschkurs?",
        "Ja, aber wir sind heute in Raum zwölf. Hier in Raum zehn ist Englisch.",
        "Ach so. Wann geht es los? Um neun?",
        "Nein, erst um halb zehn. Wir haben noch Zeit.",
        "Gut. Dann hole ich noch einen Kaffee. Möchten Sie auch einen?",
        "Gern, mit Milch, bitte.",
      ],
      questions: [
        .choice(
          2, "Wo ist heute der Deutschkurs?", "In Raum zehn.", "In Raum zwölf.", "In Raum zwei.",
          answer: 1),
        .choice(4, "Wann beginnt der Kurs?", "Um halb zehn.", "Um zehn.", "Um neun.", answer: 0),
      ]),
    .init(
      "In der Bäckerei",
      turns: [
        "Guten Morgen! Ich hätte gern drei Brötchen und ein Brot.",
        "Ein helles oder ein dunkles Brot?",
        "Ein dunkles, bitte. Haben Sie auch Kuchen?",
        "Ja, Apfelkuchen. Ein Stück kostet zwei Euro.",
        "Dann nehme ich noch ein Stück. Kann ich mit Karte zahlen?",
        "Heute leider nur bar.",
      ],
      questions: [
        .choice(
          3, "Welches Brot kauft die Person?", "Ein helles Brot.", "Kein Brot.",
          "Ein dunkles Brot.", answer: 2),
        .choice(
          6, "Wie kann man heute bezahlen?", "Mit Karte.", "Mit dem Handy.", "Mit Bargeld.",
          answer: 2),
      ]),
    .init(
      "Der Bus nach Hause",
      turns: [
        "Fährt die Linie acht zum Markt?",
        "Nein, die acht fährt zum Bahnhof. Zum Markt nehmen Sie die Linie fünf.",
        "Wo hält die fünf? Hier vor der Bank?",
        "Nein, drüben vor der Post.",
        "Und wann kommt der Bus?",
        "In zehn Minuten.",
      ],
      questions: [
        .choice(
          2, "Welche Linie fährt zum Markt?", "Die acht.", "Die zehn.", "Die fünf.", answer: 2),
        .choice(
          4, "Wo wartet man auf den Bus zum Markt?", "Vor der Post.", "Am Bahnhof.",
          "Vor der Bank.", answer: 0),
      ]),
    .init(
      "Am Telefon",
      turns: [
        "Hallo, hier ist Kim. Ist Alex da?",
        "Nein, Alex arbeitet noch. Um sechs ist er wieder zu Hause.",
        "Gut. Ich möchte am Samstag mit ihm ins Kino gehen.",
        "Am Samstag spielt er Fußball. Geht es auch am Sonntag?",
        "Ja, das geht. Bitte sag ihm, er soll mich heute Abend anrufen.",
        "Mache ich!",
      ],
      questions: [
        .choice(2, "Wo ist Alex jetzt?", "Bei der Arbeit.", "Im Kino.", "Zu Hause.", answer: 0),
        .choice(
          5, "Was soll Alex heute Abend machen?", "Kim anrufen.", "Ins Kino gehen.",
          "Fußball spielen.", answer: 0),
      ]),
    .init(
      "An der Theke",
      turns: [
        "Was möchten Sie trinken?",
        "Einen Tee, bitte. Haben Sie auch etwas zu essen?",
        "Ja, wir haben Käsebrote und Suppe.",
        "Dann nehme ich die Suppe. Was kostet alles zusammen?",
        "Der Tee kostet zwei Euro und die Suppe vier. Das macht sechs Euro.",
        "Hier sind zehn Euro.",
      ],
      questions: [
        .choice(
          4, "Was bestellt die Person zum Essen?", "Eine Suppe.", "Ein Käsebrot.", "Einen Salat.",
          answer: 0),
        .choice(
          5, "Wie viel kosten Essen und Getränk zusammen?", "Sechs Euro.", "Vier Euro.",
          "Zehn Euro.", answer: 0),
      ]),
    .init(
      "Treffen im Park",
      turns: [
        "Gehen wir heute in den Park?",
        "Gern, aber ich arbeite bis drei. Treffen wir uns um vier?",
        "Um vier geht es nicht. Wie wäre es um fünf?",
        "Ja, gut. Wieder am See?",
        "Lieber am großen Baum neben dem Café.",
        "Alles klar, dann bis später!",
      ],
      questions: [
        .choice(
          4, "Um wie viel Uhr treffen sie sich?", "Um vier.", "Um fünf.", "Um drei.", answer: 1),
        .choice(5, "Wo wollen sie sich treffen?", "Im Café.", "Am Baum.", "Am See.", answer: 1),
      ]),
    .init(
      "Eine neue Jacke",
      turns: [
        "Kann ich die blaue Jacke anprobieren?",
        "Natürlich. Hier ist Größe achtunddreißig.",
        "Die ist mir zu klein. Haben Sie die Jacke in vierzig?",
        "Ja, aber nur in Grün. In Rot haben wir sie erst morgen wieder.",
        "Grün ist schön. Die passt gut. Die nehme ich.",
        "Sehr gern!",
      ],
      questions: [
        .choice(5, "Welche Farbe hat die neue Jacke?", "Grün.", "Rot.", "Blau.", answer: 0),
        .choice(
          4, "Welche Größe passt?", "Vierzig.", "Zweiundvierzig.", "Achtunddreißig.", answer: 0),
      ]),
    .init(
      "Im Schwimmbad",
      turns: [
        "Hallo! Ist das kleine Becken heute offen?",
        "Nein, nur das große. Das kleine ist ab morgen wieder offen.",
        "Schade. Bis wann kann ich heute schwimmen?",
        "Bis achtzehn Uhr. Am Wochenende bis zwanzig Uhr.",
        "Kann ich hier ein Handtuch kaufen?",
        "Nein, aber Sie können eins leihen.",
      ],
      questions: [
        .choice(
          2, "Welches Becken ist heute offen?", "Beide Becken.", "Nur das kleine.",
          "Nur das große.", answer: 2),
        .choice(
          4, "Bis wann kann man heute schwimmen?", "Bis 18 Uhr.", "Bis 20 Uhr.", "Bis 8 Uhr.",
          answer: 0),
      ]),
    .init(
      "Bei der Apotheke",
      turns: [
        "Guten Tag, ich brauche meine Tabletten. Mein Name ist Winter.",
        "Einen Moment. Die Tabletten sind noch nicht da. Kommen Sie bitte am Nachmittag wieder.",
        "Geht es um drei Uhr?",
        "Bitte erst ab vier. Wir schließen um sieben.",
        "Dann komme ich um fünf. Muss ich noch etwas mitbringen?",
        "Ja, Ihre Karte, bitte.",
      ],
      questions: [
        .choice(
          5, "Wann will die Person wiederkommen?", "Um drei.", "Um fünf.", "Um sieben.", answer: 1),
        .choice(
          6, "Was soll die Person mitbringen?", "Eine Tasche.", "Die Karte.", "Ein Foto.", answer: 1
        ),
      ]),
    .init(
      "Die Einladung",
      turns: [
        "Hallo! Ich habe am Freitag Geburtstag. Am Samstag feiere ich. Kommst du?",
        "Sehr gern. Feierst du wieder im Garten?",
        "Nein, bei mir in der Wohnung. Es regnet am Samstag.",
        "Soll ich einen Kuchen mitbringen?",
        "Danke, den backt meine Schwester. Bring bitte Musik mit.",
        "Gut, das mache ich.",
      ],
      questions: [
        .choice(1, "Wann ist die Feier?", "Am Freitag.", "Am Samstag.", "Am Sonntag.", answer: 1),
        .choice(5, "Was soll der Gast mitbringen?", "Kuchen.", "Getränke.", "Musik.", answer: 2),
      ]),
  ]
}
