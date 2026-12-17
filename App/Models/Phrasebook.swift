import Foundation

struct Phrase: Identifiable {
  let scene: String
  let german: String
  let turkish: String
  let english: String
  var id: String { german }

  func translation(_ language: String) -> String {
    switch language {
    case "EN": return english
    case "DE": return ""
    default: return turkish
    }
  }

  static let starter = parse(source)
  private static func parse(_ source: String) -> [Level: [Phrase]] {
    var sets: [Level: [Phrase]] = [:]
    for line in source.split(separator: "\n") {
      let p = line.components(separatedBy: "|")
      guard p.count == 5, let level = Level(rawValue: p[0]) else { continue }
      sets[level, default: []].append(
        Phrase(scene: p[1], german: p[2], turkish: p[3], english: p[4]))
    }
    return sets
  }

  private static let source = """
    A1|Tanışma|Wie heißt du?|Adın ne?|What’s your name?
    A1|Tanışma|Ich heiße Deniz. Und Sie?|Adım Deniz. Ya sizin?|My name is Deniz. And yours?
    A1|Kasada|Darf ich bitte vor? Ich habe nur eine Sache.|Öne geçebilir miyim lütfen? Sadece bir şeyim var.|May I go ahead, please? I only have one item.
    A1|Kasada|Kann ich mit Karte zahlen?|Kartla ödeyebilir miyim?|Can I pay by card?
    A1|Randevu|Ich möchte bitte einen Termin.|Randevu almak istiyorum.|I’d like an appointment, please.
    A1|Randevu|Geht es auch am Freitag?|Cuma da olur mu?|Would Friday work too?
    A1|Randevu|Ich kann heute leider nicht kommen.|Ne yazık ki bugün gelemiyorum.|Unfortunately I can’t come today.
    A1|Mülakat|Ich arbeite gern mit Menschen.|İnsanlarla çalışmayı seviyorum.|I like working with people.
    A1|Mülakat|Ich kann am Montag anfangen.|Pazartesi başlayabilirim.|I can start on Monday.
    A1|İş yeri|Wo ist die Küche?|Mutfak nerede?|Where is the kitchen?
    A1|Yolda|Fährt dieser Bus zum Bahnhof?|Bu otobüs istasyona gider mi?|Does this bus go to the station?
    A1|Sınav|Können Sie das bitte wiederholen?|Lütfen tekrarlar mısınız?|Could you repeat that, please?
    A1|Sınav|Wie schreibt man das?|Bu nasıl yazılır?|How do you spell that?
    A1|Sınav|Bitte sprechen Sie langsam.|Lütfen yavaş konuşun.|Please speak slowly.
    A1|Günlük hayat|Ich hätte gern ein Glas Wasser.|Bir bardak su rica ediyorum.|I’d like a glass of water.
    A2|Tanışma|Es freut mich, Sie kennenzulernen.|Sizinle tanıştığıma memnun oldum.|Pleased to meet you.
    A2|Tanışma|Was denken Sie über Berlin?|Berlin hakkında ne düşünüyorsunuz?|What do you think about Berlin?
    A2|Kasada|Entschuldigung, darf ich kurz vor? Mein Bus kommt gleich.|Affedersiniz, öne geçebilir miyim? Otobüsüm birazdan gelecek.|Excuse me, may I go ahead? My bus is almost here.
    A2|Kasada|Könnte ich bitte den Bon haben?|Fişi alabilir miyim lütfen?|Could I have the receipt, please?
    A2|Randevu|Haben Sie diese Woche noch einen Termin frei?|Bu hafta boş randevunuz var mı?|Do you have any appointments left this week?
    A2|Randevu|Kann ich meinen Termin auf Dienstag verschieben?|Randevumu salıya erteleyebilir miyim?|Can I move my appointment to Tuesday?
    A2|Randevu|Am Vormittag passt es mir besser.|Öğleden önce bana daha uygun.|Mornings work better for me.
    A2|Mülakat|Ich habe ein Jahr im Verkauf gearbeitet.|Satışta bir yıl çalıştım.|I worked in sales for a year.
    A2|Mülakat|Wie sind die Arbeitszeiten?|Çalışma saatleri nasıl?|What are the working hours?
    A2|İş yeri|Kannst du mir kurz helfen?|Bana biraz yardım edebilir misin?|Can you help me for a moment?
    A2|İş yeri|Ich bin heute bis vier Uhr da.|Bugün saat dörde kadar buradayım.|I’m here until four today.
    A2|Yolda|Wo muss ich umsteigen?|Nerede aktarma yapmalıyım?|Where do I change?
    A2|Sınav|Wollen wir zusammen etwas planen?|Birlikte bir şey planlayalım mı?|Shall we plan something together?
    A2|Sınav|Ich bringe Getränke mit. Und du?|İçecekleri ben getiririm. Ya sen?|I’ll bring drinks. What about you?
    A2|Günlük hayat|Könnten Sie mein Paket annehmen?|Paketimi teslim alabilir misiniz?|Could you take in my parcel?
    B1|Tanışma|Wie lange leben Sie schon in Berlin?|Ne zamandır Berlin’de yaşıyorsunuz?|How long have you lived in Berlin?
    B1|Kasada|Würden Sie mich vorlassen? Ich muss gleich meinen Zug erwischen.|Öne geçmeme izin verir misiniz? Trenime yetişmem gerek.|Would you let me go first? I need to catch my train.
    B1|Kasada|Ich glaube, dieser Artikel wurde zweimal berechnet.|Sanırım bu ürün iki kere hesaba katıldı.|I think this item was charged twice.
    B1|Randevu|Ich rufe an, weil ich einen Termin vereinbaren möchte.|Randevu almak istediğim için arıyorum.|I’m calling to make an appointment.
    B1|Randevu|Wäre es möglich, den Termin um eine Woche zu verschieben?|Randevuyu bir hafta ertelemek mümkün mü?|Could we postpone the appointment by a week?
    B1|Randevu|Falls jemand absagt, können Sie mich gern anrufen.|Birisi iptal ederse beni arayabilirsiniz.|Feel free to call me if anyone cancels.
    B1|Mülakat|Ich habe mich beworben, weil mir die Arbeit im Team gefällt.|Ekip çalışmasını sevdiğim için başvurdum.|I applied because I enjoy teamwork.
    B1|Mülakat|Zu meinen Aufgaben gehörte auch der Kundenkontakt.|Müşterilerle iletişim de görevlerim arasındaydı.|My duties included customer contact.
    B1|Mülakat|Wann kann ich mit einer Antwort rechnen?|Ne zaman bir yanıt bekleyebilirim?|When can I expect a reply?
    B1|İş yeri|Könntest du am Freitag meine Schicht übernehmen?|Cuma vardiyamı üstlenebilir misin?|Could you cover my shift on Friday?
    B1|İş yeri|Sobald ich fertig bin, gebe ich dir Bescheid.|Bitirir bitirmez sana haber veririm.|I’ll let you know as soon as I finish.
    B1|Sınav|Ich schlage vor, dass wir die Aufgaben aufteilen.|Görevleri paylaşmamızı öneriyorum.|I suggest we divide up the tasks.
    B1|Sınav|Damit bin ich einverstanden. Was fehlt uns noch?|Buna katılıyorum. Başka ne eksiğimiz var?|I agree. What else do we need?
    B1|Sınav|Dazu möchte ich ein Beispiel aus meinem Alltag nennen.|Bununla ilgili günlük hayatımdan bir örnek vermek istiyorum.|I’d like to give an example from my daily life.
    B1|Günlük hayat|Könnten Sie mir sagen, an wen ich mich wenden soll?|Kime başvurmam gerektiğini söyleyebilir misiniz?|Could you tell me whom to contact?
    B2|Kasada|Würde es Ihnen etwas ausmachen, mich mit diesem einen Artikel vorzulassen?|Bu tek ürünle öne geçmeme izin vermenizin sakıncası olur mu?|Would you mind letting me go ahead with this one item?
    B2|Kasada|Auf dem Preisschild stand ein anderer Betrag. Könnten Sie das überprüfen?|Etikette farklı bir tutar vardı. Kontrol eder misiniz?|The price tag showed a different amount. Could you check?
    B2|Randevu|Könnten Sie mich auf die Warteliste setzen, falls kurzfristig ein Termin frei wird?|Son anda bir yer açılırsa beni bekleme listesine alabilir misiniz?|Could you put me on the waiting list in case a slot opens up at short notice?
    B2|Randevu|Da sich zwei Termine überschneiden, würde ich unser Gespräch gern vorverlegen.|İki randevum çakıştığı için görüşmemizi öne almak isterim.|As two appointments overlap, I’d like to move our meeting forward.
    B2|Randevu|Ich wäre Ihnen dankbar, wenn Sie mir die Änderung schriftlich bestätigen könnten.|Değişikliği yazılı olarak onaylarsanız memnun olurum.|I’d appreciate written confirmation of the change.
    B2|Mülakat|Was mich an der Stelle besonders reizt, ist der direkte Kundenkontakt.|Pozisyonda beni özellikle cezbeden şey müşterilerle doğrudan iletişim.|What appeals to me most about the role is working directly with customers.
    B2|Mülakat|In meiner bisherigen Tätigkeit war ich für die Einarbeitung neuer Kollegen zuständig.|Önceki görevimde yeni çalışanların işe uyumundan sorumluydum.|In my previous role I was responsible for onboarding new colleagues.
    B2|Mülakat|Wie würden Sie die Zusammenarbeit im Team beschreiben?|Ekipteki iş birliğini nasıl tanımlarsınız?|How would you describe collaboration within the team?
    B2|İş yeri|Bevor wir eine Zusage machen, sollten wir die Lieferfrist prüfen.|Söz vermeden önce teslim süresini kontrol etmeliyiz.|Before making a commitment, we should check the delivery time.
    B2|İş yeri|Für die entstandenen Unannehmlichkeiten möchte ich mich entschuldigen.|Yaşanan aksaklıklar için özür dilemek istiyorum.|I’d like to apologise for the inconvenience caused.
    B2|İş yeri|Als Ausgleich bieten wir Ihnen eine kostenlose Ersatzlieferung an.|Telafi için ücretsiz bir yedek gönderim öneriyoruz.|As compensation, we offer a free replacement delivery.
    B2|Sınav|Darf ich kurz auf Ihren letzten Punkt eingehen?|Son değindiğiniz noktaya kısaca dönebilir miyim?|May I briefly address your last point?
    B2|Sınav|Einerseits spart man Zeit, andererseits fehlt der persönliche Austausch.|Bir yandan zaman kazanılıyor, diğer yandan yüz yüze iletişim eksik kalıyor.|On the one hand it saves time, but on the other there is less personal interaction.
    B2|Sınav|Wie wäre es, wenn wir zunächst einen Kompromiss suchen würden?|Önce bir uzlaşma yolu arasak nasıl olur?|How about trying to find a compromise first?
    B2|Sınav|Zusammenfassend lässt sich sagen, dass die Vorteile überwiegen.|Özetle avantajların ağır bastığı söylenebilir.|In summary, the benefits outweigh the drawbacks.
    C1|Kasada|Dürfte ich ausnahmsweise vor, sofern die anderen Wartenden einverstanden sind?|Diğer bekleyenler de kabul ederse bu seferlik öne geçebilir miyim?|Could I go first just this once, provided the others in the queue agree?
    C1|Randevu|Sollte sich kurzfristig eine Lücke ergeben, wäre ich zeitlich flexibel.|Son anda bir boşluk oluşursa saat konusunda esneğim.|If a slot opens up at short notice, I can be flexible.
    C1|Randevu|Aufgrund einer unvorhergesehenen Verpflichtung muss ich um einen Ersatztermin bitten.|Beklenmedik bir yükümlülük nedeniyle yeni bir randevu rica etmeliyim.|An unforeseen commitment means I need to request an alternative appointment.
    C1|Mülakat|An dieser Position schätze ich vor allem den Gestaltungsspielraum.|Bu pozisyonda özellikle inisiyatif alanına değer veriyorum.|What I value most in this position is the scope to shape it.
    C1|Mülakat|Inwiefern könnte ich meine Erfahrung in der Prozessoptimierung hier einbringen?|Süreç iyileştirme deneyimimi burada nasıl değerlendirebilirim?|To what extent could I contribute my experience in process improvement here?
    C1|Mülakat|Woran würden Sie nach sechs Monaten festmachen, ob ich erfolgreich bin?|Altı ay sonra başarılı olup olmadığımı hangi ölçütlere göre belirlersiniz?|What would you use to gauge my success after six months?
    C1|İş yeri|Damit wir nicht aneinander vorbeireden, würde ich die Zuständigkeiten gern klären.|Birbirimizi yanlış anlamamak için sorumlulukları netleştirmek isterim.|To avoid talking at cross purposes, I’d like to clarify responsibilities.
    C1|İş yeri|Die Frist lässt sich nur halten, sofern die Freigabe heute erfolgt.|Süreye ancak bugün onay verilirse uyabiliriz.|We can only meet the deadline if approval comes through today.
    C1|İş yeri|So nachvollziehbar Ihr Einwand ist, er ändert nichts an der Rechtslage.|İtirazınız anlaşılır olsa da hukuki durumu değiştirmiyor.|Understandable as your objection is, it does not change the legal situation.
    C1|Sınav|Der Grafik lässt sich entnehmen, dass die Nachfrage erheblich schwankt.|Grafikten talebin önemli ölçüde dalgalandığı anlaşılıyor.|The chart indicates that demand fluctuates considerably.
    C1|Sınav|Bei näherer Betrachtung erweist sich diese Annahme als voreilig.|Yakından bakıldığında bu varsayımın aceleci olduğu görülüyor.|On closer inspection this assumption proves premature.
    C1|Sınav|Dem ließe sich entgegenhalten, dass die Stichprobe zu klein ist.|Buna karşı örneklemin çok küçük olduğu ileri sürülebilir.|One could counter that the sample is too small.
    C1|Sınav|Ausschlaggebend ist für mich weniger der Preis als die Qualität.|Benim için belirleyici olan fiyattan çok kalite.|For me, quality matters more than price.
    C1|Günlük hayat|Ich würde gern wissen, worauf sich die Nachzahlung im Einzelnen bezieht.|Ek ödemenin ayrıntılı olarak neye dayandığını öğrenmek isterim.|I’d like to know exactly what the additional charge covers.
    C1|Günlük hayat|Wären Sie so freundlich, mir die Berechnung aufzuschlüsseln?|Hesaplamayı benim için kalem kalem açıklar mısınız?|Would you kindly break down the calculation for me?
    C2|Kasada|Ich möchte mich keineswegs vordrängeln. Wäre es ausnahmsweise in Ordnung, wenn ich kurz vorgehe?|Kesinlikle kaynak yapmak istemem. Bu seferlik öne geçsem uygun olur mu?|I don’t mean to cut in. Would it be all right if I went ahead just this once?
    C2|Randevu|Ließe sich der Termin ohne größeren Aufwand vorziehen, käme mir das sehr gelegen.|Randevu fazla zahmet olmadan öne alınabilirse bu bana çok uygun olur.|It would suit me very well if the appointment could be moved forward without much trouble.
    C2|Randevu|Ehe wir uns auf einen Zeitpunkt festlegen, möchte ich Rücksprache halten.|Bir saat belirlemeden önce danışmak istiyorum.|Before we settle on a time, I’d like to consult the others.
    C2|Mülakat|Was die Stelle für mich auszeichnet, ist das Zusammenspiel von Eigenverantwortung und fachlichem Austausch.|Bu pozisyonu benim için özel kılan, bireysel sorumlulukla mesleki paylaşımın birlikteliği.|What sets the role apart for me is the combination of autonomy and professional exchange.
    C2|Mülakat|Mir wäre daran gelegen, nicht nur punktuell, sondern auf Dauer Verantwortung zu übernehmen.|Sadece belirli durumlarda değil, uzun vadede sorumluluk almak isterim.|I’m keen to take responsibility on a lasting basis, beyond individual tasks.
    C2|Mülakat|Woran ist die Umsetzung bislang gescheitert, wenn ich so direkt fragen darf?|Açıkça sormama izin verirseniz uygulama şimdiye kadar neye takıldı?|What has prevented implementation so far, if I may be so direct?
    C2|İş yeri|Bei aller Wertschätzung für den Entwurf kann ich ihn in dieser Form nicht mittragen.|Taslağı takdir etmekle birlikte bu haliyle destekleyemem.|For all my appreciation of the draft, I cannot endorse it in its present form.
    C2|İş yeri|Die Tragweite dieser Entscheidung dürfte sich erst im Nachhinein ermessen lassen.|Bu kararın kapsamı muhtemelen ancak sonradan anlaşılabilecek.|The full implications of this decision will probably only become apparent in retrospect.
    C2|İş yeri|Es wäre wenig gewonnen, würden wir das Problem lediglich verlagern.|Sorunu yalnızca başka yere taşırsak pek bir şey kazanmayız.|Little would be gained by simply shifting the problem elsewhere.
    C2|Sınav|Der vermeintliche Widerspruch löst sich auf, sobald man die Begriffe präzisiert.|Kavramlar netleştirilince görünürdeki çelişki ortadan kalkıyor.|The apparent contradiction dissolves once the terms are defined precisely.
    C2|Sınav|So bestechend die These klingt, sie hält einer genaueren Prüfung kaum stand.|Tez kulağa çok ikna edici gelse de ayrıntılı incelemeye pek dayanmıyor.|Compelling as the thesis sounds, it hardly stands up to close scrutiny.
    C2|Sınav|Hier gilt es, zwischen Korrelation und Kausalität zu unterscheiden.|Burada ilişki ile nedenselliği ayırmak gerekir.|Here one must distinguish between correlation and causation.
    C2|Sınav|Diese Lesart greift meines Erachtens zu kurz.|Bu yorumun yetersiz kaldığını düşünüyorum.|In my view this interpretation falls short.
    C2|Günlük hayat|Ich möchte es nicht darauf ankommen lassen, dass die Frist ungenutzt verstreicht.|Süreyi değerlendirmeden kaçırma riskini almak istemiyorum.|I don’t want to risk letting the deadline pass unused.
    C2|Günlük hayat|Es steht Ihnen selbstverständlich frei, das Angebot auszuschlagen.|Elbette teklifi geri çevirmekte özgürsünüz.|You are of course free to decline the offer.
    """
}

