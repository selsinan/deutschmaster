# MitKarte · Mit Karte, bitte!

SwiftUI ile iPhone için hazırlanmış Türkçe, İngilizce ve Almanca arayüzlü Almanca sınav çalışma uygulaması. Minimum iOS 17. İçerik bağımsız alıştırmalardan oluşur. Resmî deneme, seviye tespiti ve geçme puanı tahmini sunmaz.

## 0.2 test sürümüne geçiş

Xcode’u kapatın. Eski simülatörü silmeden proje klasöründe çalıştırın.

```sh
cd ~/Desktop/deutschmaster
git status --short --branch
git pull --ff-only && open DeutschMaster.xcodeproj
```

Bu adımlar `codex/ios-test` dalı içindir. Git yerel proje değişiklikleri yüzünden durursa önce farkı `git diff -- DeutschMaster.xcodeproj/project.pbxproj` ile kontrol edin. Yalnız bu dosyanın yerel ayarlarını saklamak için `git stash push -m "Xcode yerel ayarları" -- DeutschMaster.xcodeproj/project.pbxproj` kullanıp tekrar çekin. Saklanan ayarlar kendiliğinden geri gelmez. İmzalama için gerekiyorsa aşağıdaki yerel yapılandırmayı kullanın.

Xcode’da **DeutschMaster** şeması ve daha önce kullandığınız iPhone simülatörüyle ⌘R yapın. Ana ekranda **MitKarte** görünecek. Varsayılan uygulama kimliği, kitapçık dizini ve çalışma kayıtlarının anahtarları korunuyor. Başka bir Bundle ID, başka bir simülatör veya uygulamayı silip kurmak mevcut verilere erişimi değiştirir. Güncellemeden sonraki ilk açılışta **Türkçe**, **English** veya **Deutsch** seçip ilerleyin. Yeni kullanıcılar tanıtımı izleyebilir veya **Doğrudan seviyemi seç** ile geçebilir.

## Kelime listeleri ve deyimler

Hayat ve Sınav → Kartlar → Kelime listeleri üzerinden tek kaynak seçebilir veya **Tüm listeleri indir** ile on PDF’yi sırayla indirebilirsiniz. Bağlantı çalışmazsa **Dosyalar’dan PDF seç** ile özgün dosya adlarını koruyarak birden çok belge seçebilirsiniz. İçerik için ilk indirme gerekir. PDF’ler ve çıkarılan dizin bu cihazda saklanır. Hesaba kaydettiğiniz kartlar ve çalışma geçmişi normal eşitleme ayarlarını izler.

- telc Einfach gut! A1 ve B1 alfabetik, A2.1 İngilizce, A2.2, B1.1 ve B1.2 Türkçe listeleri ayrı açılır. B2’de Einfach besser 400 ve 500, B1’de ayrıca VHS-Lernportal bulunur.
- Goethe DTZ A2–B1 karma bir kaynaktır. Buradan seçtiğiniz kelimeyi kart düzenleyicide uygun seviyeye ekleyebilirsiniz.
- Diğer kaynaklarda anlamı bulunan kartlar seçili seviye ve alt seviyelerde çalışma havuzuna katılır. Kişisel kartlara öncelik verilir. Günün mevcut beşlisi değişmez.
- PDF düzeni değişirse sütunlar veya satırlar eksik ya da yanlış ayrılabilir. Liste içinde PDF’yi açıp kontrol edin. Almanca listelerde yerel sözlükte bulunmayan kelimelere kendiniz anlam ekleyebilirsiniz. İngilizce anlam, Türkçe karşılık yoksa varsayılan olarak gösterilir.

Oyunlar → Synonyme & Deyimler içinde **Tümünü gör** ile seçili seviyedeki ifadeleri arayabilir, örnekleri dinleyebilirsiniz. Bu içerik uygulamayla birlikte gelir. Seviyeler öğrenme amaçlı yaklaşık gruplardır. Yakın anlamlar her bağlamda birbirinin yerine geçmez.

## İki kişi için başlangıç

1. **B2 → telc Deutsch** yolunda kurs iptali, mahalle trafiği ve spor kulübü üyeliği çalışılır.
2. **B2 → Deutsch-Test für den Beruf B2** yolunda vardiya devri, kurum içi eğitim ve ürün şikâyeti çalışılır. Kayıt belgesindeki tam sınav adını kontrol edin. DTB B2 ve telc Deutsch B2+ Beruf farklı sınavlardır.
3. Bugün ekranındaki menüden senaryoyu değiştirin. Rota değiştirildiğinde kelimeler, yazı taslakları ve ilerleme ayrı tutulur. Aynı cihazda aynı misafir rotasını kullanan iki kişi aynı veriyi görür.
4. A1–C2 arasında her rotada ilk gün 15 okuma metni, 15 diyalog, 15 kısa dinleme ve 17 veya 18 yazma görevi açılır. Her bölümde ertesi günden itibaren günde bir alıştırma eklenir. B2 genel ve B2 mesleki içerikleri ayrıdır. Bazı sınavlar aynı seviyenin materyallerini paylaşır.
5. **Alıştırmalar** ile eski metinlere dönün. **Yeniden dene** aynı görevi sıfırlar. Yazmada son dolu metni **Önceki taslak** altında bulabilirsiniz. **Öğrendim** seçilen görevi yalnız o bölümde arşivler. **Öğrendiklerim → Geri al** ile tekrar açabilirsiniz.
6. **Bugün** veya **Hayat ve Sınav** içinden **Kalıp cümleler** bölümünü açın. Her seviyede 15 başlangıç cümlesi, sonraki her gün iki örnek ve önceki günlerin listesi bulunur. Duruma göre süzebilir, Türkçe, İngilizce ve Almanca arayabilir, Almanca seslendirmeyi dinleyebilirsiniz.

