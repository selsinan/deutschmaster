import Foundation

extension Lexicon {
  // word | TR | EN | German paraphrase | example | forms | syllables | TR1 | EN1 | DE1 | example2 | TR2 | EN2 | DE2
  static let source = """
    A1
    das Wasser|su|water|Flüssigkeit zum Trinken|Ich trinke Wasser.|des Wassers · meist Singular|Was-ser|Su içiyorum.|I drink water.|Ich trinke etwas Wasser.|Das Wasser ist kalt.|Su soğuk.|The water is cold.|Es ist kaltes Wasser.
    die Tasche|çanta|bag|Behälter zum Tragen|Die Tasche ist blau.|der Tasche · die Taschen|Ta-sche|Çanta mavi.|The bag is blue.|Die Tasche hat eine blaue Farbe.|Wo ist meine Tasche?|Çantam nerede?|Where is my bag?|Ich suche meine Tasche.
    der Apfel|elma|apple|eine Obstsorte|Der Apfel ist rot.|des Apfels · die Äpfel|Ap-fel|Elma kırmızı.|The apple is red.|Der Apfel hat eine rote Farbe.|Ich esse einen Apfel.|Bir elma yiyorum.|I am eating an apple.|Ich esse das Obst.
    kaufen|satın almak|buy|gegen Geld bekommen|Ich kaufe Brot.|kauft · kaufte · hat gekauft|kau-fen|Ekmek alıyorum.|I buy bread.|Ich hole Brot beim Bäcker.|Wir kaufen Milch.|Süt alıyoruz.|We buy milk.|Wir holen Milch im Laden.
    die Schule|okul|school|Ort zum Lernen|Die Schule beginnt um acht.|der Schule · die Schulen|Schu-le|Okul sekizde başlar.|School starts at eight.|Der Unterricht beginnt um acht.|Ich gehe zur Schule.|Okula gidiyorum.|I go to school.|Ich gehe zum Unterricht.
    A2
    der Kopf|baş, kafa|head|der Körperteil mit Augen, Nase und Mund|Mein Kopf tut weh.|des Kopfes · die Köpfe|Kopf|Başım ağrıyor.|My head hurts.|Ich habe Kopfschmerzen.|Sie schüttelt den Kopf.|Başını iki yana sallıyor.|She shakes her head.|Sie sagt mit einer Kopfbewegung Nein.
    die Wohnung|daire|flat|Räume zum Wohnen|Die Wohnung hat zwei Zimmer.|der Wohnung · die Wohnungen|Woh-nung|Dairenin iki odası var.|The flat has two rooms.|Es gibt zwei Räume in der Wohnung.|Die Wohnung ist frei.|Daire boş.|The flat is available.|Man kann sie mieten.
    die Miete|kira|rent|Geld für die Wohnung|Die Miete steigt.|der Miete · die Mieten|Mie-te|Kira artıyor.|The rent is rising.|Wir müssen mehr für die Wohnung zahlen.|Die Miete ist fällig.|Kira ödeme zamanı geldi.|The rent is due.|Wir müssen jetzt die Miete zahlen.
    der Nachbar|komşu|neighbour|Person von nebenan|Mein Nachbar hilft mir.|des Nachbarn · die Nachbarn|Nach-bar|Komşum bana yardım ediyor.|My neighbour helps me.|Der Mann nebenan hilft mir.|Der Nachbar ist neu.|Komşu yeni taşındı.|The neighbour just moved in.|Er wohnt erst kurz hier.
    bezahlen|ödemek|pay|Geld geben|Ich bezahle die Rechnung.|bezahlt · bezahlte · hat bezahlt|be-zah-len|Hesabı ödüyorum.|I pay the bill.|Ich zahle den Betrag.|Kann ich mit Karte bezahlen?|Kartla ödeyebilir miyim?|Can I pay by card?|Nehmen Sie Karten?
    umziehen|taşınmak|move house|die Wohnung wechseln|Wir ziehen heute um.|zieht um · zog um · ist umgezogen|um-zie-hen|Bugün taşınıyoruz.|We are moving today.|Wir wechseln heute die Wohnung.|Wann ziehst du um?|Ne zaman taşınıyorsun?|When are you moving?|Wann wechselst du die Wohnung?
    B1
    der Strich|çizgi, kalem izi|line, stroke|eine dünne gezeichnete Linie|Zieh einen Strich unter das Wort.|des Strichs · die Striche|Strich|Kelimenin altına bir çizgi çek.|Draw a line under the word.|Unter das Wort kommt eine Linie.|Zwei Striche markieren den Eingang.|İki çizgi girişi işaretliyor.|Two lines mark the entrance.|Am Eingang sieht man zwei Linien.
    der Sturm|fırtına|storm|sehr starker Wind|Der Sturm hat einen Baum umgeworfen.|des Sturms · die Stürme|Sturm|Fırtına bir ağacı devirdi.|The storm knocked over a tree.|Der starke Wind hat einen Baum zu Fall gebracht.|Nach dem Sturm ist die Straße gesperrt.|Fırtınadan sonra yol kapalı.|The road is closed after the storm.|Nach dem Unwetter ist die Straße zu.
    der Nagel|çivi, tırnak|nail|ein Metallstift oder der harte Teil an der Fingerspitze|Ich schlage einen Nagel in die Wand.|des Nagels · die Nägel|Na-gel|Duvara bir çivi çakıyorum.|I hammer a nail into the wall.|Ich befestige einen Nagel an der Wand.|Der Nagel an meinem Daumen ist eingerissen.|Başparmağımın tırnağı çatladı.|My thumbnail has split.|Mein Daumennagel hat einen Riss.
    der Unfall|kaza|accident|ein plötzliches Ereignis mit Schaden|Nach dem Unfall rufe ich die Polizei.|des Unfalls · die Unfälle|Un-fall|Kazadan sonra polisi arıyorum.|I call the police after the accident.|Es gab einen Unfall und ich rufe die Polizei.|Bei dem Unfall wurde niemand verletzt.|Kazada kimse yaralanmadı.|Nobody was hurt in the accident.|Nach dem Unfall sind alle unverletzt.
    abnehmen|birinin elinden almak, yükünü hafifletmek|take something off someone’s hands|jemandem etwas abnehmen und so helfen|Kann ich dir die Tasche abnehmen?|nimmt ab · nahm ab · hat abgenommen|ab-neh-men|Çantanı taşıyayım mı?|Can I carry your bag for you?|Soll ich deine Tasche tragen?|Meine Kollegin nimmt mir heute etwas Arbeit ab.|İş arkadaşım bugün iş yükümü biraz hafifletiyor.|My colleague is taking some work off my hands today.|Meine Kollegin erledigt heute einen Teil meiner Arbeit.
    die Hoffnung|umut|hope|der Wunsch, dass etwas gut wird|Ich habe die Hoffnung noch nicht aufgegeben.|der Hoffnung · die Hoffnungen|Hoff-nung|Henüz umudumu kaybetmedim.|I haven't given up hope yet.|Ich glaube noch, dass es gut wird.|Deine Nachricht gibt mir Hoffnung.|Mesajın bana umut veriyor.|Your message gives me hope.|Nach deiner Nachricht bin ich wieder zuversichtlich.
    die Reise|seyahat|journey|Fahrt an einen anderen Ort|Die Reise dauert lange.|der Reise · die Reisen|Rei-se|Yolculuk uzun sürüyor.|The journey takes a long time.|Wir sind lange unterwegs.|Die Reise beginnt morgen.|Yolculuk yarın başlıyor.|The trip starts tomorrow.|Morgen fahren wir los.
    der Ausflug|gezi|outing|kurze Reise|Unser Ausflug fällt aus.|des Ausflugs · die Ausflüge|Aus-flug|Gezimiz iptal oldu.|Our outing is cancelled.|Wir machen den Ausflug nicht.|Der Ausflug war schön.|Gezi güzeldi.|The outing was lovely.|Der kurze Besuch hat uns gefallen.
    buchen|rezervasyon yapmak|book|reservieren|Ich buche zwei Plätze.|bucht · buchte · hat gebucht|bu-chen|İki yer ayırtıyorum.|I am booking two seats.|Ich reserviere zwei Plätze.|Hast du das Hotel gebucht?|Oteli ayırttın mı?|Did you book the hotel?|Hast du ein Zimmer reserviert?
    die Verspätung|gecikme|delay|spätere Ankunft|Der Zug hat Verspätung.|der Verspätung · die Verspätungen|Ver-spä-tung|Tren gecikti.|The train is delayed.|Der Zug kommt später.|Bitte entschuldigen Sie die Verspätung.|Gecikme için özür dilerim.|Please excuse the delay.|Es tut mir leid, dass ich zu spät bin.
    das Gepäck|bagaj|luggage|Koffer und Taschen|Mein Gepäck ist schwer.|des Gepäcks · kein Plural|Ge-päck|Bagaj burada kalıyor.|The luggage stays here.|Die Koffer bleiben hier.|Ich habe wenig Gepäck.|Bagajım az.|I have little luggage.|Ich reise mit wenigen Sachen.
    B2
    die Erstattung|geri ödeme|refund|Rückzahlung|Ich bitte um Erstattung der Kosten.|der Erstattung · die Erstattungen|Er-stat-tung|Masrafların iadesini istiyorum.|I request reimbursement of the costs.|Ich möchte mein Geld zurück.|Die Erstattung dauert fünf Tage.|İade beş gün sürer.|The refund takes five days.|In fünf Tagen bekommen Sie Ihr Geld zurück.
    der Anspruch|hak, talep|entitlement|Recht auf etwas|Sie haben Anspruch auf Ersatz.|des Anspruchs · die Ansprüche|An-spruch|Yenisiyle değiştirme hakkınız var.|You are entitled to a replacement.|Sie dürfen Ersatz verlangen.|Der Anspruch besteht weiterhin.|Hak hâlâ geçerli.|The entitlement still exists.|Sie haben immer noch ein Recht darauf.
    die Beschwerde|şikâyet|complaint|Ausdruck von Unzufriedenheit|Ich reiche eine Beschwerde ein.|der Beschwerde · die Beschwerden|Be-schwer-de|Şikâyette bulunuyorum.|I am filing a complaint.|Ich beschwere mich offiziell.|Wir prüfen Ihre Beschwerde.|Şikâyetinizi inceliyoruz.|We are reviewing your complaint.|Wir untersuchen Ihr Anliegen.
    kündigen|feshetmek|terminate|einen Vertrag beenden|Ich kündige zum Monatsende.|kündigt · kündigte · hat gekündigt|kün-di-gen|Ay sonu itibarıyla sözleşmeyi feshediyorum.|I am giving notice effective at the end of the month.|Mein Vertrag endet auf meinen Wunsch zum Monatsende.|Sie hat den Vertrag gekündigt.|Sözleşmeyi feshetti.|She terminated the contract.|Sie hat den Vertrag beendet.
    die Gebühr|ücret|fee|Preis für eine Leistung|Die Gebühr entfällt.|der Gebühr · die Gebühren|Ge-bühr|Ücret alınmıyor.|The fee is waived.|Sie müssen nichts bezahlen.|Wie hoch ist die Gebühr?|Ücret ne kadar?|How much is the fee?|Wie viel muss ich zahlen?
    der Beitrag|katkı payı|contribution|regelmäßige Zahlung|Der Beitrag wird erhöht.|des Beitrags · die Beiträge|Bei-trag|Aidat artırılıyor.|The contribution is being raised.|Die Mitglieder zahlen bald mehr.|Der Beitrag ist jährlich fällig.|Aidat her yıl ödenir.|The fee is due annually.|Man zahlt einmal pro Jahr.
    erstatten|iade etmek|reimburse|zurückzahlen|Wir erstatten die Kosten.|erstattet · erstattete · hat erstattet|er-stat-ten|Masrafları iade ediyoruz.|We reimburse the costs.|Wir zahlen das Geld zurück.|Wer erstattet mir die Fahrtkosten?|Yol masraflarımı kim karşılayacak?|Who reimburses my travel costs?|Wer zahlt mir das Geld für die Fahrt zurück?
    die Leistung|hizmet, performans|service|erbrachte Arbeit|Die Leistung war mangelhaft.|der Leistung · die Leistungen|Leis-tung|Hizmet yetersizdi.|The service was poor.|Die Arbeit war nicht gut genug.|Welche Leistungen sind enthalten?|Hangi hizmetler dahil?|Which services are included?|Was ist im Preis dabei?
    Job
    die Schicht|vardiya|shift|Teil der Arbeitszeit|Die Schicht endet um sechs.|der Schicht · die Schichten|Schicht|Vardiya altıda bitiyor.|The shift ends at six.|Um sechs ist Feierabend.|Ich übernehme die nächste Schicht.|Sonraki vardiyayı ben alıyorum.|I will take the next shift.|Ich arbeite im nächsten Zeitabschnitt.
    die Lieferung|teslimat|delivery|Zustellung|Die Lieferung kommt später.|der Lieferung · die Lieferungen|Lie-fe-rung|Teslimat daha sonra gelecek.|The delivery will arrive later.|Die Ware kommt später.|Die Lieferung ist vollständig.|Teslimat eksiksiz.|The delivery is complete.|Alle bestellten Waren sind da.
    der Auftrag|iş emri|order|erteilte Aufgabe|Der Auftrag ist dringend.|des Auftrags · die Aufträge|Auf-trag|İş emri acil.|The order is urgent.|Wir müssen die Aufgabe sofort erledigen.|Der Auftrag wurde bestätigt.|Sipariş onaylandı.|The order was confirmed.|Die Firma hat den Auftrag angenommen.
    vertreten|yerine bakmak|stand in for|für jemanden einspringen|Sie vertritt den Chef.|vertritt · vertrat · hat vertreten|ver-tre-ten|Patronun yerine bakıyor.|She is standing in for the boss.|Sie übernimmt seine Aufgaben.|Kannst du mich morgen vertreten?|Yarın yerime bakabilir misin?|Can you cover for me tomorrow?|Kannst du morgen meine Arbeit übernehmen?
    die Übergabe|devir teslim|handover|Weitergabe|Die Übergabe ist um acht.|der Übergabe · die Übergaben|Über-ga-be|Devir teslim saat sekizde.|The handover is at eight.|Um acht übergeben wir die Arbeit.|Die Übergabe verlief gut.|Devir teslim iyi geçti.|The handover went well.|Wir konnten alles problemlos übergeben.
    die Rückmeldung|geri bildirim|feedback|Antwort auf eine Anfrage|Danke für die Rückmeldung.|der Rückmeldung · die Rückmeldungen|Rück-mel-dung|Geri bildirim için teşekkürler.|Thanks for the feedback.|Vielen Dank für Ihre Antwort.|Ich warte auf Ihre Rückmeldung.|Geri dönüşünüzü bekliyorum.|I am waiting for your reply.|Ich warte auf Ihre Antwort.
    verschieben|ertelemek|postpone|auf später verlegen|Wir verschieben das Treffen.|verschiebt · verschob · hat verschoben|ver-schie-ben|Toplantıyı erteliyoruz.|We are postponing the meeting.|Das Treffen findet später statt.|Der Termin wurde auf Montag verschoben.|Randevu pazartesiye ertelendi.|The appointment was moved to Monday.|Der neue Termin ist am Montag.
    die Fachkraft|uzman çalışan|skilled worker|ausgebildete Arbeitskraft|Wir suchen eine Fachkraft.|der Fachkraft · die Fachkräfte|Fach-kraft|Uzman bir çalışan arıyoruz.|We are looking for a skilled worker.|Wir brauchen jemanden mit Fachwissen.|Die Fachkraft prüft das Gerät.|Uzman cihazı kontrol ediyor.|The specialist checks the device.|Eine ausgebildete Person kontrolliert das Gerät.
    C1
    die Forschung|araştırma|research|wissenschaftliche Untersuchung|Forschung braucht Zeit.|der Forschung · meist Singular|For-schung|Araştırma zaman ister.|Research takes time.|Untersuchungen dauern lange.|Die Forschung liefert neue Erkenntnisse.|Araştırma yeni bulgular sağlıyor.|Research provides new insights.|Wir lernen durch die Studien etwas Neues.
    der Nachweis|kanıt|proof|Beleg|Der Nachweis fehlt.|des Nachweises · die Nachweise|Nach-weis|Kanıt eksik.|The proof is missing.|Es gibt keinen Beleg.|Bitte reichen Sie den Nachweis ein.|Lütfen belgeyi teslim edin.|Please submit proof.|Bitte geben Sie den Beleg ab.
    begründen|gerekçelendirmek|justify|Gründe nennen|Bitte begründen Sie Ihre These.|begründet · begründete · hat begründet|be-grün-den|Lütfen tezinizi gerekçelendirin.|Please justify your thesis.|Nennen Sie Gründe für Ihre These.|Sie begründet ihre Entscheidung.|Kararını gerekçelendiriyor.|She explains her decision.|Sie erklärt, warum sie so entschieden hat.
    die Auswertung|veri analizi|evaluation|Analyse der Daten|Die Auswertung läuft.|der Auswertung · die Auswertungen|Aus-wer-tung|Veri analizi sürüyor.|The evaluation is in progress.|Die Daten werden gerade geprüft.|Die Auswertung liegt vor.|Analiz hazır.|The evaluation is available.|Die Daten sind ausgewertet.
    belegen|kanıtlamak|substantiate|nachweisen|Zahlen belegen den Trend.|belegt · belegte · hat belegt|be-le-gen|Rakamlar eğilimi kanıtlıyor.|The figures confirm the trend.|Die Zahlen zeigen die Entwicklung.|Wie lässt sich das belegen?|Bu nasıl kanıtlanabilir?|How can that be substantiated?|Welche Beweise gibt es dafür?
    C2
    der Vorbehalt|çekince|reservation|einschränkende Bedingung|Ich stimme unter Vorbehalt zu.|des Vorbehalts · die Vorbehalte|Vor-be-halt|Çekince devam ediyor.|The reservation remains.|Es gibt weiterhin Bedenken.|Wir stimmen unter Vorbehalt zu.|Çekinceyle kabul ediyoruz.|We agree with reservations.|Wir sagen nur unter einer Bedingung zu.
    die Tragweite|etki alanı|implications|Ausmaß der Folgen|Er unterschätzt die Tragweite.|der Tragweite · kein Plural|Trag-wei-te|Sonuçların boyutunu küçümsüyor.|He underestimates the implications.|Er erkennt nicht alle Folgen.|Die Tragweite wurde erst später klar.|Etkilerin boyutu ancak sonra anlaşıldı.|The implications only became clear later.|Erst später verstanden wir die Folgen.
    abwägen|tartmak, değerlendirmek|weigh up|sorgfältig vergleichen|Wir wägen die Risiken ab.|wägt ab · wog ab · hat abgewogen|ab-wä-gen|Riskleri tartıyoruz.|We are weighing the risks.|Wir vergleichen die Gefahren.|Die Optionen wurden sorgfältig abgewogen.|Seçenekler dikkatlice tartıldı.|The options were carefully weighed.|Man hat die Möglichkeiten genau verglichen.
    die Prämisse|öncül|premise|zugrunde liegende Annahme|Die Prämisse ist fraglich.|der Prämisse · die Prämissen|Prä-mis-se|Varsayım tartışmalı.|The premise is disputed.|Nicht alle teilen diese Annahme.|Die Prämisse erweist sich als falsch.|Varsayımın yanlış olduğu ortaya çıkıyor.|The premise proves false.|Die Annahme stimmt nicht.
    widerlegen|çürütmek|refute|als falsch erweisen|Das widerlegt die These.|widerlegt · widerlegte · hat widerlegt|wi-der-le-gen|Bu, tezi çürütüyor.|This refutes the thesis.|Das zeigt, dass die These falsch ist.|Die Studie widerlegt den Verdacht.|Araştırma şüpheyi çürütüyor.|The study disproves the suspicion.|Die Untersuchung zeigt, dass der Verdacht falsch war.
    Common
    gehen|gitmek|go|zu Fuß laufen|Ich gehe nach Hause.|geht · ging · ist gegangen|ge-hen|Eve gidiyorum.|I am going home.|Ich bin auf dem Weg nach Hause.|Wir gehen zu Fuß.|Yürüyerek gidiyoruz.|We are walking.|Wir laufen.
    schreiben|yazmak|write|schriftlich festhalten|Ich schreibe einen Brief.|schreibt · schrieb · hat geschrieben|schrei-ben|Mektup yazıyorum.|I am writing a letter.|Ich verfasse einen Brief.|Sie schreibt mir oft.|Bana sık sık yazıyor.|She often writes to me.|Ich bekomme oft Nachrichten von ihr.
    der Termin|randevu|appointment|vereinbarter Zeitpunkt|Der Termin passt mir.|des Termins · die Termine|Ter-min|Randevu bana uyuyor.|The appointment suits me.|Ich habe dann Zeit.|Ich brauche einen Termin.|Randevuya ihtiyacım var.|I need an appointment.|Ich möchte eine Zeit vereinbaren.
    das Gespräch|görüşme|conversation|Unterhaltung|Das Gespräch war kurz.|des Gesprächs · die Gespräche|Ge-spräch|Görüşme kısaydı.|The conversation was short.|Wir haben kurz gesprochen.|Das Gespräch beginnt gleich.|Görüşme birazdan başlıyor.|The meeting is about to start.|Wir sprechen gleich miteinander.
    die Frage|soru|question|Bitte um Auskunft|Ich habe eine Frage.|der Frage · die Fragen|Fra-ge|Bir sorum var.|I have a question.|Ich möchte etwas wissen.|Wer beantwortet die Frage?|Soruyu kim yanıtlıyor?|Who answers the question?|Wer gibt eine Antwort?
    das Angebot|teklif|offer|Vorschlag mit Preis|Das Angebot gilt bis morgen.|des Angebots · die Angebote|An-ge-bot|Teklif yarına kadar geçerli.|The offer is valid until tomorrow.|Der Preis gilt noch bis morgen.|Bitte schicken Sie ein Angebot.|Lütfen teklif gönderin.|Please send an offer.|Nennen Sie uns bitte Ihren Preis.
    die Antwort|yanıt|answer|Reaktion auf eine Frage|Ich warte auf Ihre Antwort.|der Antwort · die Antworten|Ant-wort|Yanıtınızı bekliyorum.|I am waiting for your reply.|Ich warte auf Ihre Nachricht.|Die Antwort ist richtig.|Yanıt doğru.|The answer is correct.|Die Lösung stimmt.
    lesen|okumak|read|Text aufnehmen|Er liest gern.|liest · las · hat gelesen|le-sen|Okumayı seviyor.|He likes reading.|Er liest mit Freude.|Ich lese die Zeitung.|Gazete okuyorum.|I read the newspaper.|Ich lese die Nachrichten in der Zeitung.
    sprechen|konuşmak|speak|sich mündlich äußern|Wir sprechen Deutsch.|spricht · sprach · hat gesprochen|spre-chen|Almanca konuşuyoruz.|We speak German.|Wir reden auf Deutsch.|Sie spricht mit mir.|Benimle konuşuyor.|She is talking to me.|Sie redet mit mir.
    helfen|yardım etmek|help|unterstützen|Er hilft mir.|hilft · half · hat geholfen|hel-fen|Yardım ediyor.|He helps.|Er unterstützt jemanden.|Hilfst du mir?|Bana yardım eder misin?|Will you help me?|Kannst du mich unterstützen?
    die Zeit|zaman|time|Dauer|Mir fehlt die Zeit.|der Zeit · die Zeiten|Zeit|Zamanım yok.|I lack time.|Ich habe nicht genug Zeit.|Hast du heute Zeit?|Bugün vaktin var mı?|Do you have time today?|Bist du heute frei?
    der Brief|mektup|letter|schriftliche Nachricht|Der Brief ist da.|des Briefs · die Briefe|Brief|Mektup geldi.|The letter is here.|Die Post ist angekommen.|Der Brief liegt auf dem Tisch.|Mektup masada.|The letter is on the table.|Auf dem Tisch liegt Post.
    schnell|hızlı|fast|rasch|Sie antwortet schnell.|schneller · am schnellsten|schnell|Hızlı yanıt veriyor.|She replies quickly.|Sie antwortet sofort.|Der Zug ist schnell.|Tren hızlı.|The train is fast.|Der Zug fährt mit hoher Geschwindigkeit.
    das Beispiel|örnek|example|konkreter Fall|Nennen Sie ein Beispiel.|des Beispiels · die Beispiele|Bei-spiel|Bir örnek verin.|Give an example.|Zeigen Sie einen konkreten Fall.|Das Beispiel hilft mir.|Örnek işime yarıyor.|The example helps me.|So verstehe ich es besser.
    die Woche|hafta|week|sieben Tage|Die Woche beginnt am Montag.|der Woche · die Wochen|Wo-che|Hafta bugün başlıyor.|The week starts today.|Heute beginnt eine neue Woche.|Ich bleibe eine Woche.|Bir hafta kalıyorum.|I am staying for a week.|Ich bleibe sieben Tage.
    die Karte|kart|card|kleine Karte zum Bezahlen|Ich zahle mit Karte.|der Karte · die Karten|Kar-te|Kartla ödüyorum.|I pay by card.|Ich bezahle ohne Bargeld.|Die Karte ist neu.|Kart yeni.|The card is new.|Ich habe eine neue Karte.
    der Löffel|kaşık|spoon|Besteck für Suppe|Ich brauche einen Löffel.|des Löffels · die Löffel|Löf-fel|Bir kaşık lazım.|I need a spoon.|Mir fehlt ein Löffel.|Der Löffel ist sauber.|Kaşık temiz.|The spoon is clean.|Der Löffel ist gewaschen.
    das Brötchen|küçük ekmek|bread roll|kleines Brot|Ich nehme zwei Brötchen.|des Brötchens · die Brötchen|Bröt-chen|İki küçük ekmek alayım.|I will take two rolls.|Ich möchte zwei kleine Brote.|Das Brötchen ist frisch.|Küçük ekmek taze.|The roll is fresh.|Es ist gerade gebacken.
    der Tisch|masa|table|Möbel mit einer Platte|Der Tisch ist groß.|des Tisches · die Tische|Tisch|Masa büyük.|The table is big.|Am Tisch ist viel Platz.|Wir sitzen am Tisch.|Masada oturuyoruz.|We sit at the table.|Wir haben uns an den Tisch gesetzt.
    das Haus|ev|house|Gebäude zum Wohnen|Das Haus ist alt.|des Hauses · die Häuser|Haus|Ev eski.|The house is old.|Es ist ein altes Gebäude.|Wir kaufen ein Haus.|Ev alıyoruz.|We are buying a house.|Wir werden Hausbesitzer.
    warten|beklemek|wait|Geduld haben|Ich warte auf den Bus.|wartet · wartete · hat gewartet|war-ten|Otobüsü bekliyorum.|I am waiting for the bus.|Ich bleibe hier, bis der Bus kommt.|Warte auf mich!|Beni bekle!|Wait for me!|Bleib hier, bis ich komme!
    kommen|gelmek|come|eintreffen|Er kommt morgen.|kommt · kam · ist gekommen|kom-men|Yarın geliyor.|He is coming tomorrow.|Morgen ist er da.|Wann kommst du?|Ne zaman geliyorsun?|When are you coming?|Wann bist du da?
    lernen|öğrenmek|learn|Wissen erwerben|Sie lernt Deutsch.|lernt · lernte · hat gelernt|ler-nen|Almanca öğreniyor.|She is learning German.|Sie übt Deutsch.|Wir lernen zusammen.|Birlikte çalışıyoruz.|We study together.|Wir üben gemeinsam.
    arbeiten|çalışmak|work|eine Tätigkeit ausüben|Ich arbeite heute.|arbeitet · arbeitete · hat gearbeitet|ar-bei-ten|Bugün çalışıyorum.|I work today.|Heute habe ich Dienst.|Wo arbeitest du?|Nerede çalışıyorsun?|Where do you work?|Wo ist dein Arbeitsplatz?
    essen|yemek yemek|eat|Nahrung zu sich nehmen|Er isst Brot.|isst · aß · hat gegessen|es-sen|Ekmek yiyor.|He eats bread.|Er hat Brot zum Essen.|Wir essen um acht.|Sekizde yemek yiyoruz.|We eat at eight.|Um acht gibt es Essen.
    trinken|içmek|drink|Flüssigkeit aufnehmen|Sie trinkt Tee.|trinkt · trank · hat getrunken|trin-ken|Çay içiyor.|She drinks tea.|Sie nimmt einen Tee.|Was trinkst du?|Ne içiyorsun?|What are you drinking?|Was hast du im Glas?
    machen|yapmak|do|etwas tun|Ich mache eine Pause.|macht · machte · hat gemacht|ma-chen|Mola veriyorum.|I take a break.|Ich ruhe mich aus.|Was machst du?|Ne yapıyorsun?|What are you doing?|Was tust du?
    fahren|araçla gitmek|travel|ein Fahrzeug nutzen|Er fährt nach Köln.|fährt · fuhr · ist gefahren|fah-ren|Köln’e gidiyor.|He travels to Cologne.|Er reist nach Köln.|Wir fahren mit dem Zug.|Trenle gidiyoruz.|We travel by train.|Wir nehmen den Zug.
    finden|bulmak|find|entdecken|Sie findet den Schlüssel.|findet · fand · hat gefunden|fin-den|Anahtarı buluyor.|She finds the key.|Sie hat den Schlüssel wieder.|Ich finde den Weg.|Yolu buluyorum.|I find the way.|Ich weiß jetzt, wohin ich gehe.
    nehmen|almak|take|ergreifen oder wählen|Er nimmt den Bus.|nimmt · nahm · hat genommen|neh-men|Otobüse biniyor.|He takes the bus.|Er fährt mit dem Bus.|Ich nehme das Brot.|Ekmeği alayım.|I will take the bread.|Ich möchte das Brot.
    fragen|sormak|ask|eine Frage stellen|Sie fragt nach dem Preis.|fragt · fragte · hat gefragt|fra-gen|Fiyatı soruyor.|She asks about the price.|Sie möchte den Preis wissen.|Frag den Lehrer!|Öğretmene sor!|Ask the teacher!|Stell dem Lehrer die Frage!
    sehen|görmek|see|mit den Augen wahrnehmen|Er sieht das Meer.|sieht · sah · hat gesehen|se-hen|Denizi görüyor.|He sees the sea.|Er kann das Meer erkennen.|Ich sehe dich.|Seni görüyorum.|I see you.|Ich kann dich erkennen.
    bringen|getirmek|bring|etwas hertragen|Sie bringt Kaffee.|bringt · brachte · hat gebracht|brin-gen|Kahve getiriyor.|She brings coffee.|Sie kommt mit Kaffee.|Bring mir bitte Wasser.|Bana su getir lütfen.|Please bring me water.|Hol mir bitte Wasser.
    geben|vermek|give|überreichen|Sie gibt mir Geld.|gibt · gab · hat gegeben|ge-ben|Bana para veriyor.|She gives me money.|Ich bekomme Geld von ihr.|Gib mir bitte den Brief.|Mektubu ver lütfen.|Please give me the letter.|Reich mir den Brief.
    bleiben|kalmak|stay|nicht weggehen|Er bleibt hier.|bleibt · blieb · ist geblieben|blei-ben|Burada kalıyor.|He stays here.|Er geht nicht weg.|Wir bleiben zu Hause.|Evde kalıyoruz.|We stay at home.|Wir gehen nicht aus.
    wohnen|ikamet etmek|reside|an einem Ort leben|Sie wohnt in Berlin.|wohnt · wohnte · hat gewohnt|woh-nen|Berlin’de yaşıyor.|She lives in Berlin.|Ihr Zuhause ist in Berlin.|Wo wohnst du?|Nerede oturuyorsun?|Where do you live?|Wo ist dein Zuhause?
    B2
    absagen|iptal etmek|cancel|etwas nicht stattfinden lassen|Sie sagt den Kurs ab.|sagt ab · sagte ab · hat abgesagt|ab-sa-gen|Kursu iptal ediyor.|She cancels the class.|Der Kurs fällt aus.|Wir mussten die Reise absagen.|Seyahati iptal etmek zorunda kaldık.|We had to cancel the trip.|Wir konnten nicht reisen.
    die Frist|süre, son tarih|deadline|Zeit bis zu einem festen Termin|Die Frist endet morgen.|der Frist · die Fristen|Frist|Süre yarın doluyor.|The deadline is tomorrow.|Nur bis morgen ist Zeit.|Halten Sie die Frist ein.|Süreye uyun.|Meet the deadline.|Seien Sie rechtzeitig fertig.
    die Teilnahme|katılım|participation|das Mitmachen|Die Teilnahme ist kostenlos.|der Teilnahme · meist Singular|Teil-nah-me|Katılım ücretsiz.|Participation is free.|Mitmachen kostet nichts.|Danke für Ihre Teilnahme.|Katılımınız için teşekkürler.|Thank you for taking part.|Danke, dass Sie dabei waren.
    die Voraussetzung|ön koşul|prerequisite|notwendige Bedingung|Erfahrung ist eine Voraussetzung.|der Voraussetzung · die Voraussetzungen|Vo-raus-set-zung|Deneyim bir ön koşul.|Experience is a prerequisite.|Man braucht Erfahrung.|Welche Voraussetzungen gelten hier?|Burada hangi koşullar geçerli?|What are the prerequisites here?|Was muss man mitbringen?
    die Gleichberechtigung|eşit haklara sahip olma|equal rights|gleiche Rechte für alle|Die Gleichberechtigung ist ein Grundrecht.|der Gleichberechtigung · kein Plural|Gleich-be-rech-ti-gung|Eşitlik temel bir haktır.|Equal rights are a fundamental right.|Alle haben dieselben Rechte.|Wir setzen uns für Gleichberechtigung ein.|Eşit haklar için çalışıyoruz.|We advocate for equal rights.|Wir wollen gleiche Rechte für alle.
    Job
    der Mitarbeiter|çalışan|employee|Angestellter|Der Mitarbeiter ist im Urlaub.|des Mitarbeiters · die Mitarbeiter|Mit-ar-bei-ter|Çalışan izinde.|The employee is on holiday.|Der Kollege hat frei.|Wir helfen neuen Mitarbeitern.|Yeni çalışanlara yardımcı oluyoruz.|We help new employees.|Wir unterstützen neue Kollegen.
    die Mitarbeiterin|kadın çalışan|female employee|Angestellte|Eine Mitarbeiterin ruft zurück.|der Mitarbeiterin · die Mitarbeiterinnen|Mit-ar-bei-te-rin|Bir çalışan geri arayacak.|An employee will call back.|Eine Kollegin meldet sich.|Wir suchen eine Mitarbeiterin.|Bir kadın çalışan arıyoruz.|We are looking for a female employee.|Eine Stelle ist frei.
    die Ausbildung|meslek eğitimi|vocational training|berufliche Qualifikation|Die Ausbildung dauert drei Jahre.|der Ausbildung · die Ausbildungen|Aus-bil-dung|Eğitim üç yıl sürüyor.|Training lasts three years.|Man lernt den Beruf in drei Jahren.|Sie beginnt eine Ausbildung.|Meslek eğitimine başlıyor.|She starts vocational training.|Sie lernt einen Beruf.
    die Weiterbildung|mesleki gelişim eğitimi|further training|Kurs zur beruflichen Entwicklung|Die Weiterbildung beginnt im Mai.|der Weiterbildung · die Weiterbildungen|Wei-ter-bil-dung|Eğitim mayısta başlıyor.|Further training starts in May.|Im Mai beginnt der Kurs.|Wer zahlt für die Weiterbildung?|Mesleki eğitimi kim ödüyor?|Who pays for the training?|Wer übernimmt die Kosten?
    das Urlaubsgeld|tatil ikramiyesi|holiday bonus|zusätzliches Geld für den Urlaub|Das Urlaubsgeld kommt im Juni.|des Urlaubsgeldes · meist Singular|Ur-laubs-geld|Tatil ikramiyesi haziranda yatıyor.|The holiday bonus comes in June.|Im Juni gibt es extra Geld.|Bekommst du Urlaubsgeld?|Tatil ikramiyesi alıyor musun?|Do you get a holiday bonus?|Gibt es bei dir extra Geld für den Urlaub?
    der Arbeitgeber|işveren|employer|Person oder Firma, die jemanden beschäftigt|Der Arbeitgeber zahlt den Kurs.|des Arbeitgebers · die Arbeitgeber|Ar-beit-ge-ber|Kursu işveren ödüyor.|The employer pays for the course.|Die Firma trägt die Kosten.|Ich habe den Arbeitgeber gewechselt.|İşverenimi değiştirdim.|I changed employers.|Ich arbeite jetzt bei einer anderen Firma.
    Common
    das Buch|kitap|book|Werk zum Lesen|Das Buch ist neu.|des Buches · die Bücher|Buch|Kitap yeni.|The book is new.|Das ist ein neues Buch.|Ich lese ein Buch.|Kitap okuyorum.|I am reading a book.|Ich lese gerade.
    die Rechnung|fatura, hesap|bill|Übersicht über die Kosten|Die Rechnung stimmt.|der Rechnung · die Rechnungen|Rech-nung|Hesap doğru.|The bill is correct.|Der Betrag ist richtig.|Die Rechnung, bitte!|Hesap lütfen!|The bill, please!|Ich möchte zahlen.
    der Beleg|fiş, belge|receipt|schriftlicher Nachweis|Wo ist der Beleg?|des Belegs · die Belege|Be-leg|Fiş nerede?|Where is the receipt?|Wo ist der Kassenzettel?|Ich brauche den Beleg.|Fişe ihtiyacım var.|I need the receipt.|Ich brauche einen Nachweis.
    der Bus|otobüs|bus|großes Fahrzeug für Fahrgäste|Der Bus kommt gleich.|des Busses · die Busse|Bus|Otobüs birazdan geliyor.|The bus is coming soon.|Der Bus ist gleich da.|Ich fahre mit dem Bus.|Otobüsle gidiyorum.|I go by bus.|Ich nehme den Bus.
    der Zug|tren|train|Fahrzeug auf Schienen|Der Zug ist voll.|des Zuges · die Züge|Zug|Tren dolu.|The train is full.|Im Zug ist kein Platz.|Ich nehme den Zug.|Trene biniyorum.|I take the train.|Ich fahre mit der Bahn.
    das Paket|paket|parcel|verpackte Sendung|Das Paket ist schwer.|des Pakets · die Pakete|Pa-ket|Paket ağır.|The parcel is heavy.|Die Sendung wiegt viel.|Ich hole das Paket ab.|Paketi alıyorum.|I pick up the parcel.|Ich nehme die Sendung mit.
    die Einladung|davet|invitation|Bitte zu kommen|Die Einladung ist für dich.|der Einladung · die Einladungen|Ein-la-dung|Davet senin için.|The invitation is for you.|Du bist eingeladen.|Danke für die Einladung.|Davet için teşekkürler.|Thank you for the invitation.|Danke, dass ich kommen darf.
    die Firma|şirket|company|Unternehmen|Die Firma ist in Köln.|der Firma · die Firmen|Fir-ma|Şirket Köln’de.|The company is in Cologne.|Das Unternehmen sitzt in Köln.|Ich arbeite bei einer Firma.|Bir şirkette çalışıyorum.|I work at a company.|Ich bin in einem Betrieb tätig.
    A2
    das Stück|parça, adet|piece|ein Teil von etwas|Ich möchte ein Stück Kuchen.|des Stücks · die Stücke|Stück|Bir dilim kek istiyorum.|I would like a piece of cake.|Ich hätte gern etwas Kuchen.|Sie teilt das Brot in vier Stücke.|Ekmeği dört parçaya bölüyor.|She divides the bread into four pieces.|Sie macht vier Teile aus dem Brot.
    B1
    die Überraschung|sürpriz|surprise|etwas Unerwartetes|Ich habe eine Überraschung für dich.|der Überraschung · die Überraschungen|Über-ra-schung|Senin için bir sürprizim var.|I have a surprise for you.|Ich möchte dich überraschen.|Der Besuch war eine schöne Überraschung.|Ziyaret güzel bir sürpriz oldu.|The visit was a lovely surprise.|Der Besuch kam unerwartet und hat mich gefreut.
    """
  static let groups: [String: [Card]] = {
    var result = [String: [Card]]()
    var topic = ""
    for line in source.components(separatedBy: "\n") {
      let p = line.components(separatedBy: "|")
      if p.count == 1 {
        topic = line
        continue
      }
      guard p.count == 14 else { continue }
      result[topic, default: []].append(
        Card(
          word: p[0], tr: p[1], en: p[2], de: p[3], example: p[4], forms: p[5], chunks: p[6],
          sentences: [
            Usage(de: p[4], tr: p[7], en: p[8], easy: p[9]),
            Usage(de: p[10], tr: p[11], en: p[12], easy: p[13]),
          ]))
    }
    return result
  }()
  static let all = groups.keys.sorted().flatMap { groups[$0] ?? [] }
  static func poolForSearch(_ active: [Card]) -> [Card] {
    let ids = Set(active.map(\.id))
    return active + all.filter { !ids.contains($0.id) }
  }
  static func pool(_ track: Track, personal: [Card]) -> [Card] {
    var ids = Set<String>()
    var collection = personal + (groups[track.topic] ?? [])
    if track.job { collection += groups["B2"] ?? [] }
    for level in Level.allCases.prefix(while: { $0 != track.level }).reversed() {
      collection += groups[level.rawValue] ?? []
    }
    collection += groups["Common"] ?? []
    return collection.filter {
      ids.insert($0.id).inserted
    }
  }
}

