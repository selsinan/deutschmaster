import Foundation

/// Learning levels are approximate. A near synonym describes one sense of the headword.
enum ExpressionDeck {
  static let expressions = parse(phrases)
  static let synonyms = parse(pairs)
  // German usage contrasts are teaching material, kept out of user cards and synced data.
  private static let contrasts = Dictionary(uniqueKeysWithValues: pairs.split(separator: "\n").compactMap {
    row -> (String, String)? in
    let fields = row.components(separatedBy: "|")
    guard fields.count == 7 else { return nil }
    return (fields[1].lowercased() + "|" + fields[4], fields[6])
  })
  static func contrast(_ card: Card) -> String? { contrasts[card.id + "|" + card.de] }

  // Group by learning difficulty without changing the existing artwork coordinates or review IDs.
  static let allExpressions =
    expressions
    + IllustratedIdiom.all.map { item -> Card in
      var card = item.card
      switch card.word {
      case "die Daumen drücken": card.assignedLevel = .A2
      case "nur Bahnhof verstehen", "die Nase voll haben", "Schwein haben",
        "Tomaten auf den Augen haben":
        card.assignedLevel = .B1
      default: break
      }
      return card
    }

  private static let byExample = Dictionary(
    allExpressions.filter { !$0.example.isEmpty }.map { ($0.example, $0) },
    uniquingKeysWith: { first, _ in first })

  static func sourceIdiom(_ context: String, for card: Card) -> Card? {
    guard let idiom = byExample[context], idiom.id != card.id else { return nil }
    return idiom
  }

  static func cards(for level: Level, idioms: Bool) -> [Card] {
    let source = idioms ? allExpressions : synonyms
    return source.filter { $0.assignedLevel == level }
  }

  private static func parse(_ text: String) -> [Card] {
    text.split(separator: "\n").compactMap { row in
      let p = row.components(separatedBy: "|")
      guard (5...7).contains(p.count), let level = Level(rawValue: p[0]) else { return nil }
      return Card(
        word: p[1], tr: p[2], en: p[3], de: p[4], example: p.count >= 6 ? p[5] : "", sentences: [],
        assignedLevel: level)
    }
  }