Günlük içerik, rotanın ilk kullanımından itibaren cihazın yerel takvimine göre çevrimdışı açılır. Konular, cümle yapıları, koşullar ve görevler önceden hazırlanmış örneklerden birleşir. İlerleyen günlerde aynı yapılar tekrar karşınıza çıkabilir. Sprechen ekranında sınav başlıklarının altında **Günlük senaryolar** bulunur.

### Günlük 25 dakikalık örnek

- **5 dakika** — Günün kartlarında artikeli veya fiil biçimini, ardından bağlamdaki boşluğu çözün. Son olarak anlamından Almancayı hatırlayın. Hataları aynı gün “Yanlışları tekrarla” ile yeniden çağırın.
- **7 dakika** — Lesen sorusunda kararı değiştiren şartı işaretleyin. Metne basılı tutup “Kartlara ekle” seçin. Hören metnini yanıtlamadan önce dinleyin ve tarih, kişi veya istisnayı not alın.
- **8 dakika** — İstenen maddelere göre kendi metninizi yazın. Kontrol listesindeki her maddeye metinde kanıt bulun.
- **5 dakika** — Sprechen’de bir konu seçin. Almanca anlatın, iki takip sorusunu yanıtlayın. Geri bildirimdeki öneriyi uygulayarak aynı konuyu tekrar deneyin.

Günün beş kartı seçilen düzeyden veya daha alt düzeylerden gelir. Önceliği henüz karşılaşmadığınız kelimeler alır. Yeterli yeni kelime yoksa tekrarlar da gösterilir. Havuzda beşten az uygun kart kaldığında yalnız kalanlar görünür. Üst düzeyden kendiniz eklediğiniz kelimeler kişisel destede çalışılabilir. **Kartlar → Aktif tekrar** zamanı gelen kartları öne alır. Kart tekrarında dört hatırlama derecesi ve FSRS-5 ağırlıklarıyla kişisel aralık hesaplanır. Yanlış kart turun sonuna gider. Eski oyunların ilk doğru yanıtı ertesi güne planlanır. Gramer hataları ayrı bir kuyrukta 1, 3, 7 ve 14 günlük aralıklarla farklı cümlelerde tekrar edilir. Arşivlenen kartlar günlük liste oluşturulurken dışarıda kalır. Çekim oyununda yeni tur yalnız fiillerden seçilir.

