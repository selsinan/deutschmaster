# MitKarte içerik motoru

**Durum** — Yerel çıkarım ve kontrol noktaları çalışıyor. Editör onayı, paket üretimi ve iOS dağıtımı tasarım aşamasında.

## Telegram konu analizi

İzin verilen tek kanalın yalnız metin içeren Telegram Desktop JSON çıktısını proje ve kaynak klasörlerinin dışında tut. Ekleri ve otomatik medya indirmeyi kapat. İlk örnekte kısa bir tarih aralığı seç.

```bash
python3 Scripts/telegram_topics.py "/yerel/ayrı/dizin/result.json"
```

Araç en fazla 64 MiB JSON okur. Ekleri açmaz, bağlantıları izlemez ve yalnız toplu sayıları yazdırır. Metinlerdeki anahtar sözcükleri sayar. Bir mesaj birden fazla konuyla eşleşebilir. Eklerin içeriği, özgün soru sayısı, güvenlik veya yayın izni bu sayılardan anlaşılamaz. Genel içerik motoru kötü amaçlı dosya tarayıcısı değildir. Güvenilmeyen arşivleri otomatik aktarıma dahil etme.

## Mac üzerinde yerel kullanım

Python 3.10+ ve Swift araçları gerekir. Proje kökünden çalıştır.

```bash
python3 Scripts/content_engine.py --demo
python3 Scripts/content_checkpoint.py --ingest --expand-zips "/kaynak/klasörü"
python3 Scripts/content_checkpoint.py --snapshot "/kaynak/klasörü"
```

- İlk komut özgün 30 satırı metin PDF’i, taranmış PDF ve PNG üzerinden doğrular. İkinci komut klasörü işler ve tarihli durum kaydı alır. Son komut OCR çalıştırmadan mevcut durumu kaydeder.
- ZIP açmak isteğe bağlıdır. Bu seçenek kaynak dizininde her arşivin yanına ayrı bir `ZIP-Export-…` dizini ve içinde özgün adları eşleyen gizli bir kayıt oluşturur. Mevcut çıktısı değişen arşivin üzerine yazmaz. İç içe arşivleri, bağlantıları ve şifreli üyeleri atlar. Bir arşiv en çok 1.000 giriş ve açılmış halde 512 MiB olabilir. ZIP seçeneği olmadan arşivler atlanır, önceki çıktılar normal dosya olarak taranır.
- PDF, JPEG, PNG ve CSV desteklenir. PDFKit metni yetersizse Vision cihazda çalışır. Kişi algılanan taramalar incelemeye aktarılmaz. Genel metin satırları otomatik kelime kartına dönüşmez. Yalnızca tanınan çift dilli tablolardan ayrı kelime adayları çıkarılır.
- Sonuçlar Git dışında tutulan `.content-engine/<klasör özeti>/` dizinindedir. SQLite her başarılı sayfayı saklar. Aynı klasör, içerik ve çıkarıcı sürümünde tamamlananlar atlanır. Eksik sayfalar yeniden denenir. Kısmi sonuç veya hata çıkış kodu 1 üretir. Aynı klasörde bir seferde tek aktarım çalıştır.
- `checkpoint.html` ve `checkpoint.json` güncel durumu, `checkpoints/` tarihli kayıtları gösterir. Bunlar dosya adları ve durum bilgisi içerir. Metinlerin yedeği değildir. `report.html` ilk 500 satırı gösterir. Veritabanını, raporları ve kaynakları paylaşma. Hak durumu başlangıçta bilinmiyor. Hiçbir kayıt otomatik yayımlanmaz.

## Kullanıcıya ne kazandırır?

İlk iOS sürümü paket okuyucuyu ve desteklediği içerik türlerini getirir. Sonrasında editör, mevcut türlerdeki yeni kelime, örnek ve görevleri uygulamayı yeniden derlemeden yayımlayabilir. Yeni bir soru tipi veya değerlendirme davranışı için istemci desteği gerekir. Telefon yalnızca veri alır. Paketler kod, çalıştırılabilir kural veya model talimatı taşımaz.