  private static let phrases = """
    A1|Kein Problem!|Önemli değil / Rica ederim|No problem!|Das ist in Ordnung.|Danke für die Hilfe! – Kein Problem!
    A1|Das macht nichts.|Sorun değil / Zararı yok|It doesn’t matter.|Das ist nicht schlimm.|Tut mir leid, ich bin zu spät. – Das macht nichts.
    A1|Ich habe keine Ahnung.|Hiçbir fikrim yok|I have no idea.|Ich weiß es nicht.|Wo ist mein Schlüssel? – Ich habe keine Ahnung.
    A1|Das ist mir egal.|Umurumda değil / Fark etmez|I don’t mind.|Für mich ist beides gut.|Pizza oder Pasta? – Das ist mir egal.
    A2|Bescheid sagen|Haber vermek|let someone know|jemanden informieren|Sag mir Bescheid, wenn du zu Hause bist.
    A2|Lust auf etwas haben|Canı istemek|feel like something|etwas gern machen oder haben wollen|Hast du Lust auf einen Kaffee?
    A1|keine Zeit haben|Vakti olmamak|have no time|gerade zu beschäftigt sein|Sorry, ich habe heute leider keine Zeit.
    A1|Gute Besserung!|Geçmiş olsun!|Get well soon!|Werde bald gesund!|Du bist krank? Gute Besserung!
    A1|Mach's gut!|Kendine iyi bak! / Hoşça kal|Take care!|Pass auf dich auf!|Ich muss los. Mach's gut!
    A1|Bis gleich!|Birazdan görüşürüz|See you in a moment!|Wir sehen uns in wenigen Minuten.|Ich bin in fünf Minuten da. Bis gleich!
    A2|Pech haben|Şanssız olmak|be unlucky|kein Glück haben|Heute habe ich nur Pech gehabt.
    A2|einen Bärenhunger haben|Kurt gibi aç olmak|be as hungry as a bear|sehr hungrig sein|Nach dem Sport habe ich einen Bärenhunger.
    B1|Das ist nicht mein Bier.|Beni ilgilendirmez / Benim işim değil|That’s none of my business.|Das geht mich nichts an.|Was er macht, ist nicht mein Bier.
    B1|Alles hat ein Ende, nur die Wurst hat zwei.|Her şey biter / Bu da geçer|All things come to an end.|Nichts dauert für immer.|Sei nicht traurig, alles hat ein Ende, nur die Wurst hat zwei.
    B1|jemandem einen Korb geben|Birini reddetmek (genelde flörtte)|turn someone down|jemanden beim Flirten abweisen|Sie hat ihm leider einen Korb gegeben.
    B2|zwei Fliegen mit einer Klappe schlagen|Bir taşla iki kuş vurmak|kill two birds with one stone|mit einer Handlung zwei Ziele erreichen|So schlagen wir zwei Fliegen mit einer Klappe.
    B1|ins kalte Wasser springen|Bilmediği bir işe direkt dalmak|jump in at the deep end|etwas Neues ohne Vorbereitung wagen|Am ersten Arbeitstag musste ich ins kalte Wasser springen.
    C1|etwas auf die lange Bank schieben|Sürekli ertelemek|keep putting something off|etwas immer wieder aufschieben|Schiebe die Hausaufgaben nicht auf die lange Bank!
    B1|Däumchen drehen|Boş boş oturmak / Vakit öldürmek|twiddle your thumbs|untätig warten|Im Wartezimmer musste ich eine Stunde Däumchen drehen.
    B1|Das ist Schnee von gestern.|Eski konu, çoktan bitti / Geçmişte kaldı|That’s old news.|Das ist längst vorbei.|Lass uns nicht darüber streiten, das ist Schnee von gestern.
    B1|die Kirche im Dorf lassen|Abartmamak, gerçekçi olmak|keep things in perspective|nicht übertreiben|Jetzt lass mal die Kirche im Dorf! So schlimm ist es nicht.
    B1|sich den Kopf zerbrechen|Çok kafa yormak|rack your brains|intensiv über etwas nachdenken|Ich zerbreche mir den Kopf über dieses Problem.
    B2|jemandem die kalte Schulter zeigen|Soğuk davranmak, görmezden gelmek|give someone the cold shoulder|jemanden absichtlich ignorieren|Seit dem Streit zeigt er mir die kalte Schulter.
    B2|mit jemandem Pferde stehlen können|Çok güvenmek, her yere birlikte gidebilmek|be able to count on someone through thick and thin|sich bei jedem Abenteuer auf jemanden verlassen können|Mit Anna kann man echt Pferde stehlen.
    B2|auf eigenen Beinen stehen|Kendi ayakları üzerinde durmak / Bağımsız olmak|stand on your own two feet|unabhängig sein|Mit 20 wollte er endlich auf eigenen Beinen stehen.
    B2|einen Strich durch die Rechnung machen|Planları bozmak|foil someone’s plans|einen Plan durchkreuzen|Der Sturm hat uns einen Strich durch die Rechnung gemacht.
    B2|das Kind beim Namen nennen|Lafı dolandırmadan, açıkça söylemek|call a spade a spade|etwas offen und direkt aussprechen|Wir müssen das Kind beim Namen nennen: Das Projekt ist gescheitert.
    B2|nicht alle Tassen im Schrank haben|Kafadan çatlak olmak / Saçmalamak|be out of your mind (insulting)|sich völlig verrückt verhalten (abwertend)|Du hast wohl nicht alle Tassen im Schrank!
    B2|etwas in Kauf nehmen|Bir şeyi (olumsuzluğu) göze almak|accept a drawback|einen Nachteil bewusst akzeptieren|Für den Traumjob nimmt er das lange Pendeln in Kauf.
    B2|sich ins Fäustchen lachen|İçten içe sevinmek / Bıyık altından gülmek|chuckle to yourself|sich heimlich über etwas freuen|Er lachte sich ins Fäustchen, als der Plan klappte.
    B2|den Teufel an die Wand malen|Felaket tellallığı yapmak / Kötüyü çağırmak|predict the worst|das Schlimmste vorhersagen|Mal nicht den Teufel an die Wand, es wird schon klappen.
    B2|kalt erwischt werden|Hazırlıksız yakalanmak|be caught off guard|unvorbereitet überrascht werden|Diese Frage hat mich wirklich kalt erwischt.
    B2|auf großem Fuß leben|Lüks içinde / Bol keseden yaşamak|live lavishly|sehr luxuriös leben|Seit seiner Beförderung lebt er auf großem Fuß.
    B2|jemandem ein Bein stellen|Birine çelme takmak / İşini bozmak|trip someone up|jemanden absichtlich behindern|Im Team sollte niemand dem anderen ein Bein stellen.
    B2|die Zähne zusammenbeißen|Dişini sıkmak / Sabretmek|grit your teeth|trotz Schwierigkeiten durchhalten|Wir müssen jetzt die Zähne zusammenbeißen und durchhalten.
    B2|unter vier Augen sprechen|Baş başa / Özel konuşmak|speak in private|zu zweit vertraulich reden|Können wir kurz unter vier Augen sprechen?
    C1|kein Blatt vor den Mund nehmen|Lafını esirgememek, dobra konuşmak|speak your mind|seine Meinung ohne Zurückhaltung sagen|In der Sitzung nimmt sie kein Blatt vor den Mund.
    C1|jemandem Sand in die Augen streuen|Göz boyamak, kandırmak|pull the wool over someone’s eyes|jemanden über die Wahrheit täuschen|Lass dir von den schönen Zahlen keinen Sand in die Augen streuen.
    C1|einen Bock schießen|Büyük bir pot kırmak / Hata yapmak|make a blunder|einen groben Fehler machen|Mit dieser Aussage hat der Pressesprecher einen Bock geschossen.
    C1|das Ruder herumreißen|Durumu tersine çevirmek / Gidişatı kurtarmak|turn things around|eine bedrohliche Entwicklung noch umkehren|Kurz vor der Insolvenz konnte das Team das Ruder herumreißen.
    C2|aus dem Nähkästchen plaudern|Sırları / içeriden bilgileri anlatmak|share inside stories|vertrauliche Einzelheiten erzählen|Nach dem zweiten Glas Wein plauderte er aus dem Nähkästchen.
    C1|zwischen den Zeilen lesen|İma edileni anlamak|read between the lines|unausgesprochene Hinweise verstehen|Man muss bei diesem Vertrag genau zwischen den Zeilen lesen.
    C2|das Zünglein an der Waage sein|Dengeleri belirleyen kritik etken olmak|tip the scales|bei einem knappen Ergebnis entscheidend sein|Deine Stimme könnte das Zünglein an der Waage sein.
    C1|den Gürtel enger schnallen|Kemer sıkmak / Tasarruf etmek|tighten your belt|Ausgaben reduzieren müssen|In wirtschaftlich schwierigen Zeiten müssen viele den Gürtel enger schnallen.
    C1|über seinen eigenen Schatten springen|Önyargısını veya inadını yenip zor olanı yapmak|overcome your reluctance|sich zu etwas überwinden|Für die Versöhnung musste er über seinen eigenen Schatten springen.
    C2|das Kind mit dem Bade ausschütten|Kurunun yanında yaşı da yakmak|throw the baby out with the bathwater|mit dem Schlechten auch das Gute beseitigen|Bei der Reform sollten wir nicht das Kind mit dem Bade ausschütten.
    C2|etwas in den Wind schlagen|Bir uyarıyı/tavsiyeyi kulak arkası etmek|disregard advice|einen guten Rat missachten|Er hat alle Warnungen in den Wind geschlagen.
    C1|jemandem die Stirn bieten|Birine cesurca karşı koymak|stand up to someone|jemandem mutig entgegentreten|Es gehört Mut dazu, dem Chef die Stirn zu bieten.
    C2|auf verlorenem Posten stehen|Umutsuz bir durumda / kaybedecek tarafta olmak|fight a losing battle|in einer aussichtslosen Lage kämpfen|Ohne Budget steht das Projekt auf verlorenem Posten.
    A2|Hals- und Beinbruch!|Bol şans!|Break a leg!|Viel Glück beim Auftritt oder bei der Prüfung!|Du spielst heute zum ersten Mal auf der Bühne. Hals- und Beinbruch!
    A2|Es regnet in Strömen.|Bardaktan boşanırcasına yağıyor.|It’s pouring.|Es regnet sehr stark.|Nimm den großen Schirm mit. Es regnet in Strömen.
    B1|Das ist mir Wurst.|Umurumda değil, fark etmez. (günlük)|I couldn’t care less.|Das ist mir völlig egal.|Ob wir Bus oder Bahn fahren, ist mir Wurst.
    B1|Das ist ein Katzensprung.|İki adımlık yol.|It’s a stone’s throw away.|Das ist ganz in der Nähe.|Vom Bahnhof zu uns? Das ist ein Katzensprung!
    B2|die Katze im Sack kaufen|görmeden, incelemeden satın almak|buy a pig in a poke|etwas kaufen, ohne es vorher zu prüfen|Ohne Probefahrt kaufe ich die Katze im Sack.
    B2|jemandem einen Bären aufbinden|birini uydurma bir hikâyeye inandırmak|spin someone a yarn|jemandem eine erfundene Geschichte als Wahrheit erzählen|Ein Pinguin im Stadtpark? Du willst mir doch einen Bären aufbinden!
    B2|Da liegt der Hund begraben.|İşte asıl sorun bu.|That’s the crux of the matter.|Darin liegt das eigentliche Problem.|Es gibt genug Plätze, aber keine Lehrkräfte. Da liegt der Hund begraben.
    B2|ins Gras beißen|ölmek (argo)|kick the bucket|sterben (derb)|Im Krimi beißt der Bösewicht schon im ersten Kapitel ins Gras.
    C1|ein Tropfen auf den heißen Stein|ihtiyacın yanında devede kulak kalmak|a drop in the ocean|eine völlig unzureichende Hilfe|Bei diesen Mietpreisen ist der Zuschuss nur ein Tropfen auf den heißen Stein.
    C1|jemandem auf den Zahn fühlen|birini sıkı sorularla sınamak|grill someone|jemanden durch gezielte Fragen prüfen|Im Vorstellungsgespräch fühlte mir die Chefin fachlich auf den Zahn.
    C1|jemanden über den Tisch ziehen|birini kazıklamak|rip someone off|jemanden bei einem Geschäft übervorteilen|Erst beim Preisvergleich merkte ich, dass mich der Händler über den Tisch gezogen hatte.
    C1|das Blaue vom Himmel versprechen|tutamayacağı büyük vaatlerde bulunmak|promise the moon|völlig unrealistische Zusagen machen|Die Firma versprach uns das Blaue vom Himmel und lieferte nichts.
    C1|jemandem ein Dorn im Auge sein|birinin gözüne batmak, onu sürekli rahatsız etmek|be a thorn in someone’s side|jemanden dauerhaft stören|Der nächtliche Lieferverkehr ist den Anwohnern ein Dorn im Auge.
    C2|Das geht auf keine Kuhhaut!|Bu kadarı da fazla!|That’s beyond the pale!|Das ist nicht mehr hinnehmbar.|Was sich die Verwaltung diesmal geleistet hat, geht auf keine Kuhhaut!
    C2|die Flinte ins Korn werfen|pes etmek, vazgeçmek|throw in the towel|resigniert aufgeben|Wegen einer einzigen Absage solltest du nicht gleich die Flinte ins Korn werfen.
    C2|einen Narren an jemandem gefressen haben|birine çok düşkün olmak|have a soft spot for someone|jemanden außerordentlich gern haben|Meine Tante hat an ihrem jüngsten Neffen einen Narren gefressen.
    C2|wie die Made im Speck leben|bolluk ve rahatlık içinde yaşamak|live the life of Riley|im Überfluss und ohne Sorgen leben|Während die Belegschaft sparte, lebte der Vorstand wie die Made im Speck.
    C2|das Zeitliche segnen|hayata veda etmek (örtülü veya ironik)|depart this life|sterben (verhüllend oder ironisch)|Mein alter Drucker hat gestern endgültig das Zeitliche gesegnet.
    C2|jemandem die Stange halten|zor zamanda birinin arkasında durmak|stand by someone|jemandem trotz Widerständen treu bleiben|Selbst als die Kritik lauter wurde, hielt das Team seiner Trainerin die Stange.
    """