Tekrar yaklaşımının dayandığı çalışmalar [Roediger ve Karpicke, 2006](https://doi.org/10.1111/j.1467-9280.2006.01693.x) ve [Cepeda ve ark., 2006](https://doi.org/10.1037/0033-2909.132.3.354). Güncel sınav kitapçıklarını [telc](https://www.telc.net/) ve [BAMF](https://www.bamf.de/) üzerinden ayrıca kontrol edin. Bu bağlantıların içeriği geliştirme ortamında canlı olarak doğrulanamadı.

## Hören · Karşılıklı diyaloglar

**Bugün → Hören** veya **Hayat ve Sınav → Hören** yolunu açın. **Diyaloglar** ve **Kısa kayıtlar** ayrı listeler kullanır. **Alıştırmalar** ile başka bir başlık seçin veya **Öğrendiklerim** ile arşivi açın.

| Rota | Her diyalogun altındaki sorular | Sınav temposunda tam dinleme |
| --- | --- | --- |
| A1 | 2 adet a/b/c | 2 |
| A2 | 5 kişiyi 8 seçenekle eşleştirme | 2 |
| telc Deutsch B1 | 5 doğru–yanlış | 2 |
| telc Deutsch B2 | Radyo röportajı ve 10 doğru–yanlış | 1 |
| Deutsch-Test für den Beruf B2 | İş yeri konuşması, 1 doğru–yanlış ve 1 a/b/c | 1 |
| telc Deutsch B2+ Beruf | Aynı iş yeri kayıtlarına 2 adet a/b/c | 1 |
| DTZ A2–B1 ve Goethe B1/B2 | 1 doğru–yanlış ve 1 a/b/c | 1 |
| C1–C2 | Görüş ve çıkarım odaklı 3 adet a/b/c | 1 |

Temel kütüphanede 70 özgün diyalog var. Günlük diyaloglar bu sayıya eklenir. Genel B2’de telc Deutsch B2 Übungstest 1, Hörverstehen Teil 2 örnek alınmıştır. DTB’de Deutsch-Test für den Beruf B2 Modelltest, Hören Teil 1’deki üç konuşmanın her biri için kullanılan soru çifti tek tek çalışılır. Diğer rotalarda da seçilen soru türleriyle kısa alıştırmalar yapılır. Tam uzunluk, süre ve resmî puanlama için ilgili sınav kitapçığına bakın.

- Önce sorulara göz atın. **Diyaloğu dinle** ile başlayın. A ve B sırayla konuşur. Profil’deki hız ve Almanca ses tercihi kullanılır. İkinci bir Almanca ses yoksa B için sesin perdesi hafifçe düşer.
- Çalışma modunda istediğiniz kadar dinleyebilir, **Konuşma metni** bölümünden tek tek satırları oynatabilir ve kelimelere dokunarak kart oluşturabilirsiniz. Sessiz modda metin doğrudan görünür.
- **Sınav temposu** metni değerlendirmeye kadar gizler. Kayıt baştan sona oynatıldığında bir hak kullanılır. Yarıda durdurulan kayıt hak tüketmez. Bu modda sessiz çalışıyorsanız sesi açın veya çalışma moduna geçin.
- Bütün soruları işaretleyip **Cevapları kontrol et** düğmesine dokunun. Her cevabın altında kanıt olarak ilgili konuşma satırı bulunur. Bu satırı tekrar dinleyebilirsiniz. Tam doğru tur günlük Hören hedefini tamamlar. **Yeniden dene** ve **Sonraki** yeni bir tur başlatır.

## Sprechen · Mikrofonla konuşma turu

**Bugün → Sprechen** veya **Hayat ve Sınav → Sprechen** yolundan açın. Profil’de seçilen seviye ve sınava göre görevler değişir. Görevler tek kişilik, özgün alıştırmalardır. İkili sınav etkileşimini ya da resmî puanlamayı bütünüyle canlandırmaz. İki ek soru her görevde pratik için kullanılır.

| Rota | Örnek çalışma |
| --- | --- |
| telc A1 | Kendini tanıtma, bilgi isteme ve verme, rica etme ve karşılık verme |
| telc B2 | Bölüm 1 için yedi deneyim konusu, en fazla 90 saniye. Ardından tartışma ve ortak planlama alıştırmaları |
| DTB B2 | 1A için sekiz iş hayatı konusu, yaklaşık 120 saniye ve 1B soruları. Ayrıca 1C açıklama, 2 iş arkadaşıyla sohbet, 3 çözüm tartışması |
| telc B2+ Beruf | Sunum, tartışma ve müzakere |

Süre, ilk yanıta ait çalışma hedefidir. İlk konuşma için telc Deutsch B2 Übungstest 1 ve DTB B2 Modelltest s. 27 örnek alınmıştır. Diyalog süreleri tek konuşmacı için uyarlanmıştır. Açılış hedefinin %65’inden kısa olan kayıtlar için ayrıntı ekleme önerilir. Bu eşik bir çalışma tercihidir. Formata ilişkin örnekler seçili sınavın tüm olası soru türlerini kapsamaz.

1. Simülatörde veya iPhone’da **Whisper indir · 142 MiB** ile çok dilli Whisper Base modelini bir kez Hugging Face üzerinden indirebilirsiniz. Uygulama indirmeyi doğrular ve modeli yedekleme dışında tutar. **Whisper · Çevrimdışı hazır** göründüğünde ses cihazda işlenir. Whisper’a ses veya metin gönderilmez.
2. **Konuşmaya başla** ile mikrofon izni verin. Almanca konuşup **Durdur ve gönder** düğmesine dokunun. Bir yanıt altı dakikada otomatik sonlanır. Metin kayıt durunca görünür ve tanıma başarılıysa tur otomatik ilerler. Whisper yoksa veya tanıma başarısız olursa uygulama izin ve destek varsa Apple’ın cihazdaki Almanca tanımasını dener. Kayıt incelemesinde Whisper’ı indirirseniz mevcut ses tekrar işlenir. Gerektiğinde **Kaydı dinle** ile metni elle tamamlayabilirsiniz. **Apple ile yazıya çevir** seçeneğinde yalnız o kayıt için onay verirseniz ses Apple sunucularına gönderilebilir.
3. Lumi, söylediklerinize Almanca karşılık verir ve bir soru sorar. İkinci soru ilk soruya verdiğiniz yanıttan sonra hazırlanır. Sessiz mod seslendirmeyi durdurur. **Son yanıtı düzelt** ile metni değiştirdiğinizde ilgili soru yeniden hazırlanır. Apple Intelligence kullanılamadığında veya geçerli bir yanıt üretmediğinde uygulama konuya ve tanıdığı sözcüklere göre hazır kalıplar seçer. A1’de **Ein Glas Wasser** için “Ein Glas Wasser ohne Eis, bitte” deyip ardından “Mit Sprudel, bitte” ile deneyin.
4. Üç yanıttan sonra süreler, dil bilgisi, görev formatı ve sonraki çalışma önerisi gösterilir. Yazılı yanıtların süresi ölçülmez. Kayıt süresine konuşma sırasındaki duraklamalar dahildir. Değerlendirme yazıya dökülen metni kullanır. Uzun metinlerde model için baştan ve sondan bölümler seçilir. Tanıma ve model hataları olabilir.
5. Gerçek iPhone’da izin reddini, uçak modunu, kaydı iptal etmeyi ve kayıt sırasında arka plana geçmeyi deneyin. Geçici ses dosyası yanıt gönderildiğinde, iptalde veya ekran arka plana geçtiğinde silinir. Konuşma metinleri turdan sonra geçmişe eklenmez. Günlük Sprechen görevi geri bildirim aşamasında tamamlanır.

### Sprechen · Tanıma doğruluğunu ölçme

**Konu kelimeleriyle tanı** varsayılan olarak açıktır. Whisper ve Apple Speech, görevden ve son sorudan en fazla altı kelimeyi ipucu olarak alır. Normal turda ek bir Whisper çalıştırması yapılmaz. İpuçları beklenmeyen yanıtları yanlış yönlendirebilir. Konu listesinin altından özelliği kapatabilirsiniz. Kısa yanıtlarda konu kelimesine yakın yazılan bazı isimler için uygulama kaydı dinleyip metni onaylamanızı ister. Örneğin “Gloss” yerine “Glas” önerisini kabul edebilir, metni kendiniz düzenleyebilir veya aynen gönderebilirsiniz. Bu kontrol telaffuzu ölçmez.

Xcode ile Debug derlemesinde **Sprechen → Ses tanıma testi** (Almanca **Spracherkennung testen**) seçeneğini açın. Önce bir konuşma görevinden Whisper’ı indirin. Aynı iPhone’da, sabit bir mikrofon mesafesinde, her konuşmacı için ayrı tur yapın.

1. A1, telc B2 ve DTB B2 için 12 cümleyi sırayla aynen okuyun. **Durdur ve karşılaştır** ile aynı kayıt, ipuçları açık ve kapalı olarak cihazda işlenir. Sıra her örnekte değişir. Referans cümle tanıma motoruna verilmez. Test yalnız Whisper’ı karşılaştırır.
2. Farklı bir cümle okuduysanız tekrar kaydedin. Doğru okuyup yanlış tanınanları da sonuca ekleyin. “Tee” gibi ipucu listesinde olmayan sözcüklere özellikle bakın. Kayıtlar işlem sonunda silinir. Sonuçları saklamak için ekrandan çıkmadan özetin ekran görüntüsünü alın.
3. WER, kelime düzeyinde ekleme, silme ve değiştirme sayılarının toplam referans kelime sayısına oranıdır. Noktalama, büyük harf ve ß/ss farkları sayılmaz. Süre ses dosyasını okuma, model yükleme ve tanımayı kapsar. İpuçlarıyla WER düşüyor, anlam değişmiyor ve gecikme kabul edilebilir kalıyorsa açık tutun. Küçük farklarda testi tekrarlayın. Bu kısa okuma denemesi serbest konuşmayı ve uzun sunumları tek başına temsil etmez.

## iPhone deneme listesi

- **Profil → Görünüm** altında dili değiştirin. Sekme adlarını, görevleri ve gramer açıklamalarını kontrol edin. Almanca örnekler ve sınav soruları Almanca kalır. Sistem, Deniz, Adaçayı, Lavanta veya Kum arka planını seçin. Açık ve koyu görünümde deneyin. Uygulamayı yeniden açınca ayarlar korunur.
- **Bugün** ekranında Lumi’ye “Ich habe müde” yazın. Silinen sözcük kırmızı ve üstü çizili, öneri yeşil ve altı çizili görünür. “Ich fühle mich müde.” doğru bir cümledir. **Lumi’ye yaz** ile “Hast du einen Plan?” diye sorun. Kısa bir çalışma önerisi bekleyin. Sohbet yanıtın uzunluğuna göre en az 12 saniye görünür, sonra kapanır. VoiceOver açıkken yanıt otomatik gizlenmez. Son mesaj uygulama belleğinde kalır. Cihazda her hesap için gün ve seçilen tempo saklanır. Kaydırıcı simgesinden tempoyu değiştirebilirsiniz. Apple Intelligence olmayan cihazlarda yaygın ifadeler için hazırlanmış sınırlı kurallar çalışır.
- **Profil → Almanca ses** bölümünde ses ve hız seçip örneği dinleyin. Otomatik seçim cihazdaki yüksek kaliteli Almanca seslere öncelik verir. iPhone’da Ayarlar → Erişilebilirlik içindeki sesli içerik bölümünden Almanca için Enhanced veya Premium ses indirebilirsiniz. Seslerin ve menü adlarının kullanılabilirliği iOS sürümüne göre değişir. iOS mikrofon iznini **Sprechen** içinde ilk kez kayda başlayınca sorar. Apple konuşma tanıması ayrıca izin isteyebilir.
- **Schreiben** ekranında boş, çok kısa, tekrarlı veya Almanca işaretleri içermeyen girişler çalışmayı tamamlamaz. Temel kontrol yalnızca metnin uzunluğunu, kelime çeşitliliğini ve sık kullanılan Almanca sözcükleri inceler. Anlam ve doğruluk hakkında puan vermez.
- **Profil → Hava durumu** içinde örneğin “Bad Tölz” yazıp **Şehir ara** seçin. Kaydetmek için doğru şehir ve bölgeye dokunun. Sıcaklık hem Profil hem Bugün ekranında görünür. İnterneti kapatıp başka bir yer aradığınızda önceki şehir korunur. Lumi yağmurda şemsiye, karda veya 6 °C ve altında atkı, 21 °C ve üstünde tişört, diğer durumlarda kazak kullanır. **Hava durumunu kapat** kayıtlı şehri kaldırır. Aramada şehir adı, hava sorgusunda şehir merkezinin koordinatları Open-Meteo’ya gider. GPS kullanılmaz. Ticari yayımdan önce hizmet koşullarını ve atıf gereklerini kontrol edin.
- **Röntgen → Gramer kartları** altında bir kart seçin. Doğru ve yanlış cevaplardan sonra **Devam** ile sıradaki soruya geçin. Normal tur seçili seviyenin kurallarını, tekrar turu yalnızca hata defterindeki kuralları içerir. **Kural** satırından açıklamayı okuyabilirsiniz. Son karttan sonra sonuçları görüp **Kapat** ile geri dönün.
- **Kartlar** içinde `ging`, `Mitarbeitern`, `Tish` ve `das Tisch` deneyin. İlk ikisi sözlük biçimine döner. Son ikisinde öneriyi kabul etmeden kaydetmeyin. Dil seçimiyle iki örneğin açıklamasını değiştirin. **Kart seviyesi** sözlükteki etiketi önerir. Sözlük dışında çalıştığınız seviye varsayılan olarak seçilir. Kaydetmeden önce bu etiketi değiştirebilirsiniz. Sözlük dışındaki kelimelerde tek bir anlam girerek kaydedebilirsiniz. Almanca örnek isteğe bağlıdır. Apple Intelligence ve iOS sözlüğü olmadan da kayıt yapılabilir. Tarama sonrasında yazımı ayrıca onaylayın. Otomatik denetim yanılabilir.
- **Kartlar → Defterden ekle** ile bir sayfa tarayın veya bir fotoğraf seçin. Kamera taramasında ilk sayfa işlenir. Apple Vision cihazda yüz, insan ve metin denetimi yapar. İnsan veya yüz algılanırsa ya da yazı okunamazsa sayfa reddedilir. Otomatik algılama yanılabilir. MitKarte fotoğrafı saklamaz ve kartlara eklemez.
- Aynı satırdan ve farklı satırlardan kelimeleri fotoğrafa veya alttaki listeye dokunarak seçin. **Taranan metin** içinde birden fazla kelimeyi işaretleyip **Seçime ekle** seçeneğini de kullanabilirsiniz. **Seçilenleri kontrol et** ile yazımları tek tek düzeltip onaylayın. **Onaylananları ekle** yalnızca onaylanmış yeni kartları kaydeder. Örneğin “ging” ve “gehen” tek karta dönüşür. Mevcut kişisel kartlar ve notlar korunur. Bekleyen seçimler tarayıcı açık kaldığı sürece tutulur.
- **Oyunlar → Synonyme & Deyimler → Resimli deyimler** içinde seviyeyi seçin. **Edatlar** ve **Schreiben** oyunlarında **Yeniden dene** aynı konudaki dört cümleyi de değiştirir.
- **Hayat ve Sınav** içinde 12 günlük görev ve **Gemeinsam etwas planen** var. Beş kalıp okuyup üç yanıtı yazın veya klavyeyle dikte edin. Sonuçta kendi yanıtınızı ve örneği karşılaştırın. Profil’de senaryo başına son konuşma saklanır. Damga alıştırmayı tamamladığınızı gösterir. Yanıtların doğruluğunu belgelemez.
- **Röntgen** içinde bir soruyu yanlış yanıtlayın. Açıklamayı ve tekrar tarihini kontrol edin. **Profil → Hata defterini yedekle** ile seçili rota için Dosyalar veya iCloud Drive’a JSON kaydedin. Birleştirme aynı rotada eksik hataları ekler. Özel kart metinleri yedekte yer alabilir. Profil üzerinden bulut eşitlemesi açılabilir.
- **Haberler → Gündemi getir** ile Almanya genelini veya bir eyaleti deneyin. Google News RSS üzerinden son 24 saatten en fazla altı başlık işlenir. Eyalet seçimi adla arama yapar ve başka bölgelerden de sonuç getirebilir. Konum izni veya MCP sunucusu gerekmez. Lumi hazırsa başlıklardan seviyeye uygun kısa bir Almanca özet oluşturur. Aksi halde konu sayıları ve kaynak bağlantıları gösterilir. **Özeti dinle** her iki durumda da çalışır.
- Haber bağlantıları kaynağı uygulama içindeki geçici tarayıcıda açar. Bir sözcük seçip **Kartlara ekle** ile kart düzenleyicisine aktarın. Seçim korunmuyorsa kelimeyi kopyalayıp alt çubuktan yapıştırın. Tarayıcıda yalnızca sizin seçtiğiniz sözcük ve kaynak alan adı karta aktarılır. Yayıncının sayfası kendi gizlilik ve çerez kurallarına tabidir. **Metin yapıştır veya düzenle** ile kullanma hakkınız olan bir metinle de çalışabilirsiniz. RSS erişimi değişebilir. Bağlantı ve kaynak göstermek yeniden yayın izni sağlamaz. Dağıtımdan önce Google ve yayıncıların kullanım şartlarını, başlık işleme ve özetleme haklarını kontrol edin.
- **Lumi** soru yanıtlama, haber özeti, serbest yazı değerlendirmesi ve ek örnekler için cihazdaki Apple Foundation Models çerçevesini kullanır. Bunlar için Xcode 26+ SDK, iOS 26+ ve Apple Intelligence açık, modeli hazır, desteklenen cihaz ve dil gerekir. Simülatörde bulunmayabilir. Harici ücretli model çağrısı yoktur. Almanca seslendirme AVSpeechSynthesizer ile ayrıdır. Uçak modunda kullanmadan önce Almanca sesi indirin. Klavye diktesi iOS ayarlarına bağlıdır.
- Ana ekran veya kilit ekranına **Tages-Karte** ekleyip kartı çevirin. Spotlight’ta `Löffel` arayın. Kestirmeler’de **Almanca artikel bul** için `Löffel` deneyin. Widget yerleşik isimlerden günlük birini seçer. Spotlight sadece yerleşik isimleri dizinler.
- **Deneme sınavları → Deutsch-Test für den Beruf B2** içinde 9. sayfada a–h başlıklarını, “Mitarbeitern” kelimesini ve metin boyutunu kontrol edin. Bir yanıt seçip iptal edin. Alttaki sayaç her iki değişikliği de yansıtmalı. Kâğıt görünümüyle karşılaştırın.

## Xcode ile çalıştırma

Mac üzerinde Xcode 16 veya daha yeni bir sürüm kullanın. App Store için Apple'ın güncel SDK şartını kontrol edin. İlk derlemede Xcode, projedeki `SpeechRuntime` paketi için GitHub’dan whisper.cpp v1.8.7 kütüphanesini indirir. İnternet bağlantısı gerekir. Lisanslar `App/Whisper-Licenses.txt` dosyasındadır.

1. `DeutschMaster.xcodeproj` dosyasını açın. `DeutschMaster` şemasını ve iOS 17+ bir iPhone simülatörünü seçin. ⌘R ile çalıştırın. Misafir modu için sunucu gerekmez.
2. Gerçek cihaz için Xcode → Settings → Accounts üzerinden Apple hesabını ekleyin. Kök dizinde Git'e girmeyen `Local.xcconfig` oluşturun. Aşağıdaki ilk üç satırı kendi benzersiz Bundle ID ve Team ID değerlerinizle doldurun. Signing & Capabilities altında otomatik imzalamayı kontrol edin.
3. iPhone'u eşleyip Developer Mode'u etkinleştirin. Hedef olarak cihazı seçin ve Run kullanın.

```xcconfig
PRODUCT_BUNDLE_IDENTIFIER = com.sirketiniz.deutschmaster
WIDGET_BUNDLE_IDENTIFIER = com.sirketiniz.deutschmaster.TagesKarte
DEVELOPMENT_TEAM = TEAMID
CLOUD_HOST = proje-referansi.supabase.co
SUPABASE_PUBLIC_KEY = sb_publishable_...
```

Son iki satır yalnız çevrimiçi üyelik içindir. Alan adı protokol ve yol içermemeli. Uygulama paketindeki anahtar okunabilir. Yalnızca publishable anahtarı kullanın. Service role, SMTP parolası veya başka gizli değer eklemeyin.

## Supabase ile hesap ve paylaşım

- Mevcut projede SQL Editor üzerinden yalnızca `Backend/progress.sql` çalıştırın. Sıfırdan kurulumda önce `Backend/setup.sql` dosyasını bir kez çalıştırın. Data API içinde public şemasını etkinleştirin. Test dosyalarını canlı projede çalıştırmayın.
- Authentication içinde e-posta/parola ve **Confirm email** açık kalsın. Tarayıcıya gerek kalmadan kayıt için **Authentication → Emails → Confirm sign up → Source** bölümüne `Backend/confirm-signup.html` içeriğini yapıştırıp kaydedin. Şablon yalnızca tek kullanımlık kod gönderir. Özel SMTP gerektirir. Uygulama 6–10 haneli kod kabul eder. Değişikliği yeni bir kayıtla deneyin. Eski e-postalar değişmez.
- Bağlantı kullanan şablonlarda (örneğin parola yenileme) `{{ .ConfirmationURL }}` alanını koruyun ve **URL Configuration → Redirect URLs → Add URL** ile `mitkarte://auth/callback` adresini ekleyin. PKCE için en son e-postadaki bağlantıyı isteğin yapıldığı iPhone’da açın. Tarayıcı uygulamaya dönmezse kayıt ekranındaki **Bağlantıyı açtım, giriş yap** düğmesi e-posta ve parolayla normal giriş dener. Supabase e-postayı henüz doğrulamadıysa giriş gerçekleşmez. Parola yenileme şablonuna da alternatif olarak `{{ .Token }}` eklenebilir.
- Supabase’in varsayılan göndericisi proje ekibiyle sınırlıdır. Diğer adreslere kayıt ve parola yenileme e-postaları için özel SMTP kurun. SMTP parolasını yalnızca Supabase panelinde saklayın. Gönderim sınırlarını ve kötüye kullanım korumalarını yapılandırın.
- `Local.xcconfig` ayarlarından sonra yeniden derleyin. Kullanıcı adı kayıt sırasında seçilir. Girişte e-posta ve parola yeterlidir. İlk girişten sonra yenileme anahtarı cihazın Anahtar Zinciri’nde tutulur. Uygulamayı kapatıp tekrar açarak oturumun devamını kontrol edin. Profilde tüm cihazlardan çıkış, yenileme anahtarlarını iptal eder. Daha önce verilen erişim anahtarları süreleri dolana kadar geçerli kalabilir.
- **Profil → Bulut eşitlemesi** her cihazda hesap başına isteğe bağlıdır. Aynı hesap ve rotada kartları, hataları, ilerlemeyi, yazı ve diyalogları ve deneme yanıtlarını ikinci cihazda kontrol edin. PDF, fotoğraf ve ses dosyaları aktarılmaz. Kodlanmış kayıt sınırı 4 MiB. Çakışan düzenlemeler için cihaz veya bulut sürümünü seçin. Kapatmak sunucudaki kopyayı silmez. **Misafir çalışmalarını aktar** bu cihazdaki misafir kayıtlarını hesaba bir kez kopyalar. Çakışmada hesap sürümü korunur ve misafir kayıtları cihazda kalır.
- Profil → Gelenler'de diğer kullanıcı adına istek gönderin. Karşı hesap kabul ettikten sonra Kartlar → Kart işlemleri ile paylaşın. Gelenler'i aşağı çekerek yenileyin. “Desteme ekle” kartı seçili yerel desteye aktarır ve gelen kutusundan siler.
- Sunucuda kimlik, kullanıcı adı, arkadaşlık ve paylaşılan kartlar saklanır. Kullanıcı adları ve profil kimlikleri giriş yapmış kullanıcılara görünür. Kartlardaki örnek metin de paylaşılır. Hesap menüsünden silme sunucudaki hesabı ve bu cihazdaki ilgili ilerlemeyi kaldırır. Önceden başkalarının destelerine kaydettiği kopyalar kalır.

## Doğrulama

Mac’te `bash Scripts/check_ios.sh` ile Swift ve Python testlerini ve ardından imzasız simülatör derlemesini birlikte çalıştırabilirsiniz. Betik simülatöre uygulama yüklemez. Aşağıdaki iki komut tek başına da kullanılabilir.

```sh
swift test
xcodebuild -project DeutschMaster.xcodeproj -scheme DeutschMaster -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

İlk komut Foundation tabanlı modelleri ve servisleri test eder. İkinci komut macOS ve Xcode gerektirir. Arayüzü küçük ekran, büyük Dynamic Type, VoiceOver, Reduce Motion, açık ve koyu modda kontrol edin. Ses, uzun metin seçimi, klavye, çark, günlük değişim ve hesap değişimini cihazda sınayın.

SQL testleri için **yalnızca boş, geçici bir yerel PostgreSQL** veritabanında aynı bağlantıda ve bu sırayla `Backend/check.sql`, `Backend/setup.sql`, `Backend/policies.test.sql` çalıştırın. Eşitleme testi için ayrı bir boş veritabanında sırasıyla `Backend/check.sql`, `Backend/setup.sql`, `Backend/progress.sql`, `Backend/progress.test.sql` çalıştırın. Testler sahte auth şeması ve roller oluşturur.

## TestFlight ve App Store

1. Apple Developer Program üyeliğiyle App Store Connect'te Bundle ID ile eşleşen bir iOS uygulaması açın. Apple Development ve Apple Distribution sertifikalarını Xcode otomatik yönetebilir. Developer ID, macOS dağıtımına aittir.
2. Her yüklemede build numarasını artırın. Gerçek yapılandırmayı ve Release ayarlarını kontrol edin. Any iOS Device → Product → Archive → Organizer → Validate App → Distribute App → App Store Connect → Upload yolunu izleyin.
3. İşleme tamamlanınca TestFlight grubuna derlemeyi ekleyin. Dış test için gerekiyorsa Beta App Review sürecini tamamlayın.
4. Mağaza öncesi gizlilik politikası, veri bildirimleri, yaş derecesi, destek URL'si, ekran görüntüleri, inceleme hesabı ve ihracat beyanını tamamlayın. Paylaşım için engelleme, bildirme ve moderasyon süreçlerini ekleyip sınayın. App Store sürümünde derlemeyi seçip incelemeye gönderin.

## Kapsam

Başlangıç içeriğinde 97 sözlük maddesi, 5 Sprachbausteine metni, 58 resimli deyim ve ifade, 10 konuda 120 edat cümlesi ve 3 konuda 36 yazma cümlesi bulunur. 1.500 kartlık müfredat ve resmî Goethe A1 kelime listesinin tamamı dahil değildir. Ana menüler, kartlar ve gramer açıklamaları üç dilde hazırlanmıştır. Widget ve iOS izin pencerelerinde sistem dil ayarları geçerlidir. Apple ile giriş ve ücretli abonelik etkin değildir. Sözcük önerisi yerel sözlükteki biçim ve yakın yazımları kullanır. Serbest yazı ve konuşma için Lumi desteği cihazın özelliklerine bağlıdır. Şablon kontrolü hedef ifadeyle eşleştirme yapar. Sesler iOS Almanca konuşma sentezidir. Üretim öncesinde içerik editörü incelemesi, sınav formatı doğrulaması, daha geniş soru bankası, parola kurtarma akışının canlı doğrulaması, oturum yenileme, gerçek e-posta ve cihaz testleri gerekir.

## Deneme sınavları

**Bugün → Deneme sınavları** altında telc Deutsch B2, DTB B2 ve telc Deutsch B2+ Beruf rotalarından sekiz dakikalık kısa alıştırma açılabilir. Genel ve mesleki alıştırmalar özgün örneklerdir. Mesleki iki rota kısa alıştırmayı paylaşır. Bu mini denemede ses iOS konuşma senteziyle üretilir. Sayfadan çıkıldığında kısa deneme sonlanır.

### Kendi kitapçığını kullan

- iPhone’da ZIP’i Dosyalar uygulamasında açın. **PDF ve MP3 ekle** ile aynı kitaba ait sınav PDF’ini ve varsa MP3 dosyalarını birlikte seçin. A1 paketinde bilgi broşürü yerine Übungstest dosyasını seçin. Bir kerede bir kitapçık ekleyin.
- Simülatörü kullananlar için alternatif olarak önce Xcode’da uygulamayı çalıştırın. ZIP dosyaları İndirilenler klasöründeyse proje kökünde şu komutu çalıştırın.

```bash
python3 Scripts/import_telc.py ~/Downloads/telc_deutsch_b2.zip ~/Downloads/telc_deutsch_b2_beruf.zip
```

Ardından deneme listesini aşağı çekip yenileyin. Başka paketleri eklemek için dosya yollarını değiştirin.

Araç açık olan iPhone simülatörünü kullanır. Hepsi kapalıysa iOS 17 veya üzeri çalıştıran bir iPhone’u arka planda başlatır. Belirli bir cihaz için `xcrun simctl list devices available` çıktısındaki kimliği `--device SIMULATOR_UDID` ile verin. Birden fazla iPhone açıksa cihaz seçimi gerekir.

Uygulamayı henüz kurmadıysanız Xcode’da aynı iPhone’u seçip ⌘R ile çalıştırın. Alternatif olarak aktarım komutuna `--run` ekleyerek simülatör için yeni bir derleme oluşturup yükleyebilir ve aktarım sonrası uygulamayı başlatabilirsiniz. Bu seçenek uygulama kimliğini derlemeden okur. Önceden yüklediğiniz özel kimlikli uygulama için `--bundle KENDI_BUNDLE_ID` kullanın. Araç, ZIP içinden tek sınav PDF’i ve en fazla 12 MP3 alır. Materyalleri simülatördeki uygulamanın verilerine kopyalar. Projeye veya sunucuya göndermez. Kitapçıklar aynı cihazdaki kullanıcılara ortaktır. Yanıtlar ve taslaklar hesap ve kitapçığa göre ayrıdır. Misafir oturumları aynı kaydı kullanır.

### DTB B2 Übungstest 1 · 1. überarbeitete Auflage

Simülatörde **B2 → Deutsch-Test für den Beruf B2 → Deneme sınavları** yolunu açın. Mac’te dosyalar İndirilenler klasöründeyse proje dizininde şu komutu çalıştırın.

```bash
python3 Scripts/import_telc.py ~/Downloads/b2-modelltest-bsk.pdf --audio-from ~/Downloads/DTB_B2.zip
```

Ardından listeyi aşağı çekip yenileyin. Komut kitapçık olarak belirttiğiniz PDF’i kullanır. ZIP’ten sadece MP3 dosyalarını alır. Kayıtlar dosya adlarındaki numaralara göre sıralanır. DTB seslerinin baskıyla eşleşmesi doğrulanmıyor. Yalnız bu kitapçığa ait kayıtları kullanın. Hem tam kayıt hem bölüm kayıtları varsa birini seçip iOS'tan içe aktarın. ZIP yoksa veya içinde uygun MP3 bulunmuyorsa yalnızca PDF’i eklemek için komutu `--audio-from` ve sonrasını çıkartarak çalıştırın.

Yanıtların ilk 20’si okuma, 22–41 dinleme ve 46–57 dil bilgisi içindir. Şikâyete yanıt (21), telefon notu (42–45) ve forum yazısı (58) metin alanlarına girilir. Konuşmada A ve B için ikişer konu rastgele seçilir. Yazma ve konuşma için sonuç ekranında kitapçığın 40–49. sayfalarındaki ölçütlere göre puan girilebilir. Tüm ölçütler girilince 240 üzerinden tahmini puan görünür. Dil bilgisi yazmaya dahildir. Deneme hedefi en az 144 toplam puan, dört becerinin en az üçünde 36 ve diğerinde en az 24 puandır.

### Süre ve puanlama

Otomatik puanlama yalnızca aşağıdaki Übungstest 1 PDF sürümlerinin SHA-256 özeti eşleşince açılır. Süreler, yanıt anahtarı ve ağırlıklar bu baskılara aittir.

| Kitapçık | Bölümler (dakika) | Seçmeli puan | Kaynak (PDF sayfaları) |
| --- | --- | --- | --- |
| telc Deutsch B2 | Okuma ve dil bilgisi 90, dinleme yaklaşık 20, yazma 30, hazırlık 20, ikili konuşma 15 | 180 | 7, 34–35, 47–49 |
| Deutsch-Test für den Beruf B2 | Okuma ve yazma 65 (45 + 20), dinleme ve telefon notu 25 (20 + 5), dil bilgisi ve yazma 35, hazırlıksız konuşma yaklaşık 16 | 126 | 7, 44–49, 54 |
| telc Deutsch B2+ Beruf | Okuma ve yazma 120, mola 20, dinleme yaklaşık 30, dil bilgisi 30, hazırlık 20, ikili konuşma 18 | 50 | 7, 41–45, 55 |

Süreli B2 denemelerinde **Metin** görünümü sayfayı telefon genişliğinde gösterir. **Aa** menüsünde Otomatik veya 16, 17, 19, 22, 26, 30 punto seçebilirsiniz. Uygulama seçimi hatırlar ve iOS yazı boyutuna göre ölçekler. Sayfanın başındaki ve sonundaki oklarla sayfa değiştirin. Alt çubuk işaretlenen yanıtların ve boş olmayan yazı alanlarının bölüm içindeki oranını gösterir. **Yanıtlar** ile cevap kâğıdını açın. **Metin** ile okuduğunuz yere dönün. Bu işlemler süreyi durdurmaz.

Metin cihazda, ilgili baskının sayfa düzeni ve PDF metin katmanından oluşturulur. Tablolar, görseller ve bazı satır sonları farklı görünebilir. Özgün sayfayı kontrol etmek için **PDF** seçeneğine ve gerekirse tam ekran simgesine dokunun. Metin çıkarılamayan sayfalar, sonuç ekranındaki kitapçık ve serbest denemeler doğrudan PDF olarak açılır. Mevcut kitapçıkları yeniden yüklemek gerekmez.

Her bölümü elle başlatın. Sayaç uygulamadan çıkıldığında da işler. Süre bitiminde o bölüm kilitlenir. MP3 ekliyse dinleme başladığında oynatılır. Dinleme sırasında uygulamayı ön planda tutun. Başka bir ekrana geçmek kaydın bir kısmını kaçırmanıza yol açabilir. Cevap kâğıdında numaraya dokunup şıkkı seçin. Tekrar aynı şıkkı seçmek yanıtı siler. Bütün bölümler teslim edilince hatalar ve boşlar gösterilir. Yazma ve konuşma için kitapçıktaki ölçütler gerekir. Uygulama resmî geçme sonucu vermez.

Diğer sürümlerde serbest deneme, geçen süre, sayfa seçimi, notlar ve isteğe bağlı ses kaydı bulunur. DTB B2 ve telc Deutsch B2+ Beruf ayrı sınavlardır. PDF ve MP3’ler dağıtıma dahil değildir.

### PDF içe aktarma kontrolü (macOS)

Özgün adlarıyla on kaynak PDF’yi aynı klasöre kaydettikten sonra örneğin
`MITKARTE_PDFS="$HOME/Downloads" swift test --filter WordListTests.testPublisherFiles`
komutuyla PDFKit üzerinden her kaynağın satır ve çeviri sayısını denetleyebilirsiniz. Bu kontrol, kelime ve anlam eşleşmelerinin elle incelenmesinin yerini tutmaz.