struct Lesson {
  let title, text, question, right, wrong, clue, audio, listenQuestion, heard, distractor, write,
    speak: String
  init(
    _ title: String, _ text: String, _ question: String, _ right: String, _ wrong: String,
    _ clue: String, _ audio: String, _ listenQuestion: String, _ heard: String,
    _ distractor: String, _ write: String, _ speak: String
  ) {
    self.title = title
    self.text = text
    self.question = question
    self.right = right
    self.wrong = wrong
    self.clue = clue
    self.audio = audio
    self.listenQuestion = listenQuestion
    self.heard = heard
    self.distractor = distractor
    self.write = write
    self.speak = speak
  }
  static func baseCourse(_ track: Track) -> [Lesson] {
    let first = forTrack(track)
    guard track.level == .B2 else { return [first] }
    if track.job {
      return [
        first,
        Lesson(
          "Fortbildung im Betrieb",
          "Die Teilnahme am Seminar zur Datensicherheit ist für alle Beschäftigten verpflichtend. Wer am Mittwoch im Außendienst ist, meldet sich bis Montag bei der Personalabteilung. Nur für diese Gruppe wird ein Ersatztermin angeboten.",
          "Für wen gibt es einen zweiten Termin?", "Für Beschäftigte im Außendienst",
          "Für alle Interessierten",
          "„Diese Gruppe“ önceki cümledeki saha çalışanlarına gönderme yapıyor.",
          "Hier ist Özdemir aus der Personalabteilung. Die Schulung beginnt erst um zehn. Bitte kommen Sie trotzdem schon um halb zehn, damit wir Ihre Geräte einrichten können.",
          "Wann sollen die Teilnehmer da sein?", "Um 9.30 Uhr", "Um 10 Uhr",
          "Verfassen Sie einen Forumsbeitrag zur Pflichtfortbildung. Schildern Sie ein Problem und schlagen Sie eine Alternative vor.",
          "Ein neues Teammitglied braucht Hilfe mit der Software. Planen Sie gemeinsam eine kurze Einführung."
        ),
        Lesson(
          "Reklamation im Lager",
          "Eine Kundin meldet drei beschädigte Stühle. Laut interner Richtlinie genügt bei Schäden unter 200 Euro ein Foto. Bei höheren Beträgen muss der Außendienst den Schaden vor Ort prüfen. Der Schaden beläuft sich auf 150 Euro.",
          "Welcher Nachweis reicht hier aus?", "Eine Aufnahme der Schäden",
          "Ein Besuch ist zwingend nötig",
          "„Beläuft sich auf“ miktarı belirtir. 150 avro, 200 avroluk sınırın altında.",
          "Hier ist Berger vom Kundenservice. Wir schicken morgen drei neue Stühle. Die alten holen wir nicht gleichzeitig ab, sondern erst nächsten Freitag. Bitte sagen Sie der Kundin Bescheid.",
          "Was passiert morgen?", "Ersatz wird versandt.", "Die alten Stühle werden abgeholt.",
          "Antworten Sie der Kundin. Entschuldigen Sie sich, erklären Sie die Lösung und nennen Sie beide Termine.",
          "Die Schäden häufen sich. Besprechen Sie kurzfristige Maßnahmen und eine langfristige Lösung mit Ihrem Kollegen."
        ),
      ]
    }
    return [
      first,
      Lesson(
        "Lärm im Viertel",
        "Die Stadt testet für sechs Monate eine verkehrsberuhigte Zone. Während Anwohner ihre Garagen weiterhin erreichen dürfen, ist die Durchfahrt für andere Fahrzeuge untersagt. Ob die Regelung beibehalten wird, hängt von den Ergebnissen der Lärmmessungen ab.",
        "Worüber ist noch nicht entschieden?", "Ob die Regelung dauerhaft gilt",
        "Ob Anwohner in ihre Garagen fahren dürfen",
        "„Ob … hängt von … ab“ kararın ölçüm sonucuna bağlı olduğunu gösterir.",
        "Die Bürgerversammlung wurde von Dienstag auf Donnerstag verlegt. Da der Saal renoviert wird, können Sie ausschließlich online teilnehmen.",
        "Wie kann man teilnehmen?", "Per Internet", "Im Sitzungssaal",
        "Bitten Sie die Stadt um Informationen. Erklären Sie Ihre Situation und fragen Sie nach Ausnahmen und der Dauer des Versuchs.",
        "Sollte die Innenstadt autofrei werden? Tauschen Sie Argumente aus und suchen Sie einen Kompromiss."
      ),
      Lesson(
        "Mitgliedschaft im Sportverein",
        "Nach Ablauf des ersten Jahres kann der Vertrag monatlich gekündigt werden. Bei einem Umzug ist eine vorzeitige Kündigung möglich, sofern der neue Wohnort mehr als 50 Kilometer entfernt liegt. Ein Nachweis ist erforderlich.",
        "Wer darf im ersten Jahr vorzeitig kündigen?", "Wer einen Umzug über 60 km nachweist",
        "Jedes Mitglied nach einem Monat",
        "„Sofern“ bir şart koyuyor. Mesafenin yanı sıra taşınma belgesi de gerekiyor.",
        "Guten Tag, Ihr Schreiben ist angekommen. Uns fehlt allerdings noch die Meldebescheinigung. Eine Kopie per E-Mail genügt, das Original können Sie behalten.",
        "Was soll man schicken?", "Eine Kopie der Bescheinigung", "Den Originalvertrag",
        "Schreiben Sie dem Verein. Begründen Sie die Kündigung, erwähnen Sie die Anlage und bitten Sie um eine schriftliche Bestätigung.",
        "Organisieren Sie zu zweit ein Sportfest. Klären Sie Ort, Kosten und Aufgaben."),
    ]
  }
  static func forTrack(_ track: Track) -> Lesson {
    if track.job {
      return Lesson(
        "Schichtwechsel",
        "Wegen einer verspäteten Lieferung verschiebt sich die Übergabe auf 14 Uhr. Die Frühschicht prüft noch den Auftrag. Bitte informieren Sie Frau Roth nur dann telefonisch, wenn Teile fehlen. Den Prüfbericht senden Sie in jedem Fall per E-Mail.",
        "Wann soll Frau Roth angerufen werden?", "Bei unvollständiger Lieferung",
        "Nach jeder Prüfung",
        "„Nur dann, wenn“ bir koşul bildiriyor. Her durumda gönderilen şey rapor.",
        "Hier ist Frau Roth aus dem Lager. Die Ersatzteile sind jetzt da. Bitte bringen Sie den Bericht nicht zu mir, sondern direkt zur Teamleitung. Ich bin ab zwölf außer Haus.",
        "Wer bekommt den Bericht?", "Die Teamleitung", "Frau Roth",
        "Schreiben Sie der Teamleitung. Erklären Sie die Verzögerung, nennen Sie den neuen Termin und bitten Sie um Bestätigung.",
        "Ein Kollege fällt aus. Planen Sie zu zweit die Übergabe und einigen Sie sich auf eine Vertretung."
      )
    }
    switch track.level {
    case .B2:
      return Lesson(
        "Kurs abgesagt",
        "Obwohl der Fotokurs bereits bezahlt war, sagte ihn die Volkshochschule kurzfristig ab. Wer bis Freitag auf das Ersatzangebot reagiert, kann kostenlos umbuchen. Ohne Rückmeldung wird die Gebühr automatisch erstattet. Zusätzliche Fahrtkosten sind von der Erstattung ausgeschlossen.",
        "Was passiert, wenn man nichts unternimmt?", "Man erhält die Kursgebühr zurück.",
        "Man wird automatisch umgebucht.",
        "„Ohne Rückmeldung“ yanıt vermeden demek. Cuma sınırı yalnızca kurs değişikliği için.",
        "Guten Tag, hier ist die Volkshochschule. Der Ersatzkurs findet wie geplant am Samstag statt, allerdings nicht im Rathaus. Wir treffen uns gegenüber, in der Stadtbibliothek. Bringen Sie Ihre Kamera mit.",
        "Wo findet der Kurs statt?", "In der Bibliothek", "Im Rathaus",
        "Beschweren Sie sich beim Anbieter. Beschreiben Sie die Folgen der Absage, begründen Sie Ihre Forderung und setzen Sie eine Frist.",
        "Sollten öffentliche Kurse kostenlos sein? Nennen Sie ein Beispiel und reagieren Sie auf ein Gegenargument."
      )
    case .A1:
      return Lesson(
        "In der Schule", "Anna kauft einen Apfel. Wasser hat sie schon in der Tasche.",
        "Was kauft Anna?", "Einen Apfel", "Wasser", "„Schon“ zaten var anlamına gelir.",
        "Hallo Anna! Wir treffen uns um acht vor der Schule, nicht um neun.", "Wann?", "Um acht",
        "Um neun", "Schreiben Sie Anna eine kurze Einladung mit Ort und Zeit.",
        "Stellen Sie sich vor. Was essen Sie gern?")
    case .A2:
      return Lesson(
        "Neue Wohnung", "Die Miete ist günstig. Für Wasser müssen wir aber extra bezahlen.",
        "Was kostet extra Geld?", "Wasser", "Die Küche",
        "„Extra bezahlen“ ayrıca ödeme yapmak demek.",
        "Wir ziehen am Dienstag um. Kannst du am Montag schon die Taschen bringen?",
        "Wann bringt man die Taschen?", "Montag", "Dienstag",
        "Bitten Sie Ihren Nachbarn um Hilfe beim Umzug. Nennen Sie den Termin.",
        "Planen Sie einen Umzug. Wer macht was?")
    case .B1:
      return Lesson(
        "Ein Ausflug",
        "Da unser Zug Verspätung hat, erreichen wir das Museum erst um zwölf. Die Führung beginnt trotzdem um elf.",
        "Was ändert sich?", "Unsere Ankunft", "Die Führung",
        "„Trotzdem“ beklenenin aksine turun aynı saatte kaldığını gösterir.",
        "Wir können das Gepäck im Hotel lassen, aber erst ab zehn. Vorher ist niemand da.",
        "Ab wann geht das?", "Ab zehn", "Vor zehn",
        "Entschuldigen Sie sich für die Verspätung und vereinbaren Sie ein Treffen.",
        "Planen Sie einen Ausflug mit der Klasse.")
    case .C1:
      return Lesson(
        "Grenzen der Studie",
        "Die Auswertung legt einen Zusammenhang nahe. Da jedoch nur Freiwillige befragt wurden, steht der Nachweis der Übertragbarkeit noch aus.",
        "Was bleibt offen?", "Die Verallgemeinerbarkeit", "Ob Daten vorliegen",
        "„Steht noch aus“ henüz tamamlanmadı demek.",
        "Die Studie wird fortgesetzt, sofern der Rat die Finanzierung bewilligt. Eine Zusage liegt bislang nicht vor.",
        "Ist die Fortsetzung gesichert?", "Nein", "Ja",
        "Erörtern Sie die Grenzen freiwilliger Umfragen anhand eines Beispiels.",
        "Verteidigen Sie einen Vorschlag für eine repräsentativere Studie.")
    case .C2:
      return Lesson(
        "Unter Vorbehalt",
        "So bestechend die Prämisse auch anmutet, ihre Tragweite lässt sich erst ermessen, wenn selbst jene Befunde gewürdigt werden, die sie zu widerlegen scheinen.",
        "Was fordert der Autor?", "Gegenbefunde einzubeziehen", "Die These zu verwerfen",
        "„So … auch“ ile ilk izlenime bir çekince getiriliyor.",
        "Von einer Absage kann keine Rede sein. Wohl aber behält sich der Ausschuss vor, den Entwurf grundlegend zu revidieren.",
        "Was ist denkbar?", "Eine umfassende Änderung", "Eine endgültige Ablehnung",
        "Verfassen Sie einen differenzierten Kommentar zur Verantwortung der Forschung.",
        "Wägen Sie Erkenntnisfreiheit und gesellschaftliche Folgen gegeneinander ab.")
    }
  }
}
