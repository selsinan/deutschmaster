import Foundation

/// Panel numbers are explicit so changing the order of the deck cannot change
/// the picture shown for an expression.
struct IllustratedIdiom {
  let card: Card
  let asset: String
  let panel: Int

  static func cards(for level: Level) -> [Card] {
    all.filter { $0.card.assignedLevel == level }.map(\.card)
  }

  static let all: [IllustratedIdiom] = {
    source.split(separator: "\n").compactMap { row -> IllustratedIdiom? in
      let p = row.components(separatedBy: "|")
      guard p.count == 7, let level = Level(rawValue: p[0]),
        let panel = Int(p[1].filter(\.isNumber))
      else { return nil }
      let card = Card(word: p[2], tr: p[3], en: p[4], de: p[5], example: p[6], assignedLevel: level)
      return IllustratedIdiom(
        card: card, asset: p[1].hasPrefix("s") ? "IdiomScenes" : "Idioms" + p[0], panel: panel)
    }
  }()
  static func find(_ card: Card) -> IllustratedIdiom? {
    if let location = extraScenes[card.id] {
      return IllustratedIdiom(card: card, asset: location.asset, panel: location.panel)
    }
    return all.first { $0.card.id == card.id }
  }

  // Explicit positions keep artwork stable when levels or the study order change.
  private static let extraScenes: [String: (asset: String, panel: Int)] = [
    "ich habe keine ahnung.": ("LumiIdioms1", 0),
    "das ist mir egal.": ("LumiIdioms1", 1),
    "bescheid sagen": ("LumiIdioms1", 2),
    "lust auf etwas haben": ("LumiIdioms1", 3),
    "keine zeit haben": ("LumiIdioms1", 4),
    "pech haben": ("LumiIdioms1", 5),
    "einen bärenhunger haben": ("LumiIdioms1", 6),
    "das ist nicht mein bier.": ("LumiIdioms1", 7),
    "alles hat ein ende, nur die wurst hat zwei.": ("LumiIdioms1", 8),
    "jemandem einen korb geben": ("LumiIdioms2", 0),
    "zwei fliegen mit einer klappe schlagen": ("LumiIdioms2", 1),
    "ins kalte wasser springen": ("LumiIdioms2", 2),
    "etwas auf die lange bank schieben": ("LumiIdioms2", 3),
    "däumchen drehen": ("LumiIdioms2", 4),
    "das ist schnee von gestern.": ("LumiIdioms2", 5),
    "die kirche im dorf lassen": ("LumiIdioms2", 6),
    "sich den kopf zerbrechen": ("LumiIdioms2", 7),
    "jemandem die kalte schulter zeigen": ("LumiIdioms2", 8),
    "mit jemandem pferde stehlen können": ("LumiIdioms3", 0),
    "auf eigenen beinen stehen": ("LumiIdioms3", 1),
    "einen strich durch die rechnung machen": ("LumiIdioms3", 2),
    "das kind beim namen nennen": ("LumiIdioms3", 3),
    "nicht alle tassen im schrank haben": ("LumiIdioms3", 4),
    "etwas in kauf nehmen": ("LumiIdioms3", 5),
    "sich ins fäustchen lachen": ("LumiIdioms3", 6),
    "den teufel an die wand malen": ("LumiIdioms3", 7),
    "kalt erwischt werden": ("LumiIdioms3", 8),
    "auf großem fuß leben": ("LumiIdioms4", 0),
    "jemandem ein bein stellen": ("LumiIdioms4", 1),
    "die zähne zusammenbeißen": ("LumiIdioms4", 2),
    "unter vier augen sprechen": ("LumiIdioms4", 3),
    "kein blatt vor den mund nehmen": ("LumiIdioms4", 4),
    "jemandem sand in die augen streuen": ("LumiIdioms4", 5),
    "einen bock schießen": ("LumiIdioms4", 6),
    "das ruder herumreißen": ("LumiIdioms4", 7),
    "aus dem nähkästchen plaudern": ("LumiIdioms4", 8),
    "zwischen den zeilen lesen": ("LumiIdioms5", 0),
    "das zünglein an der waage sein": ("LumiIdioms5", 1),
    "den gürtel enger schnallen": ("LumiIdioms5", 2),
    "über seinen eigenen schatten springen": ("LumiIdioms5", 3),
    "das kind mit dem bade ausschütten": ("LumiIdioms5", 4),
    "etwas in den wind schlagen": ("LumiIdioms5", 5),
    "jemandem die stirn bieten": ("LumiIdioms5", 6),
    "auf verlorenem posten stehen": ("LumiIdioms5", 7),
    "hals- und beinbruch!": ("LumiIdioms5", 8),
    "es regnet in strömen.": ("LumiIdioms6", 0),
    "das ist mir wurst.": ("LumiIdioms6", 1),
    "das ist ein katzensprung.": ("LumiIdioms6", 2),
    "die katze im sack kaufen": ("LumiIdioms6", 3),
    "jemandem einen bären aufbinden": ("LumiIdioms6", 4),
    "da liegt der hund begraben.": ("LumiIdioms6", 5),
    "ins gras beißen": ("LumiIdioms6", 6),
    "ein tropfen auf den heißen stein": ("LumiIdioms6", 7),
    "jemandem auf den zahn fühlen": ("LumiIdioms6", 8),
    "jemanden über den tisch ziehen": ("LumiIdioms7", 0),
    "das blaue vom himmel versprechen": ("LumiIdioms7", 1),
    "jemandem ein dorn im auge sein": ("LumiIdioms7", 2),
    "das geht auf keine kuhhaut!": ("LumiIdioms7", 3),
    "die flinte ins korn werfen": ("LumiIdioms7", 4),
    "einen narren an jemandem gefressen haben": ("LumiIdioms7", 5),
    "wie die made im speck leben": ("LumiIdioms7", 6),
    "das zeitliche segnen": ("LumiIdioms7", 7),
    "jemandem die stange halten": ("LumiIdioms7", 8),
  ]