  private static let pairs = """
    A1|anfangen|başlamak|begin|beginnen|Fangen wir an? Der Kurs beginnt um acht.|beginnen klingt etwas formeller
    A1|anschauen|bakmak / incelemek|look at|ansehen|Schau dir das Foto an. Wir sehen uns den Film an.|anschauen und ansehen sind hier austauschbar
    A1|arbeiten|çalışmak|work|tätig sein|Ich arbeite hier. Sie ist als Ärztin tätig.|tätig sein beschreibt oft den Beruf
    A1|bedeuten|anlamına gelmek|mean|heißen|Was bedeutet das? Was heißt das auf Deutsch?|heißen kann auch einen Namen nennen
    A1|bekommen|almak|get|erhalten|Ich bekomme Post. Sie erhalten eine Bestätigung.|erhalten klingt formeller
    A1|benutzen|kullanmak|use|verwenden|Darf ich dein Handy benutzen? Wir verwenden dafür eine App.|verwenden betont den Zweck
    A1|brauchen|ihtiyaç duymak|need|benötigen|Ich brauche Hilfe. Sie benötigen einen Ausweis.|benötigen klingt formeller
    A1|machen|yapmak|do|tun|Was machst du? Was kann ich für dich tun?|eine Aufgabe machen, jemandem einen Gefallen tun
    A1|öffnen|açmak|open|aufmachen|Die Bank öffnet um neun. Mach bitte die Tür auf.|aufmachen ist alltäglicher
    A1|reden|konuşmak|talk|sprechen|Wir reden über Musik. Sie spricht mit dem Arzt.|über etwas reden, eine Sprache sprechen
    A1|schicken|göndermek|send|senden|Schick mir ein Foto. Bitte senden Sie das Formular.|senden wirkt oft formeller
    A1|schließen|kapatmak|close|zumachen|Das Café schließt früh. Mach das Fenster zu.|zumachen klingt alltäglicher
    A1|das Auto|araba|car|der Wagen|Mein Auto ist neu. Der rote Wagen gehört Tom.|Wagen kann auch einen Zugteil meinen
    A1|der Beginn|başlangıç|beginning|der Anfang|Zu Beginn begrüßen wir alle. Am Anfang war ich nervös.|Beginn klingt formeller
    A1|das Essen|yemek|meal|die Mahlzeit|Das Essen ist fertig. Frühstück ist eine Mahlzeit.|Mahlzeit bezeichnet ein einzelnes Essen
    A1|das Fest|bayram / kutlama|celebration|die Feier|Die Stadt plant ein Fest. Wir gehen zur Feier.|eine Feier hat oft einen konkreten Anlass
    A1|das Geschäft|dükkân|shop|der Laden|Das Geschäft verkauft Schuhe. Der Laden ist klein.|Geschäft kann auch einen Handel bezeichnen
    A1|die Hilfe|yardım|help|die Unterstützung|Hilfe, ich falle! Danke für deine Unterstützung beim Lernen.|Unterstützung kann länger dauern
    A1|die Prüfung|sınav / inceleme|test|der Test|Ich bestehe die Prüfung. Morgen schreiben wir einen kurzen Test.|ein Test kann kürzer und informeller sein
    A1|der Raum|oda|room|das Zimmer|Hier ist Raum für Ideen. Das Zimmer hat zwei Betten.|Raum kann abstrakt sein
    A1|billig|uygun fiyatlı|inexpensive|günstig|Das wirkt billig. Der Preis ist günstig.|billig kann abwertend klingen
    A1|einfach|basit / kolay|simple|simpel|Die Aufgabe ist einfach. Die Lösung ist ganz simpel.|simpel kann abwertend klingen
    A1|glücklich|mutlu|happy|froh|Ich bin glücklich mit dir. Ich bin froh, dass du da bist.|froh drückt oft Erleichterung aus
    A1|gut|çok iyi|great|prima|Der Film ist gut. Prima, das klappt!|prima ist ein begeistertes Lob
    A1|kaputt|bozuk / kırık|broken|defekt|Mein Rad ist kaputt. Der Aufzug ist defekt.|defekt ist technisch und sachlich
    A1|klug|zeki|clever|schlau|Das war eine kluge Entscheidung. Der Fuchs ist schlau.|schlau kann auch geschickt oder listig bedeuten
    A1|schnell|hızlı|fast|rasch|Der Zug ist schnell. Bitte antworte rasch.|rasch klingt etwas gehobener
    A1|schön|güzel|pretty|hübsch|Die Reise war schön. Das Kleid ist hübsch.|hübsch beschreibt oft das Aussehen
    A1|witzig|komik|funny|lustig|Dein Kommentar ist witzig. Die Party war lustig.|witzig betont Humor, lustig auch gute Laune
    A1|fast|neredeyse|almost|beinahe|Es ist fast acht. Beinahe hätte ich den Bus verpasst.|beinahe betont hier ein knapp vermiedenes Ereignis
    A1|nie|asla|never|niemals|Ich trinke nie Kaffee. Das mache ich niemals!|niemals verstärkt die Verneinung
    A1|oft|sık sık|often|häufig|Ich lese oft. Hier regnet es häufig.|häufig klingt sachlicher
    A2|ankommen|varmak|arrive|eintreffen|Wann kommst du an? Der Zug trifft um acht ein.|eintreffen klingt formeller
    A2|antworten|cevap vermek|answer|erwidern|Sie antwortet auf die Frage. „Nein“, erwidert er.|erwidern reagiert direkt auf eine Aussage
    A2|aufpassen|dikkat etmek / göz kulak olmak|pay attention|achtgeben|Pass auf das Kind auf. Gib auf der Treppe acht!|auf jemanden aufpassen, auf etwas achtgeben
    A2|auswählen|seçmek|choose|aussuchen|Wählen Sie eine Datei aus. Such dir ein Buch aus.|aussuchen betont die persönliche Wahl
    A2|bestellen|sipariş etmek|order|ordern|Ich bestelle eine Pizza. Die Firma ordert Material.|ordern hört man oft im Handel
    A2|bezahlen|ödemek|pay a bill|begleichen|Ich bezahle den Kaffee. Sie begleicht die Rechnung.|eine Rechnung begleichen, aber einen Kaffee bezahlen
    A2|danken|teşekkür etmek|thank|sich bedanken|Ich danke dir. Ich bedanke mich bei dir.|jemandem danken, sich bei jemandem bedanken
    A2|erklären|açıklamak|explain|erläutern|Er erklärt das Spiel. Die Ärztin erläutert den Befund.|erläutern erklärt etwas genauer
    A2|erzählen|anlatmak|tell|berichten|Opa erzählt eine Geschichte. Die Zeitung berichtet vom Unfall.|berichten klingt sachlicher
    A2|finden|bulmak|find|entdecken|Ich finde meinen Schlüssel. Wir entdecken eine neue Insel.|entdecken betont etwas Neues
    A2|fragen|bilgi sormak|ask|sich erkundigen|Ich frage den Fahrer. Ich erkundige mich nach dem Preis.|jemanden fragen, sich nach etwas erkundigen
    A2|helfen|yardım etmek|help|unterstützen|Ich helfe dir. Ich unterstütze dich.|helfen mit Dativ, unterstützen mit Akkusativ
    A2|kaufen|satın almak|buy|erwerben|Ich kaufe Brot. Sie erwirbt ein Grundstück.|erwerben klingt formeller
    A2|ordnen|düzenlemek|sort|sortieren|Ich ordne meine Gedanken. Ich sortiere Briefe nach Datum.|sortieren folgt einem Kriterium
    A2|prüfen|kontrol etmek|check|kontrollieren|Wir prüfen den Antrag. Sie kontrolliert die Tickets.|kontrollieren prüft oft die Einhaltung einer Regel
    A2|die Angst|korku / endişe|fear|die Furcht|Ich habe Angst im Dunkeln. Aus Furcht vor Strafe schweigt er.|Furcht klingt gehobener
    A2|die Chance|şans / fırsat|opportunity|die Gelegenheit|Wir haben eine Chance zu gewinnen. Ich nutze die Gelegenheit zum Üben.|Chance betont die Erfolgsaussicht
    A2|das Ende|son|end|der Abschluss|Am Ende regnet es. Zum Abschluss singen alle.|Abschluss betont das Vollenden
    A2|das Ergebnis|sonuç|result|das Resultat|Das Ergebnis ist gut. Das Resultat der Messung liegt vor.|Resultat klingt sachlicher
    A2|das Gespräch|sohbet / görüşme|conversation|die Unterhaltung|Wir führen ein ernstes Gespräch. Es war eine nette Unterhaltung.|Unterhaltung klingt oft geselliger
    A2|die Idee|fikir|idea|der Einfall|Ich habe eine Idee. Plötzlich kommt mir ein Einfall.|ein Einfall kommt spontan
    A2|der Lärm|gürültü|noise|der Krach|Der Lärm stört mich. Mach keinen Krach!|Krach ist umgangssprachlich
    A2|die Mitte|orta / merkez|center|das Zentrum|Er steht in der Mitte. Wir wohnen im Zentrum.|Zentrum kann auch ein wichtiger Ort sein
    A2|der Moment|an|moment|der Augenblick|Einen Moment, bitte! Im selben Augenblick klingelt es.|Augenblick betont die Kürze
    A2|das Problem|sorun|problem|die Schwierigkeit|Das Problem ist gelöst. Ich habe Schwierigkeiten beim Lesen.|eine Schwierigkeit ist oft ein einzelnes Hindernis
    A2|die Ruhe|sessizlik / huzur|quiet|die Stille|Ich brauche Ruhe. Im Wald herrscht Stille.|Stille bedeutet vor allem fehlende Geräusche
    A2|beliebt|popüler|popular|populär|Er ist bei allen beliebt. Die Band ist weltweit populär.|populär betont die breite Bekanntheit und Beliebtheit
    A2|dunkel|karanlık|dark|finster|Es wird dunkel. Im Keller ist es stockfinster.|finster ist stärker und kann bedrohlich wirken
    A2|früh|erken|early|zeitig|Ich stehe früh auf. Wir müssen zeitig los.|zeitig betont oft, dass genug Zeit bleibt
    A2|gefährlich|tehlikeli|risky|riskant|Die Straße ist gefährlich. Überholen wäre riskant.|riskant betont das eingegangene Risiko
    A2|genau|tam / titiz|exact|exakt|Hör genau zu. Das sind exakt zehn Euro.|exakt betont Präzision
    A2|langweilig|sıkıcı|boring|öde|Der Film war langweilig. Die Party war echt öde.|öde ist hier umgangssprachlich und stärker
    A2|normal|normal|normal|üblich|Das ist normal. Hier ist Trinkgeld üblich.|üblich beschreibt eine Gewohnheit
    A2|nützlich|faydalı|useful|hilfreich|Ein Messer ist nützlich. Dein Rat war hilfreich.|hilfreich erleichtert eine bestimmte Aufgabe
    A2|stark|güçlü|strong|kräftig|Der Kaffee ist stark. Er hat kräftige Arme.|kräftig betont oft körperliche Stärke
    A2|wunderbar|harika|wonderful|großartig|Das duftet wunderbar. Du hast großartig gespielt!|großartig ist ein starkes Lob
    A2|aber|ama|but|jedoch|Es regnet, aber wir gehen. Es regnet, wir gehen jedoch trotzdem.|aber steht vor dem Satz, jedoch kann im Satz stehen
    A2|auch|de / da, aynı şekilde|also|ebenfalls|Ich komme auch. Meine Schwester kommt ebenfalls.|ebenfalls klingt formeller
    A2|bald|yakında|soon|demnächst|Bis bald! Der Film läuft demnächst im Kino.|demnächst meint die nahe Zukunft
    A2|deshalb|bu yüzden|therefore|daher|Ich friere, deshalb gehe ich rein. Es schneit, daher fällt der Kurs aus.|beide leiten eine Folge ein
    A2|jetzt|şimdi|now|nun|Komm jetzt! Nun folgt die nächste Übung.|nun markiert oft einen neuen Abschnitt
    A2|manchmal|bazen|sometimes|gelegentlich|Manchmal bin ich müde. Ich fahre gelegentlich Rad.|gelegentlich klingt etwas formeller
    A2|ungefähr|yaklaşık|approximately|etwa|Es sind ungefähr zehn Meter. Das dauert etwa eine Stunde.|beide geben eine Schätzung an
    A2|vielleicht|belki|perhaps|möglicherweise|Vielleicht kommt er. Möglicherweise fällt der Zug aus.|möglicherweise klingt formeller
    B1|ablehnen|reddetmek|reject|zurückweisen|Sie lehnt das Angebot ab. Er weist den Vorwurf zurück.|zurückweisen ist oft entschiedener
    B1|ändern|değiştirmek|change|verändern|Ich ändere meine Adresse. Die Reise verändert mich.|verändern betont den Wandel
    B1|angreifen|saldırmak / itiraz etmek|attack|attackieren|Der Hund greift an. Die Gegner attackieren den Spieler.|attackieren wirkt oft heftiger
    B1|ausbauen|genişletmek / geliştirmek|expand|erweitern|Wir bauen das Netz aus. Wir erweitern unser Angebot.|ausbauen entwickelt Bestehendes weiter
    B1|ausdrücken|ifade etmek|express|formulieren|Sie drückt Freude aus. Er formuliert eine Frage.|formulieren bezieht sich auf Worte
    B1|aushalten|dayanmak / katlanmak|endure|ertragen|Ich halte den Lärm aus. Sie erträgt die Schmerzen.|ertragen betont eine Belastung
    B1|bauen|inşa etmek|build|errichten|Wir bauen ein Haus. Die Stadt errichtet ein Denkmal.|errichten klingt formell und bezieht sich oft auf Bauwerke
    B1|beachten|dikkate almak / uymak|take into account|berücksichtigen|Beachte das Schild. Wir berücksichtigen deine Wünsche.|berücksichtigen heißt in eine Entscheidung einbeziehen
    B1|beenden|bitirmek|finish|abschließen|Ich beende den Anruf. Sie schließt die Ausbildung ab.|abschließen betont ein erreichtes Ziel
    B1|behalten|saklamak / korumak|keep|aufbewahren|Du darfst das Buch behalten. Bewahre die Quittung auf.|aufbewahren heißt sicher verwahren
    B1|berichten|aktarmak / rapor etmek|report|schildern|Er berichtet vom Spiel. Sie schildert den Ablauf genau.|schildern beschreibt anschaulich
    B1|beschließen|kararlaştırmak|decide|entscheiden|Der Rat beschließt den Bau. Wir entscheiden uns für den Zug.|etwas beschließen, sich für etwas entscheiden
    B1|besitzen|sahip olmak|possess|verfügen über|Er besitzt ein Haus. Das Haus verfügt über einen Garten.|über etwas verfügen betont die Verfügbarkeit
    B1|betrügen|aldatmak / dolandırmak|deceive|täuschen|Er betrügt mich um Geld. Der erste Eindruck täuscht.|täuschen kann auch ohne Absicht geschehen
    B1|einrichten|mobilya ile döşemek|furnish|möblieren|Ich richte mein Büro ein. Sie möblieren die Wohnung.|möblieren betrifft nur die Möbel
    B1|empfehlen|tavsiye etmek|recommend|raten|Ich empfehle den Kurs. Ich rate dir zu einer Pause.|etwas empfehlen, zu etwas raten
    B1|entfernen|kaldırmak / silmek|remove|beseitigen|Entferne das Etikett. Wir beseitigen den Schaden.|beseitigen betont das vollständige Entfernen
    B1|entstehen|oluşmak|arise|sich bilden|Hier entsteht ein Park. Am Himmel bilden sich Wolken.|sich bilden betont die Entwicklung einer Form
    B1|erhöhen|artırmak|increase|steigern|Der Laden erhöht die Preise. Wir steigern die Leistung.|steigern betont eine Zunahme von Leistung oder Intensität
    B1|erlauben|izin vermek|permit|gestatten|Mama erlaubt es mir. Gestatten Sie eine Frage?|gestatten klingt höflicher
    B1|fliehen|kaçmak|flee|flüchten|Sie fliehen vor dem Feuer. Er flüchtet ins Freie.|flüchten betont oft eine schnelle Reaktion
    B1|führen|yönetmek / yönlendirmek|lead|leiten|Sie führt die Gruppe. Er leitet die Sitzung.|leiten betont die Verantwortung
    B1|gelingen|başarılı olmak|succeed|klappen (ugs.)|Der Kuchen gelingt mir. Morgen klappt es bestimmt!|klappen ist umgangssprachlich
    B1|hassen|nefret etmek|hate|verabscheuen|Ich hasse Staus. Sie verabscheut Gewalt.|verabscheuen drückt starke Abneigung aus
    B1|informieren|bilgilendirmek|inform|benachrichtigen|Wir informieren Sie über Preise. Bitte benachrichtigen Sie mich sofort.|benachrichtigen betrifft oft ein konkretes Ereignis
    B1|lösen|çözmek|solve|beheben|Sie löst ein Rätsel. Wir beheben den Fehler.|ein Rätsel lösen, eine Störung beheben
    B1|schaffen|başarmak / üretmek|manage|bewältigen|Ich schaffe das! Wir bewältigen die Krise.|bewältigen betont eine schwierige Aufgabe
    B1|die Absicht|niyet / amaç|intention|das Vorhaben|Das war keine Absicht. Unser Vorhaben braucht Zeit.|Vorhaben bezeichnet einen konkreten Plan
    B1|die Änderung|değişiklik|change|die Veränderung|Eine Änderung am Vertrag reicht. Die Veränderung der Stadt ist sichtbar.|Änderung ist oft gezielt, Veränderung kann allmählich sein
    B1|die Antwort|cevap|answer|die Erwiderung|Ich warte auf eine Antwort. Seine Erwiderung kam sofort.|Erwiderung reagiert oft auf Kritik
    B1|die Arbeit|iş|work|die Tätigkeit|Die Arbeit beginnt früh. Die Tätigkeit erfordert Geduld.|Tätigkeit bezeichnet eine bestimmte Beschäftigung
    B1|der Aufbau|yapı / kuruluş|structure|die Struktur|Der Aufbau des Zelts dauert lange. Der Text hat eine klare Struktur.|Aufbau kann auch den Vorgang meinen
    B1|die Ausrede|bahane|excuse|der Vorwand|Die Ausrede glaube ich nicht. Unter einem Vorwand ging er.|ein Vorwand verdeckt den eigentlichen Grund
    B1|das Einkommen|kazanç|earnings|der Verdienst|Zum Einkommen zählt auch Miete. Mein Verdienst hängt von den Stunden ab.|Verdienst stammt aus Arbeit
    B1|die Erholung|dinlenme|relaxation|die Entspannung|Nach der Krankheit brauche ich Erholung. Musik bringt Entspannung.|Erholung gibt Kraft zurück
    B1|die Erklärung|açıklama|explanation|die Erläuterung|Ich brauche eine Erklärung. Die Erläuterung im Anhang hilft.|Erläuterung führt Details aus
    B1|die Erlaubnis|izin|permission|die Genehmigung|Hast du die Erlaubnis deiner Eltern? Für den Bau fehlt die Genehmigung.|Genehmigung ist meist amtlich
    B1|das Gefühl|duygu|feeling|die Empfindung|Ich habe ein gutes Gefühl. Wärme ist eine angenehme Empfindung.|Empfindung kann rein körperlich sein
    B1|der Grund|neden|reason|die Ursache|Was ist dein Grund? Die Ursache des Brandes ist unklar.|Grund kann ein Motiv sein, Ursache beschreibt einen Zusammenhang
    B1|die Hoffnung|umut|hope|die Zuversicht|Ich habe noch Hoffnung. Sie blickt mit Zuversicht nach vorn.|Zuversicht ist stärker als Hoffnung
    B1|die Kraft|güç|strength|die Stärke|Mir fehlt die Kraft zum Heben. Geduld ist meine Stärke.|Stärke kann eine gute Eigenschaft sein
    B1|die Lage|durum / konum|situation|die Situation|Die Lage am Fluss ist ideal. Die Situation ist ernst.|Lage kann auch einen Ort meinen
    B1|die Meinung|görüş|opinion|die Ansicht|Das ist meine Meinung. Meiner Ansicht nach stimmt das.|Ansicht klingt etwas formeller
    B1|die Pause|mola|break|die Unterbrechung|Wir machen eine Pause. Der Stromausfall führt zu einer Unterbrechung.|eine Unterbrechung kann ungeplant sein
    B1|die Regel|kural|rule|die Vorschrift|Jedes Spiel hat Regeln. Im Labor gelten strenge Vorschriften.|eine Vorschrift ist verbindlich
    B1|die Sache|mesele|matter|die Angelegenheit|Das ist meine Sache. Es ist eine private Angelegenheit.|Angelegenheit klingt formeller
    B1|der Sinn|anlam / amaç|meaning|die Bedeutung|Ich sehe darin keinen Sinn. Was ist die Bedeutung des Wortes?|Sinn kann auch Zweck bedeuten
    B1|der Streit|kavga / tartışma|dispute|der Konflikt|Wir hatten Streit. Der Konflikt dauert seit Jahren.|Konflikt kann länger andauern
    B1|der Unterschied|fark|difference|die Differenz|Ich sehe keinen Unterschied. Die Differenz beträgt fünf Euro.|Differenz bezeichnet oft einen Zahlenabstand
    B1|das Zeichen|işaret|symbol|das Symbol|Gib mir ein Zeichen. Die Taube ist ein Symbol für Frieden.|ein Symbol steht für etwas anderes
    B1|ähnlich|benzer|similar|vergleichbar|Die Bilder sind ähnlich. Die Preise sind kaum vergleichbar.|vergleichbar bedeutet nicht unbedingt ähnlich
    B1|aufmerksam|dikkatli / nazik|attentive|achtsam|Hör aufmerksam zu. Geh achtsam mit dir um.|achtsam betont bewusste Wahrnehmung
    B1|falsch|yanlış|incorrect|fehlerhaft|Die Antwort ist falsch. Der Bericht ist fehlerhaft.|fehlerhaft bedeutet mit Fehlern
    B1|fremd|yabancı|unfamiliar|unbekannt|Ich fühle mich fremd. Der Name ist mir unbekannt.|fremd kann auch ungewohnt bedeuten
    B1|gleich|aynı / eşit|identical|identisch|Wir haben das gleiche Ziel. Die Kopien sind identisch.|identisch schließt Unterschiede aus
    B1|klar|net / açık|clear|eindeutig|Ist alles klar? Das Ergebnis ist eindeutig.|eindeutig lässt nur eine Deutung zu
    B1|modern|modern|modern|zeitgemäß|Das Haus ist modern. Die Regel ist nicht mehr zeitgemäß.|zeitgemäß passt zur heutigen Zeit
    B1|notwendig|gerekli|necessary|erforderlich|Eine Pause ist notwendig. Eine Anmeldung ist erforderlich.|erforderlich klingt formeller
    B1|reich|zengin|wealthy|wohlhabend|Er ist reich an Erfahrung. Die Familie ist wohlhabend.|wohlhabend bezeichnet finanziellen Reichtum
    B1|teuer|pahalı|expensive|kostspielig|Das Essen ist teuer. Der Umbau ist kostspielig.|kostspielig betont hohe Gesamtkosten
    B1|bevor|-den önce|before|ehe|Ruf an, bevor du gehst. Sag Bescheid, ehe du gehst.|ehe klingt gehobener
    B1|ganz|tamamen|completely|völlig|Ich bin ganz ruhig. Ich bin völlig erschöpft.|ganz kann auch ziemlich bedeuten
    B1|immer|her zaman|always|stets|Sie hilft immer. Er ist stets pünktlich.|stets ist formeller
    B1|natürlich|elbette|of course|selbstverständlich|Natürlich helfe ich! Das ist für mich selbstverständlich.|selbstverständlich betont das Erwartbare
    B1|trotzdem|buna rağmen|nevertheless|dennoch|Es regnet, trotzdem komme ich. Es ist spät, dennoch arbeiten wir.|dennoch ist schriftsprachlicher
    B2|abbauen|azaltmak|reduce|reduzieren|Wir bauen Stress ab. Wir reduzieren die Kosten.|abbauen betont den schrittweisen Rückgang
    B2|abschaffen|yürürlükten kaldırmak|abolish|aufheben|Die Stadt schafft die Gebühr ab. Das Gericht hebt das Verbot auf.|ein System abschaffen, einen Beschluss aufheben
    B2|anerkennen|takdir/kabul etmek|acknowledge|würdigen|Wir erkennen den Abschluss an. Die Jury würdigt ihre Leistung.|würdigen betont die Wertschätzung
    B2|auslösen|tetiklemek|trigger|hervorrufen|Der Rauch löst Alarm aus. Der Film ruft Gefühle hervor.|hervorrufen beschreibt eine Wirkung
    B2|befehlen|emretmek|order|anordnen|Der Offizier befiehlt den Rückzug. Die Ärztin ordnet Bettruhe an.|anordnen klingt amtlich oder fachlich
    B2|befolgen|uymak|comply with|einhalten|Befolge den Rat. Halte die Frist ein.|einen Rat befolgen, eine Vorgabe einhalten
    B2|befürworten|desteklemek / onaylamak|support|unterstützen|Ich befürworte den Plan. Ich unterstütze das Team finanziell.|unterstützen kann aktive Hilfe bedeuten
    B2|begrenzen|sınırlamak|restrict|einschränken|Wir begrenzen die Zahl auf zehn. Die Baustelle schränkt den Verkehr ein.|einschränken reduziert Möglichkeiten
    B2|belohnen|ödüllendirmek|reward|honorieren|Sie belohnt das Kind. Die Firma honoriert seinen Einsatz.|honorieren kann auch Bezahlung meinen
    B2|beruhigen|sakinleştirmek|calm|besänftigen|Die Musik beruhigt mich. Sie besänftigt den wütenden Gast.|besänftigen richtet sich gegen Ärger
    B2|bestätigen|onaylamak / doğrulamak|confirm|bekräftigen|Ich bestätige den Termin. Er bekräftigt seine Forderung.|bekräftigen betont eine Aussage erneut
    B2|betonen|vurgulamak|emphasize|hervorheben|Sie betont die Dringlichkeit. Er hebt die Vorteile hervor.|hervorheben stellt etwas in den Vordergrund
    B2|bewältigen|üstesinden gelmek|master|meistern|Wir bewältigen den Alltag. Sie meistert die Prüfung mit Bravour.|meistern betont den Erfolg
    B2|beweisen|kanıtlamak|prove|belegen|Er beweist seine Unschuld. Zahlen belegen den Trend.|belegen stützt eine Aussage mit Beweisen
    B2|durchführen|uygulamak / yürütmek|implement|umsetzen|Wir führen eine Umfrage durch. Wir setzen die Idee um.|eine Maßnahme durchführen, einen Plan umsetzen
    B2|erkennen|tanımak / kavramak|identify|identifizieren|Ich erkenne die Stimme. Die Polizei identifiziert den Fahrer.|identifizieren bestimmt die Identität
    B2|erreichen|ulaşmak / başarmak|achieve|erzielen|Sie erreicht das Ziel. Er erzielt einen Rekord.|ein Ziel erreichen, ein Ergebnis erzielen
    B2|ersetzen|değiştirmek / ikame etmek|replace|austauschen|Milch ersetzt hier Sahne. Wir tauschen die Batterie aus.|austauschen kann auch wechselseitig sein
    B2|erwarten|beklemek|expect|rechnen mit|Ich erwarte Regen. Ich rechne mit Regen.|etwas erwarten, mit etwas rechnen
    B2|feiern|kutlamak|celebrate|zelebrieren|Wir feiern Geburtstag. Sie zelebrieren das Ritual.|zelebrieren betont ein feierliches Ritual
    B2|fördern|desteklemek / teşvik etmek|promote|begünstigen|Der Staat fördert Bildung. Wärme begünstigt das Wachstum.|begünstigen schafft gute Bedingungen
    B2|gewinnen|kazanmak|win|erringen|Wir gewinnen das Spiel. Sie erringt einen historischen Sieg.|erringen betont die Anstrengung
    B2|kritisieren|eleştirmek|criticize|bemängeln|Er kritisiert die Reform. Sie bemängelt den fehlenden Schutz.|bemängeln nennt einen bestimmten Fehler
    B2|verlieren|kaybetmek|lose|einbüßen|Ich verliere den Schlüssel. Die Partei büßt Stimmen ein.|einbüßen bedeutet einen Nachteil erleiden
    B2|die Auswirkung|etki / sonuç|impact|die Folge|Die Auswirkungen sind spürbar. Eine Folge ist Zeitverlust.|Auswirkung betont den Einfluss
    B2|die Bemerkung|yorum / not|comment|der Kommentar|Er macht eine kurze Bemerkung. Sie schreibt einen Kommentar.|Kommentar enthält oft eine Bewertung
    B2|die Beziehung|ilişki|relationship|das Verhältnis|Wir führen eine Beziehung. Mein Verhältnis zum Chef ist gut.|Verhältnis beschreibt auch die Art der Beziehung
    B2|die Einnahmen|satış geliri|revenue|der Erlös|Die Einnahmen decken die Kosten. Der Erlös aus dem Verkauf wird gespendet.|Erlös stammt oft aus einem Verkauf
    B2|der Gewinn|kâr / kazanç|profit|der Profit|Der Gewinn steigt. Die Firma macht Profit.|Profit betont finanziellen Gewinn
    B2|die Haltung|tutum / duruş|attitude|die Einstellung|Seine Haltung zur Reform ist klar. Ihre Einstellung zur Arbeit hat sich geändert.|Einstellung betont die innere Sichtweise
    B2|das Hindernis|engel|obstacle|die Hürde|Der Baum ist ein Hindernis. Die Prüfung ist die letzte Hürde.|Hürde betont die Herausforderung
    B2|der Kauf|satın alma|purchase|der Erwerb|Beim Kauf gibt es Rabatt. Der Erwerb von Eigentum kostet Geld.|Erwerb ist formeller
    B2|die Kenntnis|bilgi|knowledge|das Wissen|Ich habe Kenntnis vom Vorfall. Wissen wächst durch Übung.|Kenntnis betrifft oft eine konkrete Tatsache
    B2|die Lüge|yalan|lie|die Unwahrheit|Das ist eine Lüge! Er sagte die Unwahrheit.|Unwahrheit klingt weniger direkt
    B2|der Mangel|eksiklik / kıtlık|shortage|das Defizit|Es herrscht ein Mangel an Personal. Der Haushalt weist ein Defizit auf.|Defizit bezeichnet oft einen messbaren Fehlbetrag
    B2|die Methode|yöntem|method|das Verfahren|Wir testen eine Lernmethode. Das Verfahren ist patentiert.|Verfahren betont festgelegte Schritte
    B2|die Mühe|zahmet / çaba|effort|der Aufwand|Ich gebe mir Mühe. Der technische Aufwand ist hoch.|Aufwand umfasst auch Zeit und Geld
    B2|der Mut|cesaret|courage|die Tapferkeit|Ich fasse Mut. Sie zeigt Tapferkeit in Gefahr.|Tapferkeit zeigt sich bei Gefahr
    B2|der Nutzen|fayda|benefit|der Vorteil|Welchen Nutzen hat das? Ein Vorteil ist der Preis.|Vorteil betont oft einen Vergleich
    B2|die Rede|konuşma|speech|die Ansprache|Sie hält eine lange Rede. Er begrüßt uns mit einer Ansprache.|eine Ansprache richtet sich direkt an ein Publikum
    B2|der Ruf|itibar|reputation|das Ansehen|Die Schule hat einen guten Ruf. Sie genießt hohes Ansehen.|Ansehen betont gesellschaftliche Achtung
    B2|die Sorge|kaygı|worry|der Kummer|Ich mache mir Sorgen um dich. Der Verlust bereitet mir Kummer.|Kummer bezeichnet seelischen Schmerz
    B2|die Tat|eylem|act|die Handlung|Die Tat bleibt ungeklärt. Jede Handlung hat Folgen.|Handlung ist neutraler
    B2|der Vorteil|avantaj|advantage|der Vorzug|Der Vorteil liegt auf der Hand. Ruhe ist ein Vorzug dieser Lage.|Vorzug bezeichnet eine positive Eigenschaft
    B2|die Wirkung|etki|effect|der Effekt|Die Wirkung setzt spät ein. Der Effekt ist sofort sichtbar.|Effekt betont das beobachtbare Ergebnis
    B2|echt|gerçek / orijinal|genuine|authentisch|Das ist echtes Gold. Der Dialog wirkt authentisch.|authentisch wirkt glaubwürdig und unverstellt
    B2|erstaunlich|şaşırtıcı|astonishing|verblüffend|Der Erfolg ist erstaunlich. Der Trick ist verblüffend.|verblüffend drückt starke Überraschung aus
    B2|geheim|gizli|confidential|vertraulich|Der Ort ist geheim. Bitte behandle die Daten vertraulich.|vertraulich erlaubt nur begrenzte Weitergabe
    B2|großzügig|cömert|generous|spendabel|Die Wohnung ist großzügig geschnitten. Der Gastgeber ist spendabel.|spendabel bezieht sich auf Geld oder Geschenke
    B2|plötzlich|ani|sudden|abrupt|Plötzlich regnet es. Das Gespräch endet abrupt.|abrupt betont einen harten Übergang
    B2|richtig|doğru|correct|zutreffend|Die Rechnung ist richtig. Die Beschreibung ist zutreffend.|zutreffend bezieht sich auf eine Aussage
    B2|schwach|zayıf|weak|kraftlos|Das Signal ist schwach. Ich fühle mich kraftlos.|kraftlos bedeutet fast ohne Kraft
    B2|selten|nadir|rare|rar|Er kommt selten. Freie Zimmer sind rar.|rar betont die geringe Verfügbarkeit
    B2|traurig|üzgün|sad|betrübt|Ich bin traurig. Die Nachricht hat mich sehr betrübt.|betrübt klingt gehobener
    B2|üblich|alışılmış|customary|gebräuchlich|Das ist hier üblich. Das Wort ist kaum noch gebräuchlich.|gebräuchlich bezieht sich oft auf Wörter
    B2|also|yani / öyleyse|consequently|folglich|Es ist spät, also gehen wir. Die Frist ist abgelaufen, folglich ist der Antrag ungültig.|folglich markiert einen logischen Schluss
    B2|eigentlich|aslında|basically|im Grunde|Eigentlich wollte ich gehen. Im Grunde stimme ich zu.|im Grunde nennt den Kern einer Sache
    B2|leider|maalesef|unfortunately|bedauerlicherweise|Leider fehlt Zeit. Bedauerlicherweise entfällt der Termin.|bedauerlicherweise ist formeller
    B2|nur|sadece|only|lediglich|Ich habe nur fünf Euro. Es fehlt lediglich die Unterschrift.|lediglich klingt sachlicher
    B2|sofort|derhal|immediately|umgehend|Komm sofort! Bitte antworten Sie umgehend.|umgehend klingt geschäftlicher
    C1|anmerken|not düşmek / belirtmek|remark|bemerken|Ich möchte etwas anmerken. Sie bemerkt einen Fehler.|anmerken fügt etwas hinzu, bemerken kann auch wahrnehmen bedeuten
    C1|anpassen|uyarlamak|adapt|angleichen|Wir passen den Kurs an. Wir gleichen die Preise einander an.|angleichen verringert Unterschiede
    C1|beschädigen|hasar vermek|damage|lädieren|Der Sturm beschädigt das Dach. Der Koffer ist leicht lädiert.|lädieren meint oft einen kleineren Schaden
    C1|bitten|rica etmek|request|ersuchen (form.)|Ich bitte um Hilfe. Wir ersuchen Sie um Auskunft.|ersuchen ist amtlich
    C1|bleiben|kalmak|remain|verweilen (geh.)|Bleib noch kurz. Sie verweilen im Garten.|verweilen ist gehoben und zeitlich begrenzt
    C1|essen|yemek|eat|speisen (geh.)|Wir essen zu Hause. Die Gäste speisen im Saal.|speisen ist gehoben
    C1|heilen|iyileştirmek|cure|kurieren|Die Wunde heilt. Er kuriert seine Erkältung aus.|auskurieren heißt vollständig gesund werden
    C1|hören|duymak / dinlemek|hear|vernehmen|Ich höre Musik. Sie vernimmt ein leises Geräusch.|vernehmen klingt gehoben
    C1|der Ärger|öfke / sıkıntı|annoyance|der Verdruss|Ich habe Ärger mit der Bank. Das sorgt für Verdruss.|Verdruss klingt gehobener
    C1|der Inhalt|içerik|content|der Gehalt|Der Inhalt der Tasche ist nass. Der Text hat wenig Gehalt.|Gehalt betont den geistigen Wert
    C1|die Jugend|gençlik|youth|die Adoleszenz|In meiner Jugend las ich viel. Die Adoleszenz ist eine Entwicklungsphase.|Adoleszenz ist ein Fachbegriff für die Entwicklungsphase
    C1|die Kritik|eleştiri|criticism|der Tadel|Die Kritik ist konstruktiv. Er bekommt einen Tadel.|Tadel ist ausdrücklich negativ
    C1|die Qualität|kalite|quality|die Güte|Wir prüfen die Qualität. Das Holz ist von hoher Güte.|Güte klingt hier fachsprachlich
    C1|die Quelle|kaynak|origin|der Ursprung|Die Quelle liegt im Wald. Der Brauch hat seinen Ursprung in Rom.|Ursprung bezeichnet den Anfang
    C1|die Schuld|kusur, suç|blame|das Verschulden|Das ist meine Schuld. Der Unfall geschah ohne mein Verschulden.|Verschulden betont die Verantwortung
    C1|der Start|başlangıç|start|der Auftakt|Der Start verzögert sich. Zum Auftakt spielt ein Orchester.|Auftakt eröffnet oft eine Veranstaltung
    C1|die Stimme|oy|vote|das Votum|Jede Stimme zählt. Das Votum des Rates ist klar.|Votum bezeichnet eine Stimmabgabe oder Entscheidung
    C1|der Tod|ölüm|death|das Ableben|Sein Tod kam plötzlich. Wir trauern um das Ableben des Vorsitzenden.|Ableben ist eine förmliche Umschreibung
    C1|das Verhältnis|oran / ilişki|relationship|die Relation|Das Verhältnis beträgt zwei zu eins. Setze die Kosten in Relation zum Nutzen.|Relation betont den Vergleich
    C1|der Verlust|kayıp|loss|die Einbuße|Der Verlust des Schlüssels ärgert mich. Die Firma meldet finanzielle Einbußen.|Einbuße bezeichnet eine Verringerung
    C1|der Zustand|durum / hâl|condition|die Verfassung|Das Haus ist in gutem Zustand. Sie ist in bester Verfassung.|Verfassung bezieht sich oft auf Menschen
    C1|alt|yaşlı|elderly|betagt|Das Haus ist alt. Unser Nachbar ist hochbetagt.|betagt beschreibt alte Menschen
    C1|dumm|akılsızca|foolish|töricht|Das war eine dumme Idee. Es wäre töricht, jetzt aufzugeben.|töricht kritisiert unkluges Verhalten
    C1|fleißig|çalışkan|diligent|emsig|Sie lernt fleißig. Die Bienen arbeiten emsig.|emsig betont unermüdliche Aktivität
    C1|freundlich|nazik / dostça|kind|liebenswürdig|Er grüßt freundlich. Das ist sehr liebenswürdig von Ihnen.|liebenswürdig betont Herzlichkeit
    C1|langsam|yavaş|slow|gemächlich|Der Rechner ist langsam. Sie spazieren gemächlich am Fluss.|gemächlich wirkt entspannt
    C1|schädlich|zararlı|harmful|abträglich|Rauch ist schädlich. Stress ist der Gesundheit abträglich.|abträglich ist formeller und steht mit Dativ
    C1|obwohl|-mesine rağmen|although|obgleich|Ich gehe, obwohl es regnet. Sie blieb, obgleich es spät war.|obgleich ist schriftsprachlich
    C1|sehr|çok|extremely|äußerst|Es ist sehr kalt. Die Lage ist äußerst ernst.|äußerst verstärkt besonders stark
    C2|die Not|sıkıntı / yoksulluk|distress|die Bedrängnis|In der Not helfen Freunde. Die Frage bringt ihn in Bedrängnis.|Bedrängnis beschreibt eine schwierige Lage unter Druck
    C2|der Schmerz|acı|pain|die Pein|Der Schmerz lässt nach. Das Warten war eine Pein.|Pein ist ein starkes, gehobenes Wort
    C2|die Sprache|dil|language|das Idiom|Ich lerne eine neue Sprache. Er spricht ein regionales Idiom.|Idiom kann eine regionale Sprachform bezeichnen
    C2|der Wunsch|istek|desire|das Begehren|Mein Wunsch geht in Erfüllung. Das Gericht prüft ihr Begehren.|Begehren kann eine förmliche Forderung sein
    C2|kritisch|hassas, tehlikeli|precarious|prekär|Die Lage ist kritisch. Seine finanzielle Situation ist prekär.|prekär betont Unsicherheit
    C2|wild|vahşi / çılgın|untamed|ungezähmt|Hier wachsen wilde Rosen. Sie zeigt ungezähmte Freude.|ungezähmt betont fehlende Grenzen
    C2|damit|-sın diye|so that|auf dass (geh.)|Ich übe, damit es gelingt. Wir verhandeln, auf dass Frieden einkehre.|auf dass klingt feierlich und altertümlich
    C2|angemessen|uygun|appropriate|adäquat|Der Preis ist angemessen. Die Reaktion war der Lage adäquat.|adäquat klingt fachsprachlich
    C2|ausreichend|yeterli|sufficient|hinlänglich|Wir haben ausreichend Zeit. Das Problem ist hinlänglich bekannt.|hinlänglich heißt in genügendem Maß
    C2|beharrlich|ısrarcı|persistent|hartnäckig|Sie verfolgt beharrlich ihr Ziel. Er fragt hartnäckig nach.|hartnäckig kann kritisch gemeint sein
    C2|bevorzugen|tercih etmek|prefer|präferieren|Ich bevorzuge Tee. Die Kommission präferiert Variante B.|präferieren ist formeller
    C2|einheitlich|türdeş|uniform|homogen|Die Regeln sind einheitlich. Die Gruppe ist homogen.|homogen beschreibt eine gleichartige Zusammensetzung
    C2|förderlich|yararlı|beneficial|dienlich|Schlaf ist der Gesundheit förderlich. Der Hinweis ist der Aufklärung dienlich.|dienlich betont den Zweck
    C2|gefährden|tehlikeye atmak|endanger|aufs Spiel setzen|Du gefährdest den Erfolg. Du setzt alles aufs Spiel.|aufs Spiel setzen betont ein bewusstes Risiko
    C2|missachten|görmezden gelmek|disregard|ignorieren|Er missachtet das Verbot. Sie ignoriert die Warnung.|missachten betont den Verstoß gegen eine Regel
    C2|offensichtlich|apaçık|obvious|evident|Der Fehler ist offensichtlich. Der Zusammenhang ist evident.|evident ist fachsprachlich
    C2|verbergen|gizlemek|conceal|verschleiern|Er verbirgt seine Angst. Die Firma verschleiert die Kosten.|verschleiern lenkt gezielt von Tatsachen ab
    C2|die Annahme|varsayım|assumption|die Hypothese|Meine Annahme war falsch. Wir testen eine wissenschaftliche Hypothese.|eine Hypothese lässt sich überprüfen
    C2|die Formulierung|ifade biçimi|wording|die Ausdrucksweise|Diese Formulierung ist unklar. Ihre Ausdrucksweise ist präzise.|Ausdrucksweise bezeichnet den sprachlichen Stil
    C2|zweifeln|kuşku duymak|have doubts|skeptisch sein|Ich zweifle an der Aussage. Ich bin skeptisch gegenüber dem Plan.|an etwas zweifeln, einer Sache gegenüber skeptisch sein
    """
}
