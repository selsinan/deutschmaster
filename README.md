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
