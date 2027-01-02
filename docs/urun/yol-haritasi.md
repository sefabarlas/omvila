# OMVILA yol haritası (v1 sonrası)

Dilim 1–6 uygulandı. v1'in canlıya çıkışı şirket tescilini bekliyor (mağaza hesapları; SMS sağlayıcısı ve OMVILA banka hesabı canlıda bağlandı, banka hesabı ticari hesap açılana kadar bireysel). Bu belge o süreyi ve sonrasını fazlara ayırır. Kararlar ve gerekçeleri [KARAR-GUNLUGU.md](KARAR-GUNLUGU.md) dosyasındadır; bu belge sırayı ve durumu tutar.

**Nasıl kullanılır:** Bir madde ürün sahibi onayıyla "Onaylandı" olur. Görünümü değiştiren madde önce tasarıma girer ([tasarim-akisi.md](../standartlar/tasarim-akisi.md)). Onaylanan maddeler `docs/dilimler/` altında kabul kriterli bir dilim belgesine dönüşür (Dilim 7, 8…). Bu belgede olmayan bir özellik koda geçmez.

**Durum:** Öneri · Karar bekliyor · Onaylandı · Tasarımda · Yapılıyor · Bitti
**Büyüklük:** K (birkaç PR) · O (bir dilim parçası) · B (tek başına bir dilim)

## Faz A: Canlıya hazırlık (şirketten bağımsız)

Amaç: Şirket tescili gelince v1'i günler içinde açabilmek.