Örneğin editör bir tabloda “der Keks” satırını, bir görselde “Kekse” biçimini bulur. İkisini aynı anlam altında ilişkilendirir. Bir editörün onayladığı bu kaydı kelime kartı, okuma sırasında seçim ve konuşma hazırlığı ortak kullanır. Daha sonra “Kekse” örneği düzeltilince kullanıcının tekrar tarihi değişmez.

## İki ayrı giriş yolu

| Kaynak | İşleme | Çıktı |
| --- | --- | --- |
| Editörün kullanma izni olan PDF, tarama, PNG veya JPEG | İlk sürümde Mac üzerinde seçilen klasör ve yerel işlem | Özel inceleme kuyruğu, onaydan sonra ortak paket |
| Öğrencinin defter fotoğrafı, kişisel PDF’i ve notu | Telefonda mevcut gizlilik kurallarıyla | Yalnız kendi çalışması. Ortak kataloğa otomatik aktarım yok |

Öğrencinin fotoğrafı bellekte kalır. Yüz veya kişi algılandığında işlem durur. İçerik motoru, kişisel kartları, sohbetleri ve sesleri eğitim örneği olarak toplamaz. Editör kaynakları için de kaynak sahibi, izin kapsamı, varsa bitiş tarihi ve silme politikası kaydedilir. İzni belirsiz veya yalnız kişisel kullanıma açık malzeme ortak yayına çıkamaz. Kaynak dosyaları, sayfa kesitleri ve işleme günlükleri Git dışında kalır.

## Veri akışı

```mermaid
flowchart TD
  A[Editör kaynak klasörü] --> B[Dosya doğrulama ve kaynak kaydı]
  B --> C{Sayfada güvenilir metin var mı?}
  C -->|Evet| D[PDFKit metin ve sütunlar]
  C -->|Hayır veya görsel| E[Vision OCR ve satır kutuları]
  D --> F[Kaynak konumuyla aday kayıtlar]
  E --> F
  F --> G[Biçim, dil, anlam ve tekrar kontrolleri]
  G --> H[Editör incelemesi]
  H -->|Düzelt| F
  H -->|Onay| I[Sürümlü içerik kataloğu]
  I --> J[Paket oluştur ve doğrula]
  J --> K[Önizleme ve yayın onayı]
  K --> L[İmzalı sürüm bildirimi ve paketler]
  L --> M[iOS yerel katalog]
  N[Öğrenci defteri] --> O[Cihazda özel çalışma]
```

### 1. Kaynak alma ve ayrıştırma

- Dosya uzantısıyla birlikte gerçek biçimi, boyutu, sayfa ve piksel sınırlarını kontrol et. Bozuk, şifreli veya sınırı aşan girdiyi gerekçesiyle ayır. Dosya adı ve belgedeki bağlantılar komut olarak işlenmez.
- Dosya içeriğinin SHA-256 değeriyle aynı dosyayı tanı. İş anahtarı dosya özeti, ayrıştırıcı sürümü, dil ve sayfa düzeni ayarlarından oluşur. Aynı başarılı iş tekrarlandığında mevcut sonucu döndür. Yeni ayrıştırıcı eski onayları ezmeden yeni adaylar üretir.
- PDF’i sayfa düzeyinde incele. Okunabilir metin katmanını önce kullan. Metin seyrek, bozuk veya satır sırası tutarsızsa ilgili sayfayı ya da yalnız tablo bölgesini görüntüye dönüştürüp OCR uygula. Döndürülmüş taramaların yönünü düzelt. İki yoldan gelen aynı satırı iki kez sayma.
- [WordListFiles](../App/Services/WordListFiles.swift) içindeki bilinen tablo düzenlerini ayrı profiller olarak kullan. Bilinmeyen düzende başlıkları ve sütun aralıklarını doğrula. Satır eşleşmesi belirsizse otomatik eşleştirmeyi durdur. Her sayfaya aynı sabit sütun sınırlarını uygulama.
- [NotebookScanner](../App/Views/NotebookScanner.swift) içindeki Vision yaklaşımını macOS için ayrı bir çıkarıcıda kullan. Almanca, Türkçe ve İngilizceyi kaynak profiline göre seç. Metin, sayfa, üst soldan başlayan normalize kutu, yöntem, varsa OCR güveni ve kaynak dilini birlikte tut. PDF metnine yapay OCR güveni verme.

### 2. İşleme ve inceleme