extension Phrase {
  /// Each new pair uses two different communicative settings. German course
  /// titles are quoted verbatim even in the translations.
  static func newPair(_ track: Track, day: Int) -> [Phrase] {
    guard day > 0 else { return [] }
    let frames = patterns[track.level] ?? []
    guard frames.count >= 2 else { return [] }
    let cities = [
      "Hamburg", "Mainz", "Leipzig", "Bonn", "Wien", "Berlin", "Dresden", "München", "Kiel", "Köln",
      "Lübeck", "Bremen", "Ulm", "Potsdam", "Zürich", "Düsseldorf", "Aachen", "Hannover", "Rostock",
    ]
    let index = day - 1
    let fields = DailyCourse.subjects(track)
    let first = index % frames.count
    let second = (first + frames.count / 2) % frames.count
    let time = (index + index / 12) % 12
    let at = ["de", "da", "da", "de", "de", "te", "te", "te", "da", "de", "de", "da"][time]
    let until = ["e", "a", "a", "e", "ye", "e", "e", "e", "ya", "ye", "e", "a"][time]
    func fill(_ text: String) -> String {
      text.replacingOccurrences(of: "%’te", with: "%’" + at)
        .replacingOccurrences(of: "%’e kadar", with: "%’" + until + " kadar")
        .replacingOccurrences(of: "#", with: cities[index % cities.count])
        .replacingOccurrences(of: "*", with: fields[(index + index / fields.count) % fields.count])
        .replacingOccurrences(of: "%", with: String(8 + time))
        .replacingOccurrences(of: "$", with: String(2 + index % 17))
    }
    return [first, second].map { i in
      let p = frames[i]
      return Phrase(
        scene: p.scene, german: fill(p.german), turkish: fill(p.turkish), english: fill(p.english))
    }
  }