  private static let source = """
    A1|0|von Herzen danken|içtenlikle teşekkür etmek|thank sincerely|sehr herzlich Danke sagen|Ich danke dir von Herzen für das Geschenk.
    A1|1|gut drauf sein|keyfi yerinde olmak|be in a good mood|fröhlich sein|Die Sonne scheint. Ich bin gut drauf!
    A1|2|schlecht drauf sein|keyifsiz olmak|be in a bad mood|schlechte Laune haben|Paul ist heute schlecht drauf.
    A1|3|Alles klar!|Tamam, anlaşıldı!|Got it!|Ich verstehe.|Wir treffen uns um acht. Alles klar!
    A1|4|fix und fertig sein|bitkin düşmek|be exhausted|sehr müde sein|Es ist spät. Ich bin fix und fertig.
    A1|5|es eilig haben|acelesi olmak|be in a hurry|wenig Zeit haben|Ich habe es eilig. Mein Bus kommt!
    A1|6|jemanden lieb haben|birini çok sevmek|be fond of someone|jemanden sehr mögen|Mama, ich habe dich lieb!
    A1|7|alle Zeit der Welt haben|bol bol zamanı olmak|have all the time in the world|sehr viel Zeit haben|Heute habe ich alle Zeit der Welt.
    A1|8|es sich schmecken lassen|afiyetle yemek|enjoy a meal|mit Freude essen|Der Kuchen ist für dich. Lass es dir schmecken!
    A1|s1|die Daumen drücken|şans dilemek|keep your fingers crossed|jemandem Glück wünschen|Du hast morgen eine Prüfung. Ich drücke dir die Daumen!
    A2|0|Tomaten auf den Augen haben|gözünün önündekini görememek|miss something obvious|etwas direkt vor sich nicht sehen|Da ist ja mein Schlüssel! Ich hatte Tomaten auf den Augen.
    A2|1|jemandem fällt ein Stein vom Herzen|içi rahatlamak|feel relieved|eine große Sorge verlieren|Du bist wieder gesund! Mir fällt ein Stein vom Herzen.
    A2|2|die Nase in ein Buch stecken|kitaba gömülmek|bury your nose in a book|viel und gern lesen|Nach dem Essen steckt er die Nase in ein Buch.
    A2|3|jemandem unter die Arme greifen|birine yardım eli uzatmak|give someone a hand|jemandem helfen|Kannst du mir beim Umzug unter die Arme greifen?
    A2|4|Schwein haben|şansı yaver gitmek|get lucky|Glück haben|Der Bus hat gewartet. Da habe ich Schwein gehabt!
    A2|5|die Nase voll haben|canına tak etmek|be fed up|etwas nicht mehr wollen|Ich habe die Nase voll von diesem Regen!
    A2|6|nur Bahnhof verstehen|hiçbir şey anlamamak|not understand a word|gar nichts verstehen|Der Mann spricht sehr schnell. Ich verstehe nur Bahnhof.
    A2|7|jemandem geht ein Licht auf|birden kafasına dank etmek|suddenly understand|plötzlich etwas verstehen|Jetzt geht mir ein Licht auf! So geht das also.
    A2|8|um den heißen Brei herumreden|lafı dolandırmak|beat around the bush|nicht direkt sagen, was man meint|Rede nicht um den heißen Brei herum. Was ist los?
    B1|0|den Stier bei den Hörnern packen|sorunun üstüne cesaretle gitmek|take the bull by the horns|ein Problem mutig angehen|Ich packe den Stier bei den Hörnern und rufe die Chefin an.
    B1|1|ins Fettnäpfchen treten|pot kırmak|put your foot in it|etwas Unpassendes sagen oder tun|Mit der Frage nach ihrem Alter bin ich ins Fettnäpfchen getreten.
    B1|2|jemandem etwas ins Ohr flüstern|kulağına bir şey fısıldamak|whisper in someone’s ear|jemandem leise etwas sagen|Sie flüsterte mir die Antwort ins Ohr.
    B1|3|einen Frosch im Hals haben|sesi kısık veya boğuk olmak|have a frog in your throat|nicht klar sprechen können|Ich brauche etwas Wasser. Ich habe einen Frosch im Hals.
    B1|4|etwas durch die Blume sagen|bir şeyi dolaylı yoldan söylemek|hint at something tactfully|etwas indirekt und vorsichtig ausdrücken|Er hat mir durch die Blume gesagt, dass ich zu spät bin.
    B1|5|auf Wolke sieben schweben|mutluluktan havalara uçmak|be on cloud nine|sehr verliebt oder glücklich sein|Seit sie Amir kennt, schwebt sie auf Wolke sieben.
    B1|6|die Katze aus dem Sack lassen|ağzındaki baklayı çıkarmak|let the cat out of the bag|ein Geheimnis verraten|Jetzt lass die Katze aus dem Sack! Wo feiert ihr?
    B1|7|Da steppt der Bär!|Orası çok hareketli!|The place is buzzing!|Dort ist viel los.|Komm zum Straßenfest. Da steppt der Bär!
    B1|8|den roten Faden verlieren|düşüncesinin akışını kaybetmek|lose the thread|nicht mehr wissen, wie es weitergeht|Nach der Pause habe ich beim Vortrag den roten Faden verloren.
    B1|s2|auf dem Schlauch stehen|bir türlü anlayamamak|draw a blank|etwas gerade nicht verstehen|Erklärst du mir das noch mal? Ich stehe gerade auf dem Schlauch.
    B1|s3|das Handtuch werfen|pes etmek|throw in the towel|aufgeben|Auch nach zwei Absagen will sie das Handtuch nicht werfen.
    B2|0|sich auf dünnes Eis begeben|riskli bir işe kalkışmak|tread on thin ice|etwas Riskantes tun|Mit dieser unbelegten Behauptung begeben Sie sich auf dünnes Eis.
    B2|1|alles unter einen Hut bringen|birçok işi bağdaştırmak|fit everything in|verschiedene Pflichten vereinbaren|Wie bringst du Beruf, Familie und Sprachkurs unter einen Hut?
    B2|2|eine Gratwanderung sein|hassas bir denge gerektirmek|be a delicate balancing act|zwischen zwei Extremen abwägen müssen|Kritik zu üben, ohne jemanden zu verletzen, ist oft eine Gratwanderung.
    B2|3|jemanden im Regen stehen lassen|birini yüzüstü bırakmak|leave someone in the lurch|jemanden ohne Hilfe zurücklassen|Bei der Reklamation ließ mich der Händler im Regen stehen.
    B2|4|viele Bälle in der Luft halten|aynı anda birçok işi yürütmek|juggle many tasks|mehrere Aufgaben gleichzeitig bewältigen|Als Projektleiterin muss ich viele Bälle in der Luft halten.
    B2|5|etwas unter die Lupe nehmen|ince eleyip sık dokumak|examine closely|etwas genau prüfen|Bevor wir unterschreiben, nehmen wir den Vertrag unter die Lupe.
    B2|6|den Kopf in den Sand stecken|sorunu görmezden gelmek|bury your head in the sand|einem Problem ausweichen|Wir dürfen bei sinkenden Umsätzen nicht den Kopf in den Sand stecken.
    B2|7|im selben Boot sitzen|aynı gemide olmak|be in the same boat|von derselben Schwierigkeit betroffen sein|Wir sitzen im selben Boot und müssen gemeinsam handeln.
    B2|8|etwas ins Rollen bringen|bir süreci başlatmak|set something in motion|eine Entwicklung anstoßen|Eine Anfrage aus dem Team hat die Diskussion ins Rollen gebracht.
    B2|s0|den Nagel auf den Kopf treffen|tam isabet etmek|hit the nail on the head|genau das Richtige sagen|Mit Ihrer Analyse haben Sie den Nagel auf den Kopf getroffen.
    C1|0|jemandem eine Karotte vor die Nase halten|birini vaatle oyalamak|dangle a carrot|jemanden mit einer Aussicht locken|Seit Monaten hält man uns mit der angeblichen Prämie eine Karotte vor die Nase.
    C1|1|in ein Wespennest stechen|arı kovanına çomak sokmak|stir up a hornet’s nest|heftige Reaktionen auslösen|Mit der Frage nach den Nebeneinkünften stach sie in ein Wespennest.
    C1|2|jedes Wort auf die Goldwaage legen|her sözcüğü fazla ciddiye almak|weigh every word too carefully|jede Formulierung übergenau nehmen|Man sollte bei einer spontanen Antwort nicht jedes Wort auf die Goldwaage legen.
    C1|3|Öl ins Feuer gießen|ateşe körükle gitmek|add fuel to the fire|einen Konflikt verschärfen|Die öffentliche Schuldzuweisung hat nur Öl ins Feuer gegossen.
    C1|4|zwischen zwei Stühlen sitzen|iki arada bir derede kalmak|be caught between two sides|zwischen gegensätzlichen Interessen stehen|Als Vermittlerin zwischen Vorstand und Team sitze ich oft zwischen zwei Stühlen.
    C1|5|die Spreu vom Weizen trennen|iyiyi kötüden ayırmak|separate the wheat from the chaff|Brauchbares von Unbrauchbarem unterscheiden|Bei der Auswahl seriöser Quellen gilt es, die Spreu vom Weizen zu trennen.
    C1|6|jemanden in den Schatten stellen|birini gölgede bırakmak|outshine someone|jemanden deutlich übertreffen|Mit ihrem Vortrag stellte die Nachwuchsforscherin alle anderen in den Schatten.
    C1|7|den Ausschlag geben|belirleyici olmak|tip the balance|eine Entscheidung maßgeblich beeinflussen|Den Ausschlag gab letztlich die verlässliche Kinderbetreuung.
    C1|8|jemandem den Wind aus den Segeln nehmen|karşı tarafın kozunu elinden almak|take the wind out of someone’s sails|einen erwarteten Einwand entkräften|Mit der vorzeitigen Veröffentlichung nahm sie ihren Kritikern den Wind aus den Segeln.
    C2|0|wie ein Damoklesschwert über jemandem schweben|Demokles’in kılıcı gibi tepesinde asılı durmak|hang over someone like the sword of Damocles|eine anhaltende Bedrohung darstellen|Die drohende Werksschließung schwebte wie ein Damoklesschwert über der Belegschaft.
    C2|1|eine Sisyphusarbeit sein|sonu gelmeyen bir uğraş olmak|be a Sisyphean task|eine endlose vergebliche Mühe sein|Die Einträge ohne automatischen Abgleich aktuell zu halten, erwies sich als Sisyphusarbeit.
    C2|2|für jemanden die Hand ins Feuer legen|birine gözü kapalı kefil olmak|vouch for someone completely|für die Zuverlässigkeit einer Person bürgen|Für die Integrität dieser Gutachterin würde ich die Hand ins Feuer legen.
    C2|3|seine Hände in Unschuld waschen|sorumluluğu üzerinden atmak|wash one’s hands of responsibility|jede Mitschuld von sich weisen|Nach dem Scheitern des Vorhabens wuschen alle Beteiligten ihre Hände in Unschuld.
    C2|4|zwischen Skylla und Charybdis geraten|iki tehlike arasında sıkışıp kalmak|be caught between two perils|zwischen zwei gefährliche Alternativen geraten|Die Redaktion geriet zwischen Skylla und Charybdis, zwischen Zensur und Selbstgefährdung.
    C2|5|den gordischen Knoten durchschlagen|çetrefilli bir sorunu kökten çözmek|cut the Gordian knot|ein komplexes Problem entschlossen lösen|Ein einziger Beschluss durchschlug den gordischen Knoten der Zuständigkeiten.
    C2|6|ein Buch mit sieben Siegeln sein|tam bir muamma olmak|be a closed book|völlig unverständlich bleiben|Die interne Mittelvergabe ist mir nach wie vor ein Buch mit sieben Siegeln.
    C2|7|die Büchse der Pandora öffnen|bir dizi belaya kapı açmak|open Pandora’s box|unabsehbare Schwierigkeiten auslösen|Mit den pauschalen Ausnahmen öffnete der Ausschuss die Büchse der Pandora.
    C2|8|Eulen nach Athen tragen|tereciye tere satmak|carry coals to Newcastle|etwas völlig Überflüssiges tun|Wenn ich diesem Fachpublikum die Grundlagen erläutere, trage ich Eulen nach Athen.
    """
}
