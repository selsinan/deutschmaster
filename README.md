# Deutsch Master

SwiftUI ile iPhone için hazırlanmış Türkçe arayüzlü Almanca sınav çalışma uygulaması. Minimum iOS 17. İçerik bağımsız alıştırmalardan oluşur. Resmî deneme, seviye tespiti ve geçme puanı tahmini sunmaz.

## İki kişi için başlangıç

1. **Çevrimdışı çalış → B2 → telc Deutsch** yolunda kurs iptali, mahalle trafiği ve spor kulübü üyeliği çalışılır.
2. **B2 → Deutsch-Test für den Beruf B2** yolunda vardiya devri, kurum içi eğitim ve ürün şikâyeti çalışılır. Kayıt belgesindeki tam sınav adını kontrol edin. DTB B2 ve telc Deutsch B2+ Beruf farklı sınavlardır.
3. Bugün ekranındaki menüden senaryoyu değiştirin. Rota değiştirildiğinde kelimeler, yazı taslakları ve ilerleme ayrı tutulur. Aynı cihazda aynı misafir rotasını kullanan iki kişi aynı veriyi görür.
4. A1, A2, B1, C1 ve C2 için birer giriş senaryosu var. Goethe, ÖSD, DTZ, TestDaF ve DSH seçenekleri ilgili seviye materyalini paylaşır. Her kurumun özgün sınav biçimini simüle etmez.

### Günlük 25 dakikalık örnek

- **5 dakika** — Önce Türkçeden Almancasını yazın. Tıkanınca seçenekleri açın. Hataları aynı gün “Yanlışları tekrarla” ile yeniden çağırın.
- **7 dakika** — Lesen sorusunda kararı değiştiren şartı işaretleyin. Metne basılı tutup “Kartlara ekle” seçin. Hören metnini yanıtlamadan önce dinleyin ve tarih, kişi veya istisnayı not alın.
- **8 dakika** — İstenen maddelere göre kendi metninizi yazın. Kontrol listesindeki her maddeye metinde kanıt bulun.
- **5 dakika** — Sprechen görevini birlikte yapın. Biri öneri sunsun, diğeri itiraz etsin. İkinci turda rolleri değiştirin.

Kartlar günlük ilk açılışta seçilir. Sıra önce zamanı gelmiş tekrarlar, sonra yeni kartlar ve son olarak en yakın tekrarlar şeklindedir. En fazla beş kart gelir. Doğru yanıtlarda tekrar aralığı 1, 3, 7, 14 ve 30 güne çıkar. Yanlışta aralık sıfırlanır. Bu süreler uygulamanın başlangıç ayarlarıdır. Arşivlenen kartlar günlük liste oluşturulurken dışarıda kalır. Çekim oyununda yeni tur tüm havuzdan seçilir.

