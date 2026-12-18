import Foundation

/// Learning levels are approximate. A near synonym describes one sense of the headword.
enum ExpressionDeck {
  static let expressions = parse(phrases)
  static let synonyms = parse(pairs)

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

  static func cards(for level: Level, idioms: Bool) -> [Card] {
    let source = idioms ? allExpressions : synonyms
    return source.filter { $0.assignedLevel == level }
  }

  private static func parse(_ text: String) -> [Card] {
    text.split(separator: "\n").compactMap { row in
      let p = row.components(separatedBy: "|")
      guard (5...6).contains(p.count), let level = Level(rawValue: p[0]) else { return nil }
      return Card(
        word: p[1], tr: p[2], en: p[3], de: p[4], example: p.count == 6 ? p[5] : "", sentences: [],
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
    A1|anfangen|başlamak|begin|beginnen
    A1|anschauen|bakmak / incelemek|look at|ansehen
    A1|arbeiten|çalışmak|work|tätig sein
    A1|bedeuten|anlamına gelmek|mean|heißen
    A1|bekommen|almak|get|erhalten
    A1|benutzen|kullanmak|use|verwenden
    A1|brauchen|ihtiyaç duymak|need|benötigen
    A1|machen|yapmak|do|tun
    A1|öffnen|açmak|open|aufmachen
    A1|reden|konuşmak|talk|sprechen
    A1|schicken|göndermek|send|senden
    A1|schließen|kapatmak|close|zumachen
    A1|das Auto|araba|car|der Wagen
    A1|der Beginn|başlangıç|beginning|der Anfang
    A1|das Essen|yemek|meal|die Mahlzeit
    A1|das Fest|bayram / kutlama|celebration|die Feier
    A1|das Geschäft|dükkân|shop|der Laden
    A1|die Hilfe|yardım|help|die Unterstützung
    A1|die Prüfung|sınav / inceleme|test|der Test
    A1|der Raum|oda|room|das Zimmer
    A1|billig|uygun fiyatlı|inexpensive|günstig
    A1|einfach|basit / kolay|simple|simpel
    A1|glücklich|mutlu|happy|froh
    A1|gut|çok iyi|great|prima
    A1|kaputt|bozuk / kırık|broken|defekt
    A1|klug|zeki|clever|schlau
    A1|schnell|hızlı|fast|rasch
    A1|schön|güzel|pretty|hübsch
    A1|witzig|komik|funny|lustig
    A1|fast|neredeyse|almost|beinahe
    A1|nie|asla|never|niemals
    A1|oft|sık sık|often|häufig
    A2|ankommen|varmak|arrive|eintreffen
    A2|antworten|cevap vermek|answer|erwidern
    A2|aufpassen|dikkat etmek / göz kulak olmak|pay attention|achtgeben
    A2|auswählen|seçmek|choose|aussuchen
    A2|bestellen|sipariş etmek|order|ordern
    A2|bezahlen|ödemek|pay a bill|begleichen
    A2|danken|teşekkür etmek|thank|sich bedanken
    A2|erklären|açıklamak|explain|erläutern
    A2|erzählen|anlatmak|tell|berichten
    A2|finden|bulmak|find|entdecken
    A2|fragen|bilgi sormak|ask|sich erkundigen
    A2|helfen|yardım etmek|help|unterstützen
    A2|kaufen|satın almak|buy|erwerben
    A2|ordnen|düzenlemek|sort|sortieren
    A2|prüfen|kontrol etmek|check|kontrollieren
    A2|die Angst|korku / endişe|fear|die Furcht
    A2|die Chance|şans / fırsat|opportunity|die Gelegenheit
    A2|das Ende|son|end|der Abschluss
    A2|das Ergebnis|sonuç|result|das Resultat
    A2|das Gespräch|sohbet / görüşme|conversation|die Unterhaltung
    A2|die Idee|fikir|idea|der Einfall
    A2|der Lärm|gürültü|noise|der Krach
    A2|die Mitte|orta / merkez|center|das Zentrum
    A2|der Moment|an|moment|der Augenblick
    A2|das Problem|sorun|problem|die Schwierigkeit
    A2|die Ruhe|sessizlik / huzur|quiet|die Stille
    A2|beliebt|popüler|popular|populär
    A2|dunkel|karanlık|dark|finster
    A2|früh|erken|early|zeitig
    A2|gefährlich|tehlikeli|risky|riskant
    A2|genau|tam / titiz|exact|exakt
    A2|langweilig|sıkıcı|boring|öde
    A2|normal|normal|normal|üblich
    A2|nützlich|faydalı|useful|hilfreich
    A2|stark|güçlü|strong|kräftig
    A2|wunderbar|harika|wonderful|großartig
    A2|aber|ama|but|jedoch
    A2|auch|de / da, aynı şekilde|also|ebenfalls
    A2|bald|yakında|soon|demnächst
    A2|deshalb|bu yüzden|therefore|daher
    A2|jetzt|şimdi|now|nun
    A2|manchmal|bazen|sometimes|gelegentlich
    A2|ungefähr|yaklaşık|approximately|etwa
    A2|vielleicht|belki|perhaps|möglicherweise
    B1|ablehnen|reddetmek|reject|zurückweisen
    B1|ändern|değiştirmek|change|verändern
    B1|angreifen|saldırmak / itiraz etmek|attack|attackieren
    B1|ausbauen|genişletmek / geliştirmek|expand|erweitern
    B1|ausdrücken|ifade etmek|express|formulieren
    B1|aushalten|dayanmak / katlanmak|endure|ertragen
    B1|bauen|inşa etmek|build|errichten
    B1|beachten|dikkate almak / uymak|take into account|berücksichtigen
    B1|beenden|bitirmek|finish|abschließen
    B1|behalten|saklamak / korumak|keep|aufbewahren
    B1|berichten|aktarmak / rapor etmek|report|schildern
    B1|beschließen|kararlaştırmak|decide|entscheiden
    B1|besitzen|sahip olmak|possess|verfügen über
    B1|betrügen|aldatmak / dolandırmak|deceive|täuschen
    B1|einrichten|mobilya ile döşemek|furnish|möblieren
    B1|empfehlen|tavsiye etmek|recommend|raten
    B1|entfernen|kaldırmak / silmek|remove|beseitigen
    B1|entstehen|oluşmak|arise|sich bilden
    B1|erhöhen|artırmak|increase|steigern
    B1|erlauben|izin vermek|permit|gestatten
    B1|fliehen|kaçmak|flee|flüchten
    B1|führen|yönetmek / yönlendirmek|lead|leiten
    B1|gelingen|başarılı olmak|succeed|klappen (ugs.)
    B1|hassen|nefret etmek|hate|verabscheuen
    B1|informieren|bilgilendirmek|inform|benachrichtigen
    B1|lösen|çözmek|solve|beheben
    B1|schaffen|başarmak / üretmek|manage|bewältigen
    B1|die Absicht|niyet / amaç|intention|das Vorhaben
    B1|die Änderung|değişiklik|change|die Veränderung
    B1|die Antwort|cevap|answer|die Erwiderung
    B1|die Arbeit|iş|work|die Tätigkeit
    B1|der Aufbau|yapı / kuruluş|structure|die Struktur
    B1|die Ausrede|bahane|excuse|der Vorwand
    B1|das Einkommen|kazanç|earnings|der Verdienst
    B1|die Erholung|dinlenme|relaxation|die Entspannung
    B1|die Erklärung|açıklama|explanation|die Erläuterung
    B1|die Erlaubnis|izin|permission|die Genehmigung
    B1|das Gefühl|duygu|feeling|die Empfindung
    B1|der Grund|neden|reason|die Ursache
    B1|die Hoffnung|umut|hope|die Zuversicht
    B1|die Kraft|güç|strength|die Stärke
    B1|die Lage|durum / konum|situation|die Situation
    B1|die Meinung|görüş|opinion|die Ansicht
    B1|die Pause|mola|break|die Unterbrechung
    B1|die Regel|kural|rule|die Vorschrift
    B1|die Sache|mesele|matter|die Angelegenheit
    B1|der Sinn|anlam / amaç|meaning|die Bedeutung
    B1|der Streit|kavga / tartışma|dispute|der Konflikt
    B1|der Unterschied|fark|difference|die Differenz
    B1|das Zeichen|işaret|symbol|das Symbol
    B1|ähnlich|benzer|similar|vergleichbar
    B1|aufmerksam|dikkatli / nazik|attentive|achtsam
    B1|falsch|yanlış|incorrect|fehlerhaft
    B1|fremd|yabancı|unfamiliar|unbekannt
    B1|gleich|aynı / eşit|identical|identisch
    B1|klar|net / açık|clear|eindeutig
    B1|modern|modern|modern|zeitgemäß
    B1|notwendig|gerekli|necessary|erforderlich
    B1|reich|zengin|wealthy|wohlhabend
    B1|teuer|pahalı|expensive|kostspielig
    B1|bevor|-den önce|before|ehe
    B1|ganz|tamamen|completely|völlig
    B1|immer|her zaman|always|stets
    B1|natürlich|elbette|of course|selbstverständlich
    B1|trotzdem|buna rağmen|nevertheless|dennoch
    B2|abbauen|azaltmak|reduce|reduzieren
    B2|abschaffen|yürürlükten kaldırmak|abolish|aufheben
    B2|anerkennen|takdir/kabul etmek|acknowledge|würdigen
    B2|auslösen|tetiklemek|trigger|hervorrufen
    B2|befehlen|emretmek|order|anordnen
    B2|befolgen|uymak|comply with|einhalten
    B2|befürworten|desteklemek / onaylamak|support|unterstützen
    B2|begrenzen|sınırlamak|restrict|einschränken
    B2|belohnen|ödüllendirmek|reward|honorieren
    B2|beruhigen|sakinleştirmek|calm|besänftigen
    B2|bestätigen|onaylamak / doğrulamak|confirm|bekräftigen
    B2|betonen|vurgulamak|emphasize|hervorheben
    B2|bewältigen|üstesinden gelmek|master|meistern
    B2|beweisen|kanıtlamak|prove|belegen
    B2|durchführen|uygulamak / yürütmek|implement|umsetzen
    B2|erkennen|tanımak / kavramak|identify|identifizieren
    B2|erreichen|ulaşmak / başarmak|achieve|erzielen
    B2|ersetzen|değiştirmek / ikame etmek|replace|austauschen
    B2|erwarten|beklemek|expect|rechnen mit
    B2|feiern|kutlamak|celebrate|zelebrieren
    B2|fördern|desteklemek / teşvik etmek|promote|begünstigen
    B2|gewinnen|kazanmak|win|erringen
    B2|kritisieren|eleştirmek|criticize|bemängeln
    B2|verlieren|kaybetmek|lose|einbüßen
    B2|die Auswirkung|etki / sonuç|impact|die Folge
    B2|die Bemerkung|yorum / not|comment|der Kommentar
    B2|die Beziehung|ilişki|relationship|das Verhältnis
    B2|die Einnahmen|satış geliri|revenue|der Erlös
    B2|der Gewinn|kâr / kazanç|profit|der Profit
    B2|die Haltung|tutum / duruş|attitude|die Einstellung
    B2|das Hindernis|engel|obstacle|die Hürde
    B2|der Kauf|satın alma|purchase|der Erwerb
    B2|die Kenntnis|bilgi|knowledge|das Wissen
    B2|die Lüge|yalan|lie|die Unwahrheit
    B2|der Mangel|eksiklik / kıtlık|shortage|das Defizit
    B2|die Methode|yöntem|method|das Verfahren
    B2|die Mühe|zahmet / çaba|effort|der Aufwand
    B2|der Mut|cesaret|courage|die Tapferkeit
    B2|der Nutzen|fayda|benefit|der Vorteil
    B2|die Rede|konuşma|speech|die Ansprache
    B2|der Ruf|itibar|reputation|das Ansehen
    B2|die Sorge|kaygı|worry|der Kummer
    B2|die Tat|eylem|act|die Handlung
    B2|der Vorteil|avantaj|advantage|der Vorzug
    B2|die Wirkung|etki|effect|der Effekt
    B2|echt|gerçek / orijinal|genuine|authentisch
    B2|erstaunlich|şaşırtıcı|astonishing|verblüffend
    B2|geheim|gizli|confidential|vertraulich
    B2|großzügig|cömert|generous|spendabel
    B2|plötzlich|ani|sudden|abrupt
    B2|richtig|doğru|correct|zutreffend
    B2|schwach|zayıf|weak|kraftlos
    B2|selten|nadir|rare|rar
    B2|traurig|üzgün|sad|betrübt
    B2|üblich|alışılmış|customary|gebräuchlich
    B2|also|yani / öyleyse|consequently|folglich
    B2|eigentlich|aslında|basically|im Grunde
    B2|leider|maalesef|unfortunately|bedauerlicherweise
    B2|nur|sadece|only|lediglich
    B2|sofort|derhal|immediately|umgehend
    C1|anmerken|not düşmek / belirtmek|remark|bemerken
    C1|anpassen|uyarlamak|adapt|angleichen
    C1|beschädigen|hasar vermek|damage|lädieren
    C1|bitten|rica etmek|request|ersuchen (form.)
    C1|bleiben|kalmak|remain|verweilen (geh.)
    C1|essen|yemek|eat|speisen (geh.)
    C1|heilen|iyileştirmek|cure|kurieren
    C1|hören|duymak / dinlemek|hear|vernehmen
    C1|der Ärger|öfke / sıkıntı|annoyance|der Verdruss
    C1|der Inhalt|içerik|content|der Gehalt
    C1|die Jugend|gençlik|youth|die Adoleszenz
    C1|die Kritik|eleştiri|criticism|der Tadel
    C1|die Qualität|kalite|quality|die Güte
    C1|die Quelle|kaynak|origin|der Ursprung
    C1|die Schuld|kusur, suç|blame|das Verschulden
    C1|der Start|başlangıç|start|der Auftakt
    C1|die Stimme|oy|vote|das Votum
    C1|der Tod|ölüm|death|das Ableben
    C1|das Verhältnis|oran / ilişki|relationship|die Relation
    C1|der Verlust|kayıp|loss|die Einbuße
    C1|der Zustand|durum / hâl|condition|die Verfassung
    C1|alt|yaşlı|elderly|betagt
    C1|dumm|akılsızca|foolish|töricht
    C1|fleißig|çalışkan|diligent|emsig
    C1|freundlich|nazik / dostça|kind|liebenswürdig
    C1|langsam|yavaş|slow|gemächlich
    C1|schädlich|zararlı|harmful|abträglich
    C1|obwohl|-mesine rağmen|although|obgleich
    C1|sehr|çok|extremely|äußerst
    C2|die Not|sıkıntı / yoksulluk|distress|die Bedrängnis
    C2|der Schmerz|acı|pain|die Pein
    C2|die Sprache|dil|language|das Idiom
    C2|der Wunsch|istek|desire|das Begehren
    C2|kritisch|hassas, tehlikeli|precarious|prekär
    C2|wild|vahşi / çılgın|untamed|ungezähmt
    C2|damit|-sın diye|so that|auf dass (geh.)
    C2|angemessen|uygun|appropriate|adäquat
    C2|ausreichend|yeterli|sufficient|hinlänglich
    C2|beharrlich|ısrarcı|persistent|hartnäckig
    C2|bevorzugen|tercih etmek|prefer|präferieren
    C2|einheitlich|türdeş|uniform|homogen
    C2|förderlich|yararlı|beneficial|dienlich
    C2|gefährden|tehlikeye atmak|endanger|aufs Spiel setzen
    C2|missachten|görmezden gelmek|disregard|ignorieren
    C2|offensichtlich|apaçık|obvious|evident
    C2|verbergen|gizlemek|conceal|verschleiern
    C2|die Annahme|varsayım|assumption|die Hypothese
    C2|die Formulierung|ifade biçimi|wording|die Ausdrucksweise
    C2|zweifeln|kuşku duymak|have doubts|skeptisch sein
    """
}