  private static let patterns = parse(
    """
    A1|Randevu|Ist um % Uhr noch etwas frei?|Saat % için boş yer var mı?|Is there a slot at %:00?
    A1|Yolda|Wann fährt der Zug nach #?|# treni ne zaman kalkıyor?|When does the train to # leave?
    A1|Kasada|Ich habe nur $ Euro dabei.|Yanımda sadece $ avro var.|I only have $ euros with me.
    A1|İş yeri|Meine Pause ist um % Uhr.|Molam saat %’te.|My break is at %:00.
    A1|Tanışma|Kommst du auch aus #?|Sen de # şehrinden misin?|Are you from # too?
    A1|Sınav|Mein Thema ist heute „*“.|Bugünkü konum “*”.|My topic today is “*”.
    A1|Günlük hayat|Ich brauche noch $ Brötchen.|$ küçük ekmeğe daha ihtiyacım var.|I need $ more bread rolls.
    A1|Mülakat|Ich suche Arbeit in #.|# şehrinde iş arıyorum.|I’m looking for work in #.
    A2|Randevu|Kann ich morgen um % Uhr vorbeikommen?|Yarın saat %’te uğrayabilir miyim?|Can I come by tomorrow at %:00?
    A2|Kasada|Haben Sie Wechselgeld für $ Euro?|$ avro için bozuğunuz var mı?|Do you have change for $ euros?
    A2|Yolda|Ich möchte nach #. Wo kaufe ich die Fahrkarte?|# şehrine gitmek istiyorum. Bileti nereden alabilirim?|I want to go to #. Where do I buy a ticket?
    A2|İş yeri|Kannst du bis % Uhr hierbleiben?|Saat %’e kadar burada kalabilir misin?|Can you stay here until %:00?
    A2|Sınav|Im Kurs sprechen wir heute über „*“.|Bugün kursta “*” konusunu konuşuyoruz.|Today in class we’re discussing “*”.
    A2|Mülakat|Meine letzte Stelle war in #.|Son işim # şehrindeydi.|My last job was in #.
    A2|Günlük hayat|Ich möchte einen Tisch für $ Personen reservieren.|$ kişilik bir masa ayırtmak istiyorum.|I’d like to book a table for $ people.
    A2|Tanışma|Wie lange wohnst du schon in #?|Ne zamandır # şehrinde oturuyorsun?|How long have you lived in #?
    B1|Randevu|Da ich bis % Uhr arbeite, brauche ich einen späteren Termin.|Saat %’e kadar çalıştığımdan daha geç bir randevuya ihtiyacım var.|I work until %:00, so I need a later appointment.
    B1|İş yeri|Wer übernimmt die Vertretung in #, wenn ich im Urlaub bin?|Ben tatildeyken # şehrinde yerime kim bakacak?|Who will cover for me in # while I’m on holiday?
    B1|Sınav|Zum Thema „*“ würde ich gern deine Meinung hören.|“*” konusunda fikrini duymak isterim.|I’d like to hear your opinion on “*”.
    B1|Kasada|Könnten Sie nachsehen, warum ich $ Euro mehr bezahlen soll?|Neden $ avro fazla ödemem gerektiğini kontrol eder misiniz?|Could you check why I’m being asked to pay $ euros more?
    B1|Mülakat|Für die Stelle würde ich auch nach # umziehen.|Bu iş için # şehrine taşınmayı da düşünürüm.|I’d be willing to move to # for the job.
    B1|Günlük hayat|Wäre es für dich in Ordnung, wenn wir uns erst um % Uhr treffen?|Ancak saat %’te buluşsak senin için uygun olur mu?|Would it be all right if we met at %:00 instead?
    B1|Yolda|Können Sie mir sagen, ob dieser Zug in # hält?|Bu trenin # şehrinde durup durmadığını söyleyebilir misiniz?|Could you tell me whether this train stops in #?
    B1|İş yeri|Wir brauchen noch $ Tage, um den Auftrag abzuschließen.|İşi tamamlamak için $ güne daha ihtiyacımız var.|We need $ more days to finish the order.
    B2|Randevu|Sollte der Termin um % Uhr noch verfügbar sein, würde ich ihn gern wahrnehmen.|Saat % randevusu hâlâ boşsa almak isterim.|If the %:00 slot is still available, I’d like to take it.
    B2|Mülakat|Welche Entwicklungsmöglichkeiten bietet der Standort #?|# şubeniz hangi gelişim olanaklarını sunuyor?|What development opportunities does the # branch offer?
    B2|Kasada|Laut Angebot müsste der Gesamtbetrag um $ Euro niedriger ausfallen.|Kampanyaya göre toplam tutarın $ avro daha düşük olması gerekiyor.|According to the offer, the total should be $ euros lower.
    B2|İş yeri|Ich würde das Thema „*“ gern auf die Tagesordnung setzen.|“*” konusunu gündeme eklemek istiyorum.|I’d like to put “*” on the agenda.
    B2|Sınav|Am Beispiel von # lässt sich dieser Zusammenhang gut erklären.|Bu ilişki # örneği üzerinden iyi açıklanabilir.|This connection can be explained using # as an example.
    B2|İş yeri|Bis % Uhr benötige ich eine verbindliche Rückmeldung, damit wir planen können.|Plan yapabilmemiz için saat %’e kadar kesin bir yanıt almam gerekiyor.|I need a firm answer by %:00 so that we can plan.
    B2|Günlük hayat|Aufgrund der Verspätung habe ich meinen Anschluss in # verpasst.|Gecikme nedeniyle # şehrinde aktarmamı kaçırdım.|Because of the delay I missed my connection in #.
    B2|Sınav|Darf ich die Diskussion über „*“ kurz zusammenfassen?|“*” hakkındaki tartışmayı kısaca özetleyebilir miyim?|May I briefly summarise the discussion on “*”?
    C1|Sınav|In der Debatte um „*“ kommt ein Aspekt meines Erachtens zu kurz.|“*” tartışmasında bence bir husus yeterince ele alınmıyor.|One aspect of the debate on “*” is being overlooked, in my view.
    C1|Mülakat|Wie eng ist die Stelle mit der Niederlassung in # verzahnt?|Pozisyon # şubesiyle ne kadar bağlantılı?|How closely is this role linked to the branch in #?
    C1|İş yeri|Angesichts der Verzögerung halte ich eine Fristverlängerung um $ Tage für angemessen.|Gecikmeyi göz önüne alarak süreyi $ gün uzatmayı uygun buluyorum.|Given the delay, I consider a $-day extension reasonable.
    C1|Randevu|Unter der Voraussetzung, dass wir pünktlich beginnen, könnte ich es um % Uhr einrichten.|Zamanında başlarsak saat % benim için uygun.|Provided we start promptly, I could make %:00 work.
    C1|Günlük hayat|Inwiefern ist die Regelung auch auf # übertragbar?|Bu düzenleme # şehrine ne ölçüde uyarlanabilir?|To what extent can this provision also be applied to #?
    C1|Sınav|Im Folgenden werde ich zwei Positionen zum Thema „*“ gegenüberstellen.|Şimdi “*” konusunda iki görüşü karşılaştıracağım.|I’ll now contrast two positions on “*”.
    C1|Kasada|Aus dem Beleg geht nicht hervor, worauf der Aufschlag von $ Euro beruht.|$ avroluk ek ücretin nedeni fişte belirtilmiyor.|The receipt doesn’t explain the surcharge of $ euros.
    C1|İş yeri|Über die in # getroffene Vereinbarung sollten wir das Team zeitnah informieren.|# şehrinde yapılan anlaşmayı ekibe kısa sürede bildirmeliyiz.|We should brief the team promptly on the agreement reached in #.
    C2|Sınav|Wer die Kontroverse um „*“ darauf reduziert, verkennt ihre Tragweite.|“*” tartışmasını buna indirgeyenler konunun kapsamını gözden kaçırıyor.|Reducing the controversy over “*” to that misses its significance.
    C2|İş yeri|Die in # erzielte Einigung steht und fällt mit der Finanzierung.|# şehrinde varılan uzlaşma tamamen finansmana bağlı.|The agreement reached in # hinges on funding.
    C2|Randevu|Käme Ihnen ein Gespräch um % Uhr gelegen, würde ich mir den Zeitraum freihalten.|Saat %’te bir görüşme size uygunsa o zamanı boş bırakırım.|If a meeting at %:00 suited you, I would keep that slot free.
    C2|Mülakat|Welche Befugnisse wären mit der Leitung des Standorts # im Einzelnen verbunden?|# şubesinin yönetimi tam olarak hangi yetkileri içerir?|Which specific powers would come with managing the # branch?
    C2|Kasada|Könnten Sie mir erläutern, wie sich die Differenz von $ Euro erklärt?|$ avroluk farkın nedenini açıklayabilir misiniz?|Could you explain the discrepancy of $ euros?
    C2|Günlük hayat|Ob sich das in # bewährte Vorgehen andernorts durchsetzt, bleibt abzuwarten.|# şehrinde işe yarayan yöntemin başka yerlerde benimsenip benimsenmeyeceği zamanla görülecek.|It remains to be seen whether the approach proven in # catches on elsewhere.
    C2|Sınav|Das Schlagwort „*“ bedarf zunächst einer begrifflichen Eingrenzung.|Öncelikle “*” ifadesinin kavramsal sınırlarını çizmek gerekiyor.|The term “*” first needs to be defined more precisely.
    C2|İş yeri|Wäre uns mit einem Aufschub um $ Tage tatsächlich gedient?|$ günlük bir erteleme gerçekten işimize yarar mı?|Would a delay of $ days really help us?
    """)
}