Ham satırı koru. Arama kopyasında Unicode ve boşlukları düzenle. Büyük harf, artikel, ä, ö, ü ve ß bilgisini sakla. Çoğul ve çekimleri doğrulanmış biçimler üzerinden bağla. Birden çok anlamı olabilen “wirken” için “etki etmek” ile “bir izlenim bırakmak” ayrı anlam kimlikleri alır. Bağlam belirsizse editör seçer.

İnceleme ekranında solda izinli kaynak kesiti ve sayfa numarası, sağda önerilen kart, önceki sürüm ile farklar ve kontrol sonuçları görünür. Editör düzeltir, mevcut anlama bağlar, yeni anlam oluşturur veya reddeder. Her kararda kim, ne zaman, hangi sürümü onayladı bilgisi tutulur. Onaydan sonra yapılan düzenleme yeni revizyon açar. Yapay zekâ ileride çeviri ve örnek önerebilir. Öneriler aynı kontrolden geçer.

| Kontrol | Örnek | Karar |
| --- | --- | --- |
| Satır ve sütun bütünlüğü | “ine”, “die Betreuun”, anlam alanında “die Hälfte yarısı” | Satırı ayır, kaynak görüntüsüyle karşılaştır |
| Dil ve anlam | Türkçe alanı boş, yanlış dil, anlamıyla çelişen örnek | Eksik alanı düzeltmeden yayımlama |
| Çoğul ve çekim | “Kekse” ile “der Keks”, “wirke” ile “wirken” | Doğrulanmış biçimi bağla, belirsiz eşleşmeyi incele |
| Tekrar | İki kaynak aynı sözcüğü veriyor | Kaynak kanıtlarını birleştir, farklı anlamları koru |
| Öğrenme kalitesi | Örnekte hedef sözcük veya onaylı çekimi yok | Editör incelemesine gönder |
| Soru ve görev | Doğru şık yok, aynı anlamda iki şık, geçersiz adım | Paket oluşturmayı engelle |

## Veri modeli

İlk prototipte yerel SQLite ve özel dosya klasörü yeterli. Birden fazla editör gerektiğinde aynı mantıksal tabloları ayrı bir Supabase Postgres şemasına, dosyaları özel depoya taşı. Öğrenme geçmişi tablolarına yazma. Telefonun yalnızca yayımlanmış paketleri okuma yetkisi olsun.

| Kayıt | Temel alanlar | İşlev |
| --- | --- | --- |
| source, source_version | source_id, sha256, rights, expires_at, private_uri | Kaynak ve değişmeyen dosya sürümü |
| ingest_run, page | run_key, parser_version, config_hash, page_no, status, attempts | Başarısız sayfadan devam |
| evidence, candidate | page_id, bbox, raw_text, method, confidence, candidate_id, flags | Çıkarılan kaydın kanıtı ve kalite sorunları |
| item, revision | item_id, kind, revision_no, payload, level, track, status | Kalıcı kimlik ve değişmeyen içerik sürümü |
| revision_evidence, review | revision_id, evidence_id, reviewer, decision, reason, time | Çoklu kaynak ve editör geçmişi |
| relation, legacy_key | from_id, to_id, role, old_scope, old_key | Biçim, anlam, örnek, görev ve eski uygulama anahtarı ilişkileri |
| release, release_item | sequence, schema, channel, item_id, revision_no, checksum | Yayımlanmış sürümün birebir yeniden üretimi |
| daily_slot | track, section, day_offset, position, item_id | Takvim ve içerik sırasının birbirinden ayrılması |

Aynı iş için tek run_key, aynı içerik için tek (item_id, revision_no), aynı takvim konumu için tek (track, section, day_offset, position) kullan. Görünen başlığı anahtar yapma. İçerik geri çekilince kimliğini başka bir kayda verme.

### Örnek paket kaydı

Aşağıdaki özgün örnek yalnızca istemciye gidecek alanları gösterir. Kaynak yolu ve OCR çıktısı editör tarafında kalır.

```json
{
  "id": "sense_000042",
  "revision": 1,
  "kind": "word_sense",
  "level": "A1",
  "lemma": "Keks",
  "article": "der",
  "forms": [
    {"text": "Kekse", "type": "plural"},
    {"text": "Keksen", "type": "dative_plural"}
  ],
  "meaning": {
    "tr": "kurabiye, bisküvi",
    "en": "cookie, biscuit",
    "de": "ein kleines süßes Gebäck"
  },
  "examples": [
    {"id": "example_000138", "de": "Ich bringe ein paar Kekse mit."}
  ],
  "legacyCardID": "der keks"
}
```