| # | İş | Neden | Bağımlılık | Büyüklük | Durum |
|---|---|---|---|---|---|
| A1 | Canlı ortam: compose, gizli değer yönetimi, dağıtım akışı, yedekleme ve geri yükleme provası | Test sunucusu var; canlı ayrı anahtarlarla ve yedekli olmalı | Barındırma kararı (T-07) | O | Barındırma kararı verildi ([ADR-0011](../mimari/adr/0011-barindirma.md), 2026-12-08); uygulama planı [canli-ortam.md](../mimari/canli-ortam.md). Uygulandı (2026-12-10): sunucu ve depo, sertleştirme, canlı yığın, WAL-G yedeği ve ilk geri yükleme provası, CI'dan onaylı dağıtım, anonim uçlarda hız sınırı, uygulama alt adlarının DNS'i. Açılış günü kalan: `omvila.com.tr` ve `www`'nun DNS'i (Yakında sayfası o güne kadar testte) |
| A2 | İzleme ve hata takibi (T-10) | Canlıda sorunu kullanıcıdan önce görmek | A1 | K | Bitti (2026-12-11): test ve canlı sunucuda kurulu; deneme uyarısı e-postası iki sunucudan da doğrulandı ([izleme.md § 6](../mimari/izleme.md#6-kurulum-sunucu-başına-bir-kez)). Araç kararı [ADR-0012](../mimari/adr/0012-izleme-ve-hata-takibi.md) (kendi sunucumuzda OpenTelemetry Collector, Prometheus, Loki, Alertmanager, Grafana; istemci hata bildirimi v1'de yok) |
| A3 | Güvenlik gözden geçirmesi (OWASP listesi) ve yük testi (müsaitlik, rezervasyon) | Açılışta salonların verisi ve takvimi güvende olmalı | — | O | Bitti ([a3-guvenlik-ve-yuk.md](../mimari/a3-guvenlik-ve-yuk.md)) |
| A4 | KVKK veri envanteri ve VERBİS hazırlığı | Yasal yükümlülük | Hukuk metinleri (H-01…H-05) | K | Bitti ([hukuk/kisisel-veri-envanteri.md](../hukuk/kisisel-veri-envanteri.md); VERBİS kaydı bugün zorunlu değil, T-169; hukukçu incelemesi H-02, H-03 ile; eksik tedbirler ayrı iş) |
| A5 | SMS sağlayıcısı ön hazırlığı: iki adayın karşılaştırması, adaptörün ayar arkasında yazılması | Hesap açılınca yalnız anahtar girilsin (T-03) | Sağlayıcı seçimi; deneme hesap açılınca | O | Bitti: sağlayıcı Mutlucell (15 Ara 2026; Verimor OMVILA başlığını reddetti), adaptör `Sms:Provider=Mutlucell` arkasında, Verimor adaptörü yedek (T-03); OMVILA başlığı onaylandı, gerçek SMS test sunucusundan doğrulandı (D1) |
| A6 | iOS: TestFlight ve APNs | Apple bireysel hesap şimdi açılabilir (T-134) | Ürün sahibinin Apple hesabı | K | Bitti (2026-12-12): iki uygulama TestFlight'ta (test ortamı); TestFlight sürümünde push (APNs üretim) iPhone'da doğrulandı (T-134 (5)). iOS CI işi ayrı adım |
| A7 | Salon sahipleriyle prototip testi (3–4 salon, birkaç müşteri) | Ürünün en büyük bilinmeyeni; Faz B ve C'nin sırasını belirler | Test sunucusu ve demo verisi (hazır) | — | Öneri |
| A8 | **Salon yönetimi OMVILA İşletme'de** ([Dilim 10 taslağı](../dilimler/dilim-10-isletme-uygulamasi-yonetim.md)): telefonla kayıt ve kurulum, ardından kasa, paket ve müşteri işleri, en son sahip işleri (rapor, abonelik, kontör) | Çoğu salonda bilgisayar yok, işletmeler telefonla çalışıyor. Bugün kayıt, kurulum ve yönetim yalnız panelde ve panel telefona uygun değil (en dar kırılım 899 px), yani bilgisayarı olmayan salon hesap açamıyor | Tasarım; yeni uç yok. Parça 1 (kayıt ve kurulum) canlıya çıkıştan önce önerilir (S-32) | B | Uygulandı (12 Ara 2026; Parça 1–3, [karşılaştırma](../dilimler/dilim-10-tasarim-karsilastirma.md)); ürün sahibi demosu yapıldı (28 Ara 2026'da bildirildi) |
| A9 | **Aynı imaj kuralı:** her sürüm Actions'ta bir kez derlenip GHCR'a konur; test sunucusunda denenen imaj özeti onaylı dağıtımla canlıya çıkar, canlıda derleme yapılmaz | Bugün test ve canlı ayrı derleniyor; testte denenen derleme canlıdakiyle birebir aynı değil. Web yüzeyleri (salon paneli, platform paneli, rezervasyon, tanıtım) API ve site adresini derlemede gömüyor; api imajı zaten ortamdan bağımsız | A1 | K | Bitti (17 Ara 2026; #537–#541): web yüzeyleri adresi çalışma zamanında okur (paneller `/config.js`, rezervasyon sunucu ortamı, tanıtım `/config.json`); `imajlar` iş akışı imajları main'de bir kez derleyip GHCR'a iter; test dağıtımı özeti çekip `test` kaydı açar; `canli-dagitim` yalnız bu kayıttaki özeti çeker. 17 Ara 2026: Actions değişkenleri girildi, GHCR paketleri herkese açık, test ortamı ilk kez GHCR özetleriyle dağıtıldı (`test` kaydı açıldı). Canlı sunucu komutu güncellendi; ilk `canli-dagitim` (`9c7b15c7`) testteki özetlerle yapıldı. Bitti. Ayrıntı: [ADR-0013](../mimari/adr/0013-ayni-imaj.md) |
| A10 | **WhatsApp bildirimleri** (D6'dan alındı; [KARAR-GUNLUGU.md](KARAR-GUNLUGU.md) § WhatsApp kararları) | Rakiplerin çoğu hatırlatmayı WhatsApp'tan gönderiyor; hizmet mesajı SMS ile aynı fiyatta | Meta görünen ad incelemesi ve işletme doğrulaması; Verimor API anahtarı; tasarım (opt-in, bildirim ayarları, şablonlar) | B | Onaylandı (12 Ara 2026). Meta portföyü ve WhatsApp hesabı hazır; 11 hizmet şablonu ve `giris_kodu` Meta'ca onaylı, görünen ad "Omvila" bağlı, işletme doğrulaması değerlendirmede (16 Ara 2026); Verimor'a teknik sorular (T-176). Kod sahte sağlayıcıyla başlar. 14 Ara 2026: canlıya bu kanalla çıkılır, SMS kapalı yedek; doğrulama kodu da bu işin kapsamında (T-177). Kod uygulandı (14 Ara 2026, #514: sunucu, panel, rezervasyon, iki mobil uygulama); sağlayıcı varsayılanı kapalı, gerçek gönderim şablonların Meta onayını bekliyor (T-177 açılış öncesi listesi) |

## Faz B: v1 sonrası ilk iyileştirmeler

Önce görseller gelir: salon ve rezervasyon sayfası görsel olmadan eksik görünüyor ve dosya altyapısı (B1) diğer görsellerin ön koşulu.

| # | İş | Neden | Bağımlılık | Büyüklük | Durum |
|---|---|---|---|---|---|
| B1 | **Marka logosu yükleme** ve ortak dosya altyapısı (`IFileStorage`, S3 uyumlu; T-08) | Tasarımda "Logo yükle" var, uç yok (T-12); `Brand.LogoUrl` modelde. Kurallar: ≤ 2 MB, resim yeniden kodlanır, ayrı alan adından sunulur (guvenlik-kvkk.md) | Canlı depolama yeri: yurt içi S3 uyumlu depo (ADR-0011); S3 uygulaması A1'de | K | Uygulandı (T-159) |
| B2 | **Personel fotoğrafı** | Rezervasyon sayfasında personel seçimi ve takvimde baş harf avatarı yerine fotoğraf; müşteri kimi seçtiğini görür | B1, tasarım | K | Uygulandı (T-160) |
| B3 | **Salon galerisi** | Rezervasyon sayfasındaki salon kartında salonun ve işlerinin fotoğrafları. Salonun kendi bağlantısında gösterilir; keşif değildir (kural 2) | B1, tasarım | O | Uygulandı (T-165) |
| B4 | Panelden eklenen randevuya kapora (S-08) | Telefonla randevu alan salon da kapora istiyor; kapora altyapısı hazır | Tasarım | O | Uygulandı (T-161) |
| B5 | Personelin kendi randevusunu iptal etmesi ve kapora işaretlemesi, marka ayarıyla (S-07) | v1'de kapalı | — | K | Uygulandı (T-162) |
| B6 | Paket: "Gelmedi"de yanan seansı elle geri verme (S-09), paket devri (`IsTransferable`), kısmi iade hesabı (S-10) | v1'de iade tutarını salon elle giriyor | İade için karar (S-10) | O | Seans geri verme ve devir uygulandı (T-164); kısmi iade karar bekliyor (S-10) |
| B7 | Gece yarısını aşan çalışma aralığı | v1'de aralık gece yarısını geçemez | — | K | Uygulandı (T-163) |
| B8 | Hizmeti pasifleştirme (T-43 (7)) | v1'de hizmet silinemez ve pasifleştirilemez; yanlış girilen hizmet yalnız "Online randevuya açık" kapatılarak rezervasyon sayfasından kalkar. Panel ve İşletme'de düğme eklendi. Silme yok: geçmiş randevu, tahsilat ve prim hizmete bağlı | Tasarım | K | Uygulandı (T-193) |
| B9 | İptal penceresinde alınmış kaporayı hatırlatma | Kaporası alınmış randevu iptal edilirken pencere kaporadan söz etmiyor; iade iptalden sonra yan paneldeki kapora satırından işaretleniyor (T-84, TC-48) | Tasarım | K | Bekliyor (demo turu önerisi, 19.12.2026; açılıştan sonra) |

## Faz C: Fikir havuzu

Her madde önce ürün sahibinin onayını, sonra tasarımı bekler. Sekiz fikir 8 Aralık 2026'da ürün sahibiyle değerlendirildi ([KARAR-GUNLUGU.md](KARAR-GUNLUGU.md) § Faz C kararları). **Sıra:** C1 → C5 → C6 → C4 → C3 → C2; C7 ve C8 (profil resmi) ertelendi. Prototip testinin (A7) sonucu sırayı değiştirebilir, en çok C2 ve C3'ün yerini.

| # | İş | Neden | Bağımlılık | Büyüklük | Durum |
|---|---|---|---|---|---|
| C1 | Tekrar randevu listesi | Olağan aralığını geçen müşteriler panelde listelenir ("5 haftadır gelmedi"); mesaj gitmez, salon kendisi arar (İYS gerekmez) | Tasarım | K–O | Bitti ([Dilim 7](../dilimler/dilim-07-tekrar-randevu.md), 9 Ara 2026; tasarım `salon-paneli/MusterilerTekrar`, `MusterilerTekrarBos`, `GenelBakis`) |
| C2 | Paralel kalem (farklı personelle aynı anda iki kalem) | Güzellik salonunda saç ve manikür birlikte | Müsaitlik motorunun çekirdeği; A7 geri bildirimi | B | Onaylandı, sıra 6. Motorun çekirdeğini değiştirdiği için en son; A7'de talep görülmezse yeniden değerlendirilir |
| C3 | Ürün satışı ve stok | Salonlar ürün satıyor; kasaya kalem, stok düşümü. Rakiplerde var | Tasarım | B | Uygulandı ([dilim 11](../dilimler/dilim-11-urun-satisi-stok.md), [karşılaştırma](../dilimler/dilim-11-tasarim-karsilastirma.md)); ürün sahibi demosu yapıldı (19 Aralık 2026). Yalnız salonda satılır; tasarım ve kurallar (T-175) onaylandı (12 Aralık 2026) |
| C4 | Hediye çeki | Salonda satılır, kasaya kaydedilir, randevuda kullanılır. Online ödeme yok (kural 1) | Tasarım; ön ödemeli araç için kısa hukuk teyidi | O | Uygulandı ([dilim 9](../dilimler/dilim-09-hediye-ceki.md)); ürün sahibi demosu yapıldı (19 Aralık 2026); hukuk teyidi (H-06) bekliyor. Yalnız salonda satılır ve kullanılır |
| C5 | Rezervasyon düğmesi ve paylaşım görselleri | Salonun kendi web sitesine eklenen düğme, Instagram profil bağlantısı için görseller | Hikâye görseli: yok (tasarım hazır, `bildirim-dagitim/Hikaye.png`, T-40); site düğmesi: tasarım | K | Uygulandı (8 Ara 2026): hikâye görseli (T-40) ve sitenize randevu butonu (T-172, tasarım `salon-paneli/AyarlarRezervasyon`) |
| C6 | Sadakat kartı | Örneğin her 10 randevuda bir hizmet hediye; ödeme işlemi yok | Tasarım | O | Uygulandı ([Dilim 8](../dilimler/dilim-08-sadakat-karti.md), 9 Ara 2026; tasarım `salon-paneli/AyarlarSadakat`, `MusteriKarti`, `SadakatDuzelt`, `OdemeAlHediye`, `rezervasyon-sayfasi/Randevum`, `musteri-uygulamasi/Paketler`); ürün sahibi demosu yapıldı (19 Aralık 2026). İlerleme SMS'le bildirilmez (İYS) |
| C7 | Birden çok markaya üyelik (S-16) | Ayrı markaları olan sahipler (çok şubeli zincir tek markada bugün destekleniyor) | Gerçek talep | O–B | Ertelendi. Kiracı izolasyonuna dokunur; talep görülünce yeniden |
| C8 | Müşteri fotoğrafı | Müşteri kartında fotoğraf. Bugün guvenlik-kvkk.md'de "tutulmayan veri"; önce/sonra fotoğrafı sağlık verisine kayabilir (kural 4) | Hukuk görüşü (S-28, H-02) | K | Önce/sonra fotoğrafı reddedildi (kural 4); profil resmi ertelendi, H-02 görüşünden sonra yeniden |

### Onaylanan maddelerin kapsam notları

Kapsam notları dilim belgesine dönüşürken kabul kriteri olur. Her biri önce tasarıma girer.

- **C1 Tekrar randevu listesi.** Müşterinin olağan aralığı tamamlanan randevularından hesaplanır; aralığı belirgin biçimde geçen ve yaklaşan randevusu olmayan müşteri panelde listelenir ("5 haftadır gelmedi"). Listeden müşteri kartı açılır, salon arar. OMVILA mesaj göndermez; otomatik "geri dönün" SMS'i kampanya iletisidir ve D5'e (İYS) bağlıdır. Olağan aralık ve eşik `sureler-ve-ayarlar.md`'de ayar olur. **Tasarım kararları (ürün sahibi, 8 Ara 2026):** liste Müşteriler'de "Tekrar zamanı" çipidir, Genel bakış › Dikkat isteyenler'de bir satır listeye götürür (liste boşken satır yok); yeni menü yok. Olağan aralık, en az 3 tamamlanan randevusu olan müşterinin son 5 ziyaret aralığının ortancasıdır; geçen süre aralığın 1,5 katını aşınca ve yaklaşan randevu yoksa müşteri listeye girer, sıra geçen süre / aralık oranıdır. Salon "Arandı" ile işaretler; müşteri 14 gün listeden düşer, işaret müşteri kartında görünür. Sayılar varsayılan ayardır. Personel rolünde liste ve satır yoktur (telefon maskeli).
- **C5 Rezervasyon düğmesi ve paylaşım görselleri.** Önce tasarımı hazır olan Hikâye görseli (`bildirim-dagitim/Hikaye.png`, T-40) panelden indirilir. Ardından salonun kendi sitesine yapıştırdığı "Randevu al" düğmesi (kopyalanan HTML parçası, salonun bağlantısına gider; çerçeve içinde rezervasyon akışı yok). Salonun kendi bağlantısıdır, keşif değildir (kural 2).
- **C6 Sadakat kartı.** Salon kuralı tanımlar (örneğin her N tamamlanan randevuda bir hizmet hediye). Damga `Completed` randevuyla düşer, iptalde geri alınır. İlerleme rezervasyon sayfasında, müşteri uygulamasında ve müşteri kartında görünür; SMS veya push ile "1 randevu kaldı" gönderilmez (kampanya iletisi sayılır, İYS). Hediye hakkı kasada kullanılır; ödeme işlemi yoktur.
- **C4 Hediye çeki.** Yalnız salonda satılır, tahsilat kasaya kaydedilir (nakit, salonun POS'u, havale); kod, tutar ve son kullanma tarihi taşır, randevu ödemesinde yöntem olarak kullanılır. Online satış ve online kullanım yoktur (kural 1). Tek salona bağlı ön ödemeli araç olduğu için hukukçuya kısa teyit sorulur; tasarım bunu beklemez.
- **C3 Ürün satışı ve stok.** Ürün kataloğu, kasaya ürün kalemi, stok düşümü ve sayımı, raporlarda ürün satışı. Ürün primi ve tedarikçi siparişi dilim belgesinde ayrıca karara bağlanır. Tek başına bir dilimdir.
- **C2 Paralel kalem.** Farklı personelle aynı anda iki kalem; müsaitlik motorunun "kesintisiz zincir" varsayımı (musaitlik.md) değişir. Önce motor için ayrı bir tasarım belgesi ve test listesi yazılır.

## Faz D: Şirket tesciline bağlı

| # | İş | Bağımlılık | Durum |
|---|---|---|---|
| D1 | Gerçek SMS gönderimi ve başlık onayı (T-03) | Şirket, sağlayıcı sözleşmesi; A5 | Başlık onaylandı (Mutlucell, 15 Ara 2026), gerçek gönderim test sunucusunda doğrulandı. Canlıda SMS açıldı (15 Ara 2026): doğrulama kodu canlıdan gerçek telefona ulaştı. Teslim raporu sorgusu #522 ile gelir |
| D2 | Mağaza yayını: Play bireysel hesap ve kapalı test, imza, iOS Firebase (T-134, K4) | Şirket; A6 | Sürüyor: Play'de iki uygulama 02.01.2027'den beri dahili testte, kapalı test kaldı. Adımlar, metinler ve gizlilik formları [magaza-yayini.md](../mimari/magaza-yayini.md)'de; App Store şirketi beklemez, inceleme girişi ve İşletme'de hesap silme kararını bekler |
| D3 | OMVILA banka hesabı ve fatura (S-14) | Şirket | Banka hesabı canlıda bağlandı (15 Ara 2026): ticari hesap açılana kadar bireysel hesap; ticari hesaba geçişte yalnız `production.env` değişir. Plan ve kontör paketi fiyatları canlıda girildi (2026-12-19 denetiminde görüldü, [yayin-plani.md](../mimari/yayin-plani.md) D13); fatura bunlarla kesilir |
| D4 | Abonelikte kartla otomatik çekim (T-06) | Şirket, sağlayıcı seçimi | Bekliyor |
| D5 | Kampanya SMS'i ve İYS entegrasyonu (T-09) | D1 | Bekliyor |
| D6 | WhatsApp bildirimleri | — | Faz A'ya alındı (A10, 12 Ara 2026) |

Şirket tescilinden bağımsız ama v1'in kapanışı için gereken: dilim demoları ve açık soru onayları ([dilimler/README.md](../dilimler/README.md)), hukukçu incelemesi (H-01…H-05).

## Faz E: Yeni sektörler

Amaç: randevuyla çalışan başka işletme türlerine açılmak. Bugünkü altyapı "bir uzman, bir müşteri, işletmenin yerinde" düzenine uyar; bu düzene uyan türler önce gelir. Değerlendirme 28 Aralık 2026'da yapıldı. Sıra ürüne uygunluğa göredir: sektörlerin işletme sayısı ve talebi ölçülmedi. **Sıra önerisi:** E1 → E2 → E3; E4 ve E5 talep görülürse.

| # | İş | Neden | Bağımlılık | Büyüklük | Durum |
|---|---|---|---|---|---|
| E1 | **Yeni işletme türleri, ilk dalga:** dövme ve piercing; pet kuaförü; kişisel antrenör, birebir pilates ve yoga; özel ders; fotoğraf stüdyosu, danışmanlık ve koçluk | Müsaitlik motoru değişmeden çalışır; kapora, seans paketi ve tekrarlayan randevu hazır | Tasarım (kayıt ekranı, tanıtım sayfaları, nötr metinler); sözleşme (`IndustryCode`) | O | Onaylandı (28 Ara 2026); [Dilim 14](../dilimler/dilim-14-yeni-isletme-turleri.md), tasarım bekliyor |
| E2 | **Grup dersi ve kontenjan:** bir uzmana aynı saatte birden çok müşteri | Reformer pilates, yoga, dans, dövüş sanatları, atölye, yüzme. Bugün çakışma engeli bir uzmana aynı saatte tek randevu yazar | Müsaitlik motorunun çekirdeği ve çakışma kısıtı; önce ayrı tasarım belgesi ve test listesi | B | Öneri |
| E3 | **Oda ve cihaz takvimi** (T-14, T-48) | Oto yıkama, lastik ve servis, cihazlı epilasyon, solaryum, kayıt stüdyosu; mevcut spa ve güzellik salonları da kullanır. Kural motorda uygulandı ve test edildi; tablo, uç ve ekran yok | Tasarım, sözleşme; oto için plaka alanı (kişisel veri) | O–B | Öneri |
| E4 | Uzmansız kiralama | Tenis, padel, halı saha, toplantı odası | E3 | O | Öneri |
| E5 | Müşterinin adresinde hizmet: adres ve yol süresi | Evde bakım, temizlik, tamir, gezici kuaför | Adres yeni kişisel veridir (guvenlik-kvkk.md); yol süresi motorda yok | B | Öneri |

### Kapsam notları (öneri)

- **E1 İlk dalga.** Her tür için `IndustryCode`, hazır hizmet listesi ([hazir-hizmet-listeleri.md](hazir-hizmet-listeleri.md)) ve tanıtım sayfası eklenir. Müşterinin gördüğü "Salonda ödenecek", "Salonu ara" gibi metinler işletme türünden bağımsız yazılır. Mağazadaki eski uygulama sürümlerinin yeni kodlarla bozulmadığı denetlenir. Özel derste 18 yaş altı için randevuyu veli kendi adı ve telefonuyla alır; öğrenci alanı açılmaz. Kaş-kirpik, makyaj, kalıcı makyaj ve ayak bakımı güzellik kapsamındadır; hazır liste ve tanıtım sayfası yeter.
- **E1 Talep sınaması:** ürün sahibi beklememeye karar verdi (28 Aralık 2026); tanıtım sayfalarının sırası reklamdaki ilgiye göre belirlenir.

### Hukuk görüşünü bekleyen türler

| Tür | Engel | Soru |
|---|---|---|
| Diş, doktor, fizyoterapi, psikolog, medikal estetik | Sağlık yazılımı kaydı; randevunun sağlık verisi sayılması (ürün kuralı 4) | H-12 |
| Veteriner | Meslekte reklam yasağı; teknik olarak E1'e uygun | H-13 |
| Avukat | Site içeriği ve yönlendirme bağlantısı sınırları | H-13 |

### Kapsam dışı (öneri)

Restoran ve otel (masa ve gece mantığı ayrı üründür); hastane, noter ve araç muayene (kendi merkezi sistemleri var); fal ve benzeri (yasal risk).