Tekrar yaklaşımının dayandığı çalışmalar [Roediger ve Karpicke, 2006](https://doi.org/10.1111/j.1467-9280.2006.01693.x) ve [Cepeda ve ark., 2006](https://doi.org/10.1037/0033-2909.132.3.354). Güncel sınav kitapçıklarını [telc](https://www.telc.net/) ve [BAMF](https://www.bamf.de/) üzerinden ayrıca kontrol edin. Bu bağlantıların içeriği geliştirme ortamında canlı olarak doğrulanamadı.

## Xcode ile çalıştırma

Mac üzerinde Xcode 16 veya daha yeni bir sürüm kullanın. App Store için Apple'ın güncel SDK şartını kontrol edin. Ek Swift paketi gerekmez.

1. `DeutschMaster.xcodeproj` dosyasını açın. `DeutschMaster` şemasını ve iOS 17+ bir iPhone simülatörünü seçin. ⌘R ile çalıştırın. Misafir modu için sunucu gerekmez.
2. Gerçek cihaz için Xcode → Settings → Accounts üzerinden Apple hesabını ekleyin. Kök dizinde Git'e girmeyen `Local.xcconfig` oluşturun. Aşağıdaki ilk iki satırı kendi benzersiz Bundle ID ve Team ID değerlerinizle doldurun. Signing & Capabilities altında otomatik imzalamayı kontrol edin.
3. iPhone'u eşleyip Developer Mode'u etkinleştirin. Hedef olarak cihazı seçin ve Run kullanın.

```xcconfig
PRODUCT_BUNDLE_IDENTIFIER = com.sirketiniz.deutschmaster
DEVELOPMENT_TEAM = TEAMID
CLOUD_HOST = proje-referansi.supabase.co
SUPABASE_PUBLIC_KEY = sb_publishable_...
```

Son iki satır yalnız çevrimiçi üyelik içindir. Alan adı protokol ve yol içermemeli. Uygulama paketindeki anahtar okunabilir. Yalnızca publishable anahtarı kullanın. Service role, SMTP parolası veya başka gizli değer eklemeyin.

## Supabase ile hesap ve paylaşım

- Yeni bir Supabase projesinin SQL Editor bölümünde yalnız `Backend/setup.sql` dosyasını bir kez çalıştırın. Diğer SQL dosyaları yerel test içindir. Data API'de public şeması açık olmalıdır.
- Authentication içinde e-posta/parola ve **Confirm email** seçeneklerini açın. OTP uzunluğunu **6** yapın. Confirm signup şablonuna örneğin `Kodunuz {{ .Token }}` koyun. Gerçek alıcılara göndermek için doğrulanmış göndericili özel SMTP kurun. Süre, gönderim sınırı ve kötüye kullanım korumalarını yapılandırın.
- Local.xcconfig ayarlarından sonra yeniden derleyin. İki test adresi ve iki farklı kullanıcı adıyla kayıt olun. Yanlış kodun reddedildiğini, doğru kodun oturum açtığını ve sonraki girişte kod istenmediğini kontrol edin. Kullanıcı adı doğrulama sırasında benzersiz olmalı. Çakışma olursa kayıt düzeltilmelidir.
- Gelenler'de diğer kullanıcı adına istek gönderin. Karşı hesap kabul ettikten sonra Kartlar → Kart işlemleri ile paylaşın. Gelenler'i aşağı çekerek yenileyin. “Desteme ekle” kartı seçili yerel desteye aktarır ve gelen kutusundan siler.
- Sunucuda kimlik, kullanıcı adı, arkadaşlık ve paylaşılan kartlar saklanır. Kullanıcı adları ve profil kimlikleri giriş yapmış kullanıcılara görünür. Kartlardaki örnek metin de paylaşılır. Yerel ilerleme cihazlar arasında eşitlenmez. Oturum bellektedir. Süre bitiminde yeniden giriş gerekir. Hesap menüsünden silme sunucudaki hesabı ve bu cihazdaki ilgili ilerlemeyi kaldırır. Önceden başkalarının destelerine kaydettiği kopyalar kalır.

## Doğrulama

```sh
swift test
xcodebuild -project DeutschMaster.xcodeproj -scheme DeutschMaster -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

İlk komut Foundation tabanlı modelleri ve servisleri test eder. İkinci komut macOS ve Xcode gerektirir. Arayüzü küçük ekran, büyük Dynamic Type, VoiceOver, Reduce Motion, açık ve koyu modda kontrol edin. Ses, uzun metin seçimi, klavye, çark, günlük değişim ve hesap değişimini cihazda sınayın.

SQL testleri için **yalnızca boş, geçici bir yerel PostgreSQL** veritabanında aynı bağlantıda ve bu sırayla `Backend/check.sql`, `Backend/setup.sql`, `Backend/policies.test.sql` çalıştırın. Testler sahte auth şeması ve roller oluşturur.

## TestFlight ve App Store

1. Apple Developer Program üyeliğiyle App Store Connect'te Bundle ID ile eşleşen bir iOS uygulaması açın. Apple Development ve Apple Distribution sertifikalarını Xcode otomatik yönetebilir. Developer ID, macOS dağıtımına aittir.
2. Her yüklemede build numarasını artırın. Gerçek yapılandırmayı ve Release ayarlarını kontrol edin. Any iOS Device → Product → Archive → Organizer → Validate App → Distribute App → App Store Connect → Upload yolunu izleyin.
3. İşleme tamamlanınca TestFlight grubuna derlemeyi ekleyin. Dış test için gerekiyorsa Beta App Review sürecini tamamlayın.
4. Mağaza öncesi gizlilik politikası, veri bildirimleri, yaş derecesi, destek URL'si, ekran görüntüleri, inceleme hesabı ve ihracat beyanını tamamlayın. Paylaşım için engelleme, bildirme ve moderasyon süreçlerini ekleyip sınayın. App Store sürümünde derlemeyi seçip incelemeye gönderin.

## Kapsam

56 sözlük maddesi, 4 deyim, 10 edat metni ve 3 yazma şablonu başlangıç içeriğidir. Sözcük önerisi yerel sözlükteki biçim ve yakın yazımları kullanır. Serbest yazı ve konuşma öz değerlendirmeye dayanır. Şablon kontrolü hedef ifadeyle eşleştirme yapar. Sesler iOS Almanca konuşma sentezidir. Üretim öncesinde içerik editörü incelemesi, sınav formatı doğrulaması, daha geniş soru bankası, hesap kurtarma, oturum yenileme, gerçek e-posta ve cihaz testleri gerekir.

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

Süreli B2 denemelerinde **Metin** görünümü sayfayı telefon genişliğinde gösterir. **Aa** menüsünde 17, 19, 22, 26 veya 30 punto seçebilirsiniz. Uygulama seçimi hatırlar ve iOS yazı boyutuna göre ölçekler. Sayfanın başındaki ve sonundaki oklarla sayfa değiştirin. Sayacın yanındaki liste simgesiyle cevaplara, **Kitapçığa dön** ile aynı sayfanın başına geçebilirsiniz. Bu işlemler süreyi durdurmaz.

Metin cihazda, ilgili baskının sayfa düzeni ve PDF metin katmanından oluşturulur. Tablolar, görseller ve bazı satır sonları farklı görünebilir. Özgün sayfayı kontrol etmek için **PDF** seçeneğine ve gerekirse tam ekran simgesine dokunun. Metin çıkarılamayan sayfalar, sonuç ekranındaki kitapçık ve serbest denemeler doğrudan PDF olarak açılır. Mevcut kitapçıkları yeniden yüklemek gerekmez.

Her bölümü elle başlatın. Sayaç uygulamadan çıkıldığında da işler. Süre bitiminde o bölüm kilitlenir. MP3 ekliyse dinleme başladığında oynatılır. Dinleme sırasında uygulamayı ön planda tutun. Başka bir ekrana geçmek kaydın bir kısmını kaçırmanıza yol açabilir. Cevap kâğıdında numaraya dokunup şıkkı seçin. Tekrar aynı şıkkı seçmek yanıtı siler. Bütün bölümler teslim edilince hatalar ve boşlar gösterilir. Yazma ve konuşma için kitapçıktaki ölçütler gerekir. Uygulama resmî geçme sonucu vermez.

Diğer sürümlerde serbest deneme, geçen süre, sayfa seçimi, notlar ve isteğe bağlı ses kaydı bulunur. DTB B2 ve telc Deutsch B2+ Beruf ayrı sınavlardır. PDF ve MP3’ler dağıtıma dahil değildir.