## Yayın ve iOS güncellemesi

1. **Derle.** Editör onaylı revizyonları sabitler. Kaynak izni, eksik çeviri, yinelenen kimlik ve kopuk bağıntı kontrolleri çalışır. İlk sürümde küçük, tam JSON paketleri üret. Aynı girdiyi aynı sırada derle. Değişen kayıtlar için fark raporu çıkar.
2. **Yayımla.** Önce test kanalına yükle. Paketler değişmeyen içerik adreslerinde dursun. Paketler hazır olduktan sonra kanalın sürüm bildirimini en son değiştir. Bildirim sıra numarası, şema, gereken minimum uygulama sürümü, dil ve seviye kapsamı, paket boyutu ve SHA-256 değerini taşısın. İmzalama anahtarı yalnız yayın tarafında kalsın. Uygulama güvenilen açık anahtarla bildirimi doğrulasın.
3. **Al.** iPhone açılışta son sağlam kataloğu hemen kullanır. Bağlantı varsa açılıştan sonra günde bir kez veya elle yenilemede bildirim kontrol edilir. Uygulama kapalıyken indirme garantisi verilmez. Günlük içerik önceden indirilmiş paketten çevrimdışı açılır. Hesap ve kişisel ilerleme gönderilmez.
4. **Doğrula ve etkinleştir.** Yalnız izinli sunucudan geçici alana indir. Bildirimin imzasını, sıra numarasını, dosya boyutunu, özeti, şema uyumunu ve içerik ilişkilerini doğrula. Başarıdan sonra yerel katalog işaretçisini tek işlemde değiştir. Devam eden sınav başladığı revizyonla bitsin.
5. **Geri dön.** İndirme yarıda kalırsa eski katalog kalır. Çevrimdışı ilk açılışta gömülü içerik kullanılır. Hatalı yayında daha yüksek sıra numaralı imzalı bildirim önceki sağlam paketi gösterir. Geri çekilen içerik yeni çalışmalardan çıkarılır. Tekrar tarihi ve kişisel kayıtlar korunur.

### İlerlemeyi koruyan geçiş

- [Study.swift](../App/Models/Study.swift) içinde kart anahtarı küçük harfe çevrilmiş kelime. V1’de mevcut çalışma anahtarı korunur. Paket kimliği ile eski anahtar arasında ayrı eşleme tutulur. Bir eski kart iki anlama ayrılırsa tek birincil kayıt eski geçmişi taşır. İkinci anlama otomatik başarı yazılmaz.
- [Academy.swift](../App/Models/Academy.swift) kural kimliği ve alıştırma numarasını kullanıyor. Mevcut numaraları yeniden sıralama. Düzeltilen yazım aynı kimliği, farklı beceriyi ölçen soru yeni kimliği alır.
- [Missions.swift](../App/Models/Missions.swift) görev başlığını, [DailyCourse.swift](../App/Models/DailyCourse.swift) bölüm ve başlığı anahtar olarak kullanıyor. Başlık değişmeden önce eski değerleri sabit kimliklere bağla. Damga, taslak, favori ve arşiv verisini paket içine taşıma.
- Kişisel metin her zaman öncelikli. Yalnız eksik alanlara katalogdan görüntüleme önerisi sağla. İlk denemede yeni katalog sadece okuma katmanına bağlanır. Kullanıcı kayıtlarına toplu dönüşüm uygulanmaz.

## Günlük yayın planı

Editörün yayın tarihi ile öğrencinin çalışma günü farklıdır. Öğrencinin mevcut yerel gün sayacı korunur. İçerik paketini güncellemek yeni gün başlatmaz. Bugün açılan içerik kimlikleri sabitlenir. Aynı gün tekrar açılışta, dil değişiminde veya paket yenilendiğinde alıştırmalar değişmez. İndirilen içerik biterse gömülü alıştırma ve zamanı gelmiş tekrarlar sunulur. Tekrarlar “yeni” olarak etiketlenmez.

