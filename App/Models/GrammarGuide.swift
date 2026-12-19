import Foundation

extension GrammarRule {
  // The order of the examples defines the learning path. Review history stays keyed by rule ID.
  private static let guide: [String: (Int, [String])] = {
    var result = [String: (Int, [String])]()
    for (index, line) in examples.split(separator: "\n").enumerated() {
      let fields = line.components(separatedBy: "|")
      if fields.count == 5 { result[fields[0]] = (index, fields) }
    }
    return result
  }()
  var position: Int { Self.guide[id]?.0 ?? .max }
  var patternExample: String { Self.guide[id]?.1[4] ?? "" }
  func plainExample(_ language: String) -> String {
    Self.guide[id]?.1[language == "EN" ? 2 : language == "DE" ? 3 : 1] ?? ""
  }

  private static let examples = """
    A1_SEIN|Burada yeniyim.|I’m new here.|Ich bin erst kurz hier.|sein → ich bin
    A1_BIST|Çok naziksin.|You’re very kind.|Du bist freundlich.|sein → du bist
    A1_HABEN|Onun zamanı var.|He has time.|Er ist frei.|haben → er hat
    A1_WOHNEN|Berlin’de oturuyoruz.|We live in Berlin.|Unser Zuhause ist in Berlin.|wohnen → wir wohnen
    A1_MEIN|Bu benim annem.|This is my mother.|Das ist meine Mama.|die Mutter → meine Mutter
    A1_UNG|Hesap nerede?|Where is the bill?|Ich suche die Rechnung.|rechnen → die Rechnung
    A1_EIN|Bir elma alıyorum.|I’m buying an apple.|Ich kaufe Obst, genau einen Apfel.|der Apfel → Ich kaufe einen Apfel.
    A1_KEIN|Sorum yok.|I have no questions.|Ich möchte nichts fragen.|Fragen → keine Fragen
    A1_WO|Tren istasyonu nerede?|Where is the station?|Ich suche den Bahnhof.|der Bahnhof → Wo ist der Bahnhof?
    A1_ODER|Çay mı kahve mi istersin?|Would you like tea or coffee?|Was möchtest du trinken?|Tee? Kaffee? → Tee oder Kaffee?
    A1_AUS|Anna İsviçreli.|Anna is from Switzerland.|Annas Heimat ist die Schweiz.|die Schweiz → aus der Schweiz
    A1_NACH|Sonra Berlin’e gidiyoruz.|Then we travel to Berlin.|Unser nächstes Ziel ist Berlin.|Wohin? → nach Berlin
    A1_UHR|Otobüs saat sekizde kalkıyor.|The bus leaves at eight.|Der Bus startet um acht.|Wann? → um acht Uhr
    A1_KANN|İyi yemek yapabilirim.|I can cook well.|Ich koche gut.|Ich koche. → Ich kann kochen.
    A1_TRENN|Sabahları altıda kalkıyorum.|I get up at six in the morning.|Um sechs verlasse ich das Bett.|aufstehen → Ich stehe … auf.
    A2_ACK|Köpeği görüyorum.|I see the dog.|Wen sehe ich? Den Hund.|der Hund → Ich sehe den Hund.
    A2_DAT|Otobüsle geliyorum.|I’m coming by bus.|Womit komme ich? Mit dem Bus.|der Bus → mit dem Bus
    A2_ORT|Kitap masanın üstünde.|The book is on the table.|Wo liegt es? Auf dem Tisch.|Wo? → auf dem Tisch
    A2_ZIEL|Kitabı masanın üstüne koyuyorum.|I put the book onto the table.|Wohin lege ich es? Auf den Tisch.|Wohin? → auf den Tisch
    A2_ZU|Teyzesine veya halasına gidiyor.|She’s going to her aunt’s.|Ihr Ziel ist ihre Tante.|ihre Tante → zu ihrer Tante
    A2_MIT|Müdürle konuşuyorum.|I’m talking to the manager.|Mit wem? Mit der Chefin.|die Chefin → mit der Chefin
    A2_VON|Bir seyahatin hayalini kuruyorum.|I dream of a trip.|Ich möchte gern reisen.|eine Reise → von einer Reise
    A2_ZWECK|Bilet için para biriktiriyorum.|I’m saving for a ticket.|Ich spare, um ein Ticket zu kaufen.|Wofür? → für ein Ticket
    A2_FUER|Dillere ilgi duyuyorum.|I’m interested in languages.|Sprachen interessieren mich.|Sprachen interessieren mich. → Ich interessiere mich für Sprachen.
    A2_BEI|Bir şirkete iş başvurusu yapıyorum.|I’m applying to a company.|Ich möchte dort arbeiten.|eine Firma → bei einer Firma
    A2_MUSS|Doktora gitmem gerekiyor.|I have to see a doctor.|Ein Arztbesuch ist nötig.|Ich gehe. → Ich muss gehen.
    A2_HAT|Ekmek aldı.|He bought bread.|Er kaufte Brot.|Er kauft. → Er hat gekauft.
    A2_PERFEKT|Bonn’a gitti.|He travelled to Bonn.|Er fuhr nach Bonn.|Er fährt. → Er ist gefahren.
    A2_KOMP|Tren otobüsten daha hızlı.|The train is faster than the bus.|Der Bus ist langsamer.|schnell → schneller als
    A2_WENN|Vaktim olursa gelirim.|I’ll come if I have time.|Habe ich Zeit, komme ich.|Ich habe Zeit. → wenn ich Zeit habe
    A2_GAST|Arkadaşlarımızda kalıyoruz.|We’re staying with friends.|Wir schlafen bei Freunden.|unsere Freunde → bei unseren Freunden
    A2_LUST|Canım dondurma istiyor.|I feel like having ice cream.|Ich möchte ein Eis.|ein Eis → Lust auf ein Eis
    A2_BEGINN|Bir alıştırmayla başlıyoruz.|We start with an exercise.|Zuerst üben wir.|eine Übung → mit einer Übung beginnen
    B1_AUF|Otobüsü bekliyorum.|I’m waiting for the bus.|Worauf warte ich? Auf den Bus.|der Bus → auf den Bus warten
    B1_AN|Bir kursa katılıyorum.|I’m taking part in a course.|Ich mache bei einem Kurs mit.|ein Kurs → an einem Kurs teilnehmen
    B1_PREP|Sınava hazırlanıyorum.|I’m preparing for the exam.|Ich lerne für die Prüfung.|die Prüfung → sich auf die Prüfung vorbereiten
    B1_BITTE|Yenisini rica ediyorum.|I’m asking for a replacement.|Ich möchte Ersatz.|Ersatz → um Ersatz bitten
    B1_INTERESSE|Sayın yetkili, teklifinizle ilgileniyorum.|Dear Sir or Madam, I’m interested in your offer.|Ihr Angebot interessiert mich.|Ihr Angebot → sich für Ihr Angebot interessieren
    B1_WEIL|Yağmur yağdığı için evde kalıyorum.|I’m staying home because it’s raining.|Es regnet. Deshalb bleibe ich daheim.|Es regnet. → weil es regnet
    B1_DASS|Umarım bana yardım edebilirsiniz.|I hope you can help me.|Ich hoffe auf Ihre Hilfe.|Sie können helfen. → dass Sie helfen können
    B1_OB|Trenin çalışıp çalışmadığını merak ediyorum.|I wonder whether the train is running.|Fährt der Zug? Ich weiß es nicht.|Fährt der Zug? → ob der Zug fährt
    B1_ALS|Doğduğumda Bonn’da yaşıyorduk.|When I was born, we lived in Bonn.|Bei meiner Geburt wohnten wir in Bonn.|Ich wurde geboren. → als ich geboren wurde
    B1_SEIT|Bir yıldır burada yaşıyorum.|I’ve lived here for a year.|Vor einem Jahr bin ich hier eingezogen.|ein Jahr → seit einem Jahr
    B1_ZU|Daha erken gelmeye çalışıyorum.|I’m trying to come earlier.|Mein Ziel ist es, früher da zu sein.|Ich komme früher. → Ich versuche, früher zu kommen.
    B1_DAMIT|Beni anlayabilmen için yavaş konuşuyorum.|I speak slowly so you can understand me.|Du sollst mich verstehen. Deshalb rede ich langsam.|Du verstehst mich. → damit du mich verstehst
    B1_REL|Burada oturan adam bu.|This is the man who lives here.|Das ist der Mann. Er wohnt hier.|Der Mann wohnt hier. → der Mann, der hier wohnt
    B1_TROTZ|Yağmur yağıyor. Yine de dışarı çıkıyorum.|It’s raining. I’m going out anyway.|Auch bei Regen gehe ich raus.|Ich gehe raus. → Trotzdem gehe ich raus.
    B1_WUERDE|Daha uzun kalmak isterdim.|I’d like to stay longer.|Ich möchte länger bleiben.|Ich bleibe. → Ich würde gern bleiben.
    B1_UM|Bir işe başvuruyorum.|I’m applying for a job.|Ich möchte diese Stelle haben.|eine Stelle → sich um eine Stelle bewerben
    B1_VOR|Sonuçtan korkuyorum.|I’m afraid of the result.|Das Ergebnis macht mir Angst.|das Ergebnis → Angst vor dem Ergebnis
    B1_UEBER|Planı tartışıyoruz.|We’re discussing the plan.|Unser Thema ist der Plan.|der Plan → über den Plan diskutieren
    B1_AERGER|Arızaya sinirleniyorum.|The defect annoys me.|Der Defekt ärgert mich.|der Defekt → sich über den Defekt ärgern
    B1_LEIDEN|Alerjim var.|I suffer from an allergy.|Ich habe eine Allergie.|eine Allergie → an einer Allergie leiden
    B1_ACHTEN|Beslenmeme dikkat ediyorum.|I watch what I eat.|Ich achte darauf, was ich esse.|meine Ernährung → auf meine Ernährung achten
    B1_MITTEILEN|Kursun ne zaman başladığını söyler misiniz?|Could you tell me when the course starts?|Wann beginnt der Kurs?|Wann beginnt der Kurs? → …, wann der Kurs beginnt
    B1_AUSSTIEG|Birçok kişi trenden iniyor.|Many people get off the train.|Viele verlassen den Zug.|der Zug → aus dem Zug aussteigen
    B1_UMSTIEG|Trene biniyoruz.|We get on the train.|Wir gehen in den Zug.|der Zug → in den Zug einsteigen
    B1_DANK|Davet için teşekkür ederim.|Thank you for the invitation.|Danke für die Einladung.|die Einladung → sich für die Einladung bedanken
    B1_STELLE|Bonn’daki işi seçiyorum.|I choose the job in Bonn.|Ich nehme die Stelle in Bonn.|die Stelle → sich für die Stelle entscheiden
    B1_GESPRAECH|Yarınki görüşmeyi heyecanla bekliyorum.|I look forward to tomorrow’s meeting.|Morgen ist das Gespräch. Das freut mich.|das Gespräch → sich auf das Gespräch freuen
    B1_MUSEUM|Bir arkadaşımla buluşuyorum.|I’m meeting a friend.|Ich treffe einen Freund.|ein Freund → sich mit einem Freund treffen
    B1_SCHUTZ|Gözlük güneşten koruyor.|The glasses protect against the sun.|Die Sonne blendet mit der Brille weniger.|die Sonne → vor der Sonne schützen
    B1_KUEMMERN|Hastayla ilgileniyor.|She takes care of the patient.|Sie betreut den Patienten.|der Patient → sich um den Patienten kümmern
    B1_AUSKUNFT|Kurslarınız hakkında bilgi rica ediyorum.|I’d like information about your courses.|Ich möchte mehr über Ihre Kurse wissen.|Auskunft → um Auskunft bitten
    B1_FRAGEN|Kursun ne zaman başladığını soruyorum.|I’m asking when the course starts.|Wann beginnt der Kurs?|der Kursbeginn → nach dem Kursbeginn fragen
    B1_DENKEN|Kimliğini unutma lütfen.|Please remember your ID.|Vergiss deinen Ausweis nicht.|dein Ausweis → an deinen Ausweis denken
    B1_BESTANDEN|Başarından dolayı seni kutluyorum.|Congratulations on your success.|Glückwunsch zu deinem Erfolg!|dein Erfolg → zu deinem Erfolg gratulieren
    B1_TEAM|Planlamadan Lea sorumlu.|Lea is responsible for planning.|Lea muss planen.|die Planung → für die Planung verantwortlich sein
    B1_PFLICHT|Bir taslak üzerinde çalışıyoruz.|We’re working on a draft.|Wir erstellen einen Entwurf.|ein Entwurf → an einem Entwurf arbeiten
    B2_AB|Masraflara bağlı.|It depends on the costs.|Die Kosten entscheiden.|die Kosten → von den Kosten abhängen
    B2_IN|Geleceğe yatırım yapıyoruz.|We invest in the future.|Wir setzen Geld für die Zukunft ein.|die Zukunft → in die Zukunft investieren
    B2_ADJ|Yeni sözleşmeden memnunum.|I’m happy with the new contract.|Der neue Vertrag gefällt mir.|der neue Vertrag → mit dem neuen Vertrag
    B2_GEN|Grev yüzünden tren seferi iptal.|The train is cancelled because of the strike.|Es gibt einen Streik. Der Zug fährt nicht.|der Streik → wegen des Streiks
    B2_NOM|Okumak ona kolay geliyor.|Reading is easy for him.|Er kann leicht lesen.|lesen → das Lesen
    B2_ZWAR|Pahalı ama iyi.|It’s expensive but good.|Es kostet viel. Es ist aber gut.|teuer + gut → zwar teuer, aber gut
    B2_OBWOHL|Az vaktim olmasına rağmen geliyorum.|I’m coming even though I have little time.|Ich habe wenig Zeit. Trotzdem komme ich.|Ich habe wenig Zeit. → obwohl ich wenig Zeit habe
    B2_INDEM|Işığı kapatarak elektrik tasarrufu yapıyoruz.|We save electricity by turning off the light.|Wie sparen wir Strom? Wir schalten das Licht aus.|Wir schalten das Licht aus. → indem wir das Licht ausschalten
    B2_ANSICHT|Bence kurs daha geç başlamalı.|In my view the course should start later.|Ich finde, der Kurs sollte später beginnen.|Ich finde … → Meiner Ansicht nach …
    B2_REDE|Trenin zamanında olduğunu söylüyor.|He says the train is on time.|Er sagt „Der Zug ist pünktlich.“|„Der Zug ist pünktlich.“ → Er sagt, der Zug sei pünktlich.
    B2_KII|Fiyatı söyler misiniz lütfen?|Could you please tell me the price?|Wie viel kostet es bitte?|Können Sie …? → Könnten Sie bitte …?
    B2_ERSTATTUNG|Kurs ücretinin iadesini rica ediyorum.|I’m requesting a refund of the course fee.|Bitte zahlen Sie mir das Kursgeld zurück.|Erstattung → um Erstattung bitten
    B2_PASSIV|Başvuru inceleniyor.|The application is being reviewed.|Jemand prüft den Antrag.|Jemand prüft den Antrag. → Der Antrag wird geprüft.
    B2_ZUK|Başvuru internet üzerinden yapılmalı.|The application must be made online.|Man muss den Antrag online stellen.|Man muss den Antrag stellen. → Der Antrag ist zu stellen.
    B2_HAETTE|Bunu bilseydim gelirdim.|If I had known that, I would have come.|Ich wusste es nicht. Deshalb kam ich nicht.|Ich wusste es nicht. → Wenn ich es gewusst hätte, …
    B2_HIERMIT|Sayın yetkili, kursla ilgili şikâyetimi iletmek istiyorum.|Dear Sir or Madam, I wish to complain about the course.|Ich schreibe, weil ich mit dem Kurs unzufrieden bin.|der Kurs → sich über den Kurs beschweren
    B2_DAFUER|Daha çok kişinin katılabilecek olması bir avantaj.|One advantage is that more people could attend.|Ein Vorteil wäre eine größere Gruppe.|Ein Vorteil ist … → Dafür spricht, dass …
    B2_MANGEL|Ne yazık ki kurs yapılmadı.|Unfortunately the course was cancelled.|Der Kurs fand leider nicht statt.|ausfallen → Der Kurs ist ausgefallen.
    B2_FRIST|Lütfen en geç cuma günü yanıt verin.|Please reply by Friday at the latest.|Freitag ist der letzte Tag für Ihre Antwort.|Wann spätestens? → bis spätestens Freitag
    B2_OB|Kaydın hâlâ mümkün olup olmadığını bildirir misiniz?|Please let me know whether registration is still possible.|Kann ich mich noch anmelden?|Ist es möglich? → …, ob es möglich ist
    B2_WARTEN|Satıcı şikâyetimize karşılık veriyor.|The retailer responds to our complaint.|Wir haben uns beschwert. Der Händler reagiert.|die Beschwerde → auf die Beschwerde reagieren
    B2_ENTSCHULDIGEN|Hata için özür dileriz.|We apologise for the mistake.|Der Fehler tut uns leid.|der Fehler → sich für den Fehler entschuldigen
    B2_DAGEGEN|Yüksek fiyat bir dezavantaj.|The high price is a drawback.|Ein Nachteil ist der hohe Preis.|Ein Nachteil ist … → Dagegen spricht …
    B2_FAZIT|Son olarak bir öneride bulunmak istiyorum.|Finally, I’d like to make a suggestion.|Zum Schluss schlage ich etwas vor.|Zum Schluss … → Abschließend …
    B2_RECHNEN|Daha yüksek maliyet bekliyoruz.|We expect higher costs.|Wir erwarten, dass es teurer wird.|höhere Kosten → mit höheren Kosten rechnen
    B2_PLAN|Şirket destek almayı umuyor.|The company hopes for funding.|Die Firma hofft auf finanzielle Hilfe.|eine Förderung → auf eine Förderung hoffen
    C1_KONZ|Ucuz ama riskli.|It’s cheap but risky.|Es ist günstig. Es gibt aber ein Risiko.|billig + riskant → zwar billig, aber riskant
    C1_JE|Bekledikçe fiyat artıyor.|The longer we wait, the more expensive it gets.|Wir warten länger. Der Preis steigt.|länger warten → je länger …, desto teurer …
    C1_OHNE|Onu görmeden çıkıp gitti.|He left without us seeing him.|Er ging. Wir sahen ihn nicht.|Wir sahen ihn nicht. → ohne dass wir ihn sahen
    C1_ANSTATT|İtiraz etmek yerine sustu.|He remained silent instead of objecting.|Er widersprach nicht. Er sagte nichts.|Er widersprach nicht. → statt zu widersprechen
    C1_REL|Kitabı yayımlanan yazar sesli okuyor.|The author whose book came out is reading aloud.|Die Autorin liest vor. Ihr Buch ist erschienen.|ihr Buch → die Autorin, deren Buch …
    C1_BEZUG|Bahsettiğim şeylerin hepsi bunlar.|That’s everything I refer to.|Ich beziehe mich nur darauf.|Ich beziehe mich darauf. → alles, worauf ich mich beziehe
    C1_REDE|Başvurunun kabul edilebilir olduğunu vurguluyor.|He emphasises that the application is admissible.|Er betont „Der Antrag ist zulässig.“|„Der Antrag ist zulässig.“ → Er betont, der Antrag sei zulässig.
    C1_PART|Süreye mutlaka uyulmalı.|The deadline must be met.|Man muss die Frist einhalten.|Man muss die Frist beachten. → Die Frist ist zu beachten.
    C1_GEWESEN|Karar ertelendi.|The decision has been postponed.|Man hat den Beschluss verschoben.|Der Beschluss wird vertagt. → Der Beschluss ist vertagt worden.
    C1_MODAL|Uzun süre beklemek zorunda kaldık.|We had to wait a long time.|Wir mussten lange warten.|Wir mussten warten. → Wir haben warten müssen.
    C2_KAUM|O gider gitmez zil çaldı.|No sooner had he left than the bell rang.|Er ging. Sofort danach klingelte es.|Er ging. Gleich darauf … → Kaum war er fort, da …
    C2_VERGLEICH|Hiçbir şey bilmiyormuş gibi davrandı.|He acted as if he knew nothing.|Er spielte den Unwissenden.|Er tut so. → als wüsste er nichts
    C2_IRREAL|Kalsaydı öğrenirdi.|Had he stayed, he would have found out.|Er blieb nicht. Deshalb erfuhr er es nicht.|Wenn er geblieben wäre, … → Wäre er geblieben, hätte er …
    C2_GESCHWEIGE|Okumayı bile zor yapıyor, çeviri yapmak bir yana.|He can barely read, let alone translate.|Lesen fällt ihm schwer. Übersetzen erst recht.|kaum lesen → geschweige denn übersetzen
    C2_NICHT|Bunda özellikle yardımınızın payı var.|It worked thanks in no small part to your help.|Ihre Hilfe war ein wichtiger Grund für den Erfolg.|besonders dank … → nicht zuletzt dank …
    C2_KRAFT|Görevinin verdiği yetkiyle karar aldı.|She decided by virtue of her office.|Ihr Amt gab ihr das Recht zu entscheiden.|ihr Amt → kraft ihres Amtes
    C2_UNGEACHTET|Yasağa rağmen devam etti.|She continued despite the ban.|Es war verboten. Trotzdem machte sie weiter.|das Verbot → ungeachtet des Verbots
    C2_GEDENKEN|Köyün vefat edenlerini anıyoruz.|We honour the memory of the village’s dead.|Wir erinnern uns an die Toten des Dorfes.|die Verstorbenen → der Verstorbenen gedenken
    C2_KORRELAT|İşin inceliği doğru üslubu bulmakta.|The trick is to strike the right tone.|Es kommt auf den richtigen Ton an.|Worin besteht die Kunst? → Darin, den Ton zu treffen.
    C2_PASSIV|Kapı saatlerdir kilitliydi.|The door had been locked for hours.|Die Tür war schon seit Stunden zu.|Die Tür war verschlossen. → Die Tür ist verschlossen gewesen.
    """
}