| Alan | İlk öneri | Kalite ölçütü |
| --- | --- | --- |
| Konuşma görevleri | Beş temel ifadeyi koru. Her görev için günün iki yeni örneğini ve önceki günleri ayrı göster. | Her örneği ilgili soruya bağla. Doğru alternatifler yanıt kontrolünden geçsin. |
| Kelime ve kalıp | Mevcut iki günlük kalıbı koru. Kart ve örnekleri aynı anlam kimliğine bağla. | Üç dil ve doğal Almanca örnek |
| Gramer | Öğrenme sırasını koru. İşlenen konuya yeni örnek ve alıştırma bağla. | Özet, doğru cevap, gerekçe ve seviye |
| Okuma, dinleme, yazma, konuşma | Mevcut günlük birer görev düzenini onaylı içerikle besle. | Okuma ve dinlemede kanıt, üretim görevlerinde hedef ve örnek cevap |
| Deneme | Yalnız eksiksiz ve gözden geçirilmiş bölümlerden sürümlü setler çıkar. | Sınav türü, bölüm kapsamı ve cevap anahtarı tutarlı olmalı |

**Kapasite hesabı.** 13 görevde her gün ikişer özgün örnek, haftada 182 onaylı cümle gerektirir. İlk denemede yalnız “Birlikte plan yapma” için yedi günlük 14 örnek hazırla. Sonraki yayına kaç gün kaldığını her bölüm için ayrı ölç. Yeterli editör kapasitesi oluşmadan tüm sekmelere günlük yeni içerik sözü verme.

## İlk uygulama planı

| Aşama | Çıktı | Bittiğini nasıl anlarız? |
| --- | --- | --- |
| 1 · Yerel çıkarım | Mac üzerinde Swift komut satırı aracı, PDFKit ve Vision. Python ile iş sırası ve SQLite kayıtları. | Bir özgün metin PDF’i, taranmış sayfa ve telefon görselinden elle etiketlenmiş 30 satır işlenir. Her aday kaynak konumuna döner. İkinci çalıştırmada yeni kopya oluşmaz. |
| 2 · İnceleme | Yerel inceleme ekranı ve paket derleyicisi | 30 satırın her biri onay, ret veya bekleme durumunda izlenir. Bozuk satırlar ve izinsiz kaynaklar pakete girmez. Aynı girdi aynı paket özetini üretir. |
| 3 · iOS pilotu | Gömülü katalogla çalışan yerel paket okuyucu ve uyumluluk eşlemesi | “Kekse” araması üç dilde çalışır. 14 görev örneği yedi günde açılır. Çevrimdışı yeniden başlatma ve gün değişimi test edilir. Paket değişimi sonrası örnek kullanıcı geçmişi birebir korunur. |
| 4 · Kontrollü dağıtım | Test kanalı, imzalı bildirim, özel editör alanı ve geri alma | Bozuk imza, eksik paket, eski istemci, yetersiz depolama ve kesilen ağ durumlarında son sağlam sürüm açılır. Geri alma cihazda doğrulanır. |

İlk üç aşama yerel yürütülebilir. İlk günden sunucu, sürekli çalışan iş kümesi veya haricî yapay zekâ hizmeti gerekmiyor. Sunuculu sürümde editör, inceleyen ve yayımlayan yetkileri ayrılır. İşler en fazla belirlenen sayıda yeniden denenir, başarısız sayfalar incelemeye kalır.

### İzlenecek ölçüler

- Kaynak düzenine göre beklenen satırların bulunma oranı ve doğru kelime–anlam eşleşmesi. Reddedilen ve sessizce atlanan satırları da paydada tut.
- Kaynak konumu bulunan kayıt oranı, eksik dil, tekrar, editör düzeltmesi ve harcanan dakika.
- Bölüm, seviye ve sınav türüne göre onaylı içerikle karşılanabilecek gün sayısı.
- Test cihazlarında paket boyutu, açılış süresi, doğrulama sonucu ve geri alma. Ölçümler ham yanıt, fotoğraf veya kişisel not içermez.

**İlk karar noktası.** Önce editör kaynaklarıyla yerel pilotu ölç. Sunuculu içerik yönetimine geçişi eşzamanlı editör ihtiyacı, onay süresi ve yayın sıklığı belirlesin.
