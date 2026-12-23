# Yayın planı: 26 Aralık 2026 açılışı

Hedef: OMVILA'nın salonlara açılışı **26 Aralık 2026 Cumartesi**. Bu belge açılışın ölçütlerini, 19–26 Aralık takvimini, açılış günü adımlarını ve geri dönüş planını tutar. Canlı ortamın kendisi [canli-ortam.md](canli-ortam.md), izleme [izleme.md](izleme.md), test ortamı [test-ortami.md](test-ortami.md) belgelerindedir. Sunucu adresleri ve gizli değerler bu belgeye yazılmaz.

**Sorumlular:** *Ürün sahibi* (karar, dış hesaplar, onaylı dağıtım, DNS, gizli değer girişi) ve *ajan* (kod, belge, betik, salt okunur denetim; sunucuda yazma işlemi yalnız ürün sahibinin onayıyla). Diğer oturumların işi kendi satırında anılır: WhatsApp kanal tercihi (K3), hukuk metinleri, App Store hazırlığı.

## 1. Canlı ortam denetimi (19 Aralık 2026)

Canlı ve test sunucusuna SSH ile salt okunur bakıldı; hiçbir şey değiştirilmedi, yeniden başlatılmadı. `production.env`'den yalnız değişken adları okundu.

| # | Konu | Bulgu | Durum |
|---|---|---|---|
| D1 | Sürüm | Canlıda `a8c726e3` (#570, 18.12 11:05 UTC), testle aynı commit ve özetler; `main` 10 commit ileride. 13 kapsayıcının hepsi ayakta, sağlık denetimi olanlar `healthy`; `api.omvila.com.tr/health/ready` 200; sunucu 8 gündür açık | ✅ |
| D2 | **Disk** | Kök dosya sistemi **%84** (61/76 GB). `DiskDoluyor` uyarısı 18.12 11:07'den beri açık; `DiskDolu` eşiği %85. Nedeni Docker derleme önbelleği: 44 GB (36 GB geri kazanılabilir), A9 öncesi sunucuda yapılan derlemelerden kalma. Veritabanı birimi 576 MB | ✅ #581; tek seferlik temizlikle 19.12'de %32 |
| D3 | Test sunucusu diski | %81, derleme önbelleği 66 GB; aynı uyarı açık. Açılışa kadar `omvila.com.tr` Yakında sayfası ve canlının dış erişilebilirlik denetimi bu sunucuda | ✅ #581; 19.12 temizlikle %18 |
| D4 | **`infra.job_runs`** | 9 günde 1,42 milyon satır, 345 MB (veritabanının tamamı 359 MB, canlı veri yokken). Saniyede bir çalışan `DispatchIntegrationEvents` ve `DispatchNotifications` her çalışmayı yazıyor, silen iş yoktu. Yerel `pg_dump` bu yüzden günde ~6 MB büyüyor (21 → 45 MB) | 🔴 #580 (7 gün saklama) |
| D5 | Gece yedeği | `omvila-backup.timer` 00:30 UTC (03:30 TSİ). Son başarı 19.12 00:39 UTC; WAL-G'de 10.12'den bu yana 11 tam yedek, 15'ten eskiler silinir; yerel `pg_dump` 7 gün | ✅ |
| D6 | WAL arşivi | `pg_stat_archiver`: 12.578 arşiv, 8 hata (hepsi 10.12, #392 öncesi), son arşiv dakikalık. `archive_timeout = 60s` günde ~1.440 bölüm yazar; yedek kovası 19.12'de panelden ölçüldü: 690,7 MB, 13.055 nesne (100 GB kotanın %0,7'si; 10.12'den bu yana günde ~75 MB); versioning ve object lock (14 gün) açık | ✅ 19.12 |
| D7 | Geri yükleme provası | 10.12'de iki kez, canlı veri yokken; IBAN çözme denenememişti. 19.12'de canlı veriyle yeniden yapıldı: 64 sn, satır sayıları tutuyor, IBAN 1/1 çözüldü ([canli-ortam.md](canli-ortam.md) § 5) | ✅ 19.12 |
| D8 | Sertifikalar | `salon`, `admin`, `api`, `r` 10 Mart 2027'ye, `grafana` 11 Mart 2027'ye kadar (Let's Encrypt; Caddy kendisi yeniler) | ✅ |
| D9 | Alan adları | `salon`, `admin`, `api`, `r`, `grafana` canlıyı gösteriyor. `omvila.com.tr` ve `www` test sunucusunda (Yakında; `www` 302). Canlıda `SITE_TLS=tls internal` var. Canlıdaki tanıtım sitesi (Host başlığıyla denendi): `/`, `/fiyatlar/`, `/yasal/*` 200, `robots.txt` açık, `/giris` panele yönleniyor; `/yakinda/` canlıda da yayında | ✅ açılışta geçiş (§ 5) |
| D10 | E-posta DNS | MX Zoho'da; SPF, DKIM, DMARC daha önce kuruldu | ✅ |
| D11 | İzleme | Canlı ve testte açık tek uyarı `DiskDoluyor`; `KarsiSunucuErisilemiyor` yok. Uyarı e-postası 11.12'de iki sunucudan doğrulanmıştı | ✅ (D2 düzelince kapanır) |
| D12 | Giriş kanalı | Canlıda SMS açık (Mutlucell). `WHATSAPP_PROVIDER` ve anahtarı dolu, **`WHATSAPP_ALLOWED_RECIPIENTS` dolu**: WhatsApp yalnız listedeki numaralara gidiyor (deneme kipi), diğer herkes SMS alıyor. Outbox'ta 16 SMS, 4 WhatsApp, 9 push gönderilmiş | 🟡 kanal kararı (§ 4) |
| D13 | Plan ve kontör fiyatları | Canlı veritabanında üç plan (549, 1.290, 2.490 ₺) ve üç kontör paketi (349, 1.490, 4.990 ₺) fiyatlı; tanıtım sitesindeki `pricing.json` ile aynı. `acik-sorular.md` S-14 ve yol haritası D3 "henüz boş" diyordu, düzeltildi | ✅ |
| D14 | Mağaza inceleme girişi | `AUTH_OTP_REVIEW_PHONES` ve `AUTH_OTP_REVIEW_CODE` dolu: inceleme numaraları sabit kodla giriyor. `env.example`'a göre inceleme bitince boşaltılır | ✅ karar 19.12: açılışta açık kalır, iki mağaza da onaylayınca boşaltılır (§ 7.6) |
| D15 | Canlıdaki kayıtlar | 2 marka (`omvila-guzellik-salonu` 15.12, ürün sahibinin denemesi; `kuafor-defne` 17.12, mağaza inceleme demosu), 19.12'de 9 kullanıcı | ✅ karar 19.12: ikisi de kalır (§ 7.5) |
| D16 | `production.env` boş değerler (yalnız adlar) | `CALENDAR_PROVIDER`, `CALENDAR_GOOGLE_CLIENT_ID`, `CALENDAR_GOOGLE_CLIENT_SECRET` (K7: Google Takvim kapalı, beklenen); `EMAIL_FROM_ADDRESS` (varsayılan `bildirim@omvila.com.tr`); `PRIVACY_NOTICE_VERSION` (rezervasyon sayfasının yedek değeri; salon kartı sürüm gönderir); `ANDROID_CERT_SHA256` (Android uygulama bağlantıları 404, Play yayınına bağlı); `ILETISIM_TELEFON`, `ILETISIM_VERGI` (artık GitHub Actions değişkeni, bu satırlar kullanılmıyor). Tanımsız ama isteğe bağlı: `OMVILA_BANK_NAME`, `UPTIME_CHECK_URL` | ✅ açılışı durdurmaz |
| D17 | Gizli dosya | `production.env` izin 600, sahibi `deploy`; sunucuda 16.12 tarihli bir yedek kopyası da var (600) | ✅ |
| D18 | Günlük uyarıları | Son 24 saatte api ve worker'da yalnız ASP.NET DataProtection anahtar halkası uyarısı (kalıcı değil). Uygulama DataProtection kullanmıyor (`IbanProtector`, `ConfiguredSecretKey`), zararsız | ✅ |
| D19 | Açılış duyurusu listesi | Test veritabanında `platform.launch_notifications` 1 kayıt | ✅ taşıma § 5 |
| D20 | Belge uyumsuzluğu | `env.example`'da "SMS boş = canlıya çıkıştaki durum" yazıyordu; SMS 15.12'den beri açık (#581'de düzeltildi). `canli-ortam.md` § WhatsApp'ı açma "yapılmadı" diyor; canlıda deneme kipi açık (D12) | 🟡 kanal kararıyla birlikte güncellenir |

### Alan adı değişikliği (19.12, Z10)
Ürün sahibi rezervasyonu `r.omvila.com.tr`'den çıplak `omvila.com.tr`'ye aldı; tanıtım sitesiyle aynı kökü paylaşır (`deploy/production/Caddyfile` § kok-yollari). Sıra:
1. **Kod** (bu değişikliğin PR'ı) birleşir ve test sunucusuna gider: test ortamında rezervasyon `www.test.omvila.com.tr/<salon>`, `r.test` oraya 301. Test sunucusunun `staging.env`'inde `RANDEVU_URL`/`RANDEVU_HOST` yazılıysa silinir (yoksa eski adres kalır).
2. **Canlı ortam dosyası:** `production.env`'de `RANDEVU_URL` ve `RANDEVU_HOST` satırları varsa silinir; `SITE_YAKINDA` eklenmez (ürün sahibi 19.12: açılışa kadar da tam tanıtım sitesi); `SITE_TLS=tls internal` DNS'e kadar kalır.
3. **Ayrılmış adlar:** canlıdaki ve testteki markaların `slug`'ı yeni ayrılmış adlarla (`yasal`, `yakinda`, `ekranlar`, `imza`, uygulama ekran adları; `Slug.cs`) çakışıyorsa önce değiştirilir (D15: canlıda 2 marka).
4. **Canlıya dağıtım** (`canli-dagitim`), sonra **DNS:** Cloudflare'de `omvila.com.tr` ve `www` A kayıtları canlı sunucuya (proxy kapalı); `SITE_TLS` satırı silinir, `up -d caddy`. Doğrulama: `/` tanıtım ana sayfası, `/<salon>` rezervasyon, `/r/<kod>` randevu sayfası, `https://r.omvila.com.tr/<salon>` 301 köke, `/.well-known/apple-app-site-association` 200. Test sunucusundaki Yakında bloğu bundan sonra kaldırılır (İ6).
5. **WhatsApp şablonları:** bağlantı içeren 10 şablon (`randevu_onaylandi`, `randevu_talebi_alindi`, `randevu_hatirlatma`, `randevu_saati_degisti`, `randevu_iptal_edildi`, `randevu_iptal_kapora_iadesi`, `talep_iptal`, `bekleme_yer_acildi`, `kapora_bekleniyor`, `kapora_alindi`) Verimor panelinden `https://omvila.com.tr/…` metniyle yeniden onaya gönderilir (✅ 20.12 onaylı); metinler `bildirimler.md`'deki gibi. Onay gelene kadar canlıdaki WhatsApp mesajı eski metinle reddedilebilir; SMS yedeği açık olduğundan mesaj SMS'ten gider.
6. **Mağaza:** müşteri uygulamasının yeni yapısı (`applinks:omvila.com.tr`, `BOOKING_URL=https://omvila.com.tr`) TestFlight'a (✅ 19.12, yapı 125); incelemede bekleyen eski yapı varsa yenisiyle değiştirilir.

## 2. Açılış ölçütleri

### Zorunlu (biri eksikse açılmaz)
| # | Ölçüt | Sorumlu | Son tarih | Durum |
|---|---|---|---|---|
| Z1 | Canlı yığın sağlıklı; açılış sürümü testte denenmiş özetlerle `canli-dagitim`'den dağıtılmış | Ürün sahibi (onay), ajan (seçim ve doğrulama) | 24.12 | ✅ altyapı hazır |
| Z2 | Canlı disk %70'in altında, açık kritik uyarı yok | Ürün sahibi (temizlik onayı), ajan | 20.12 | ✅ 19.12 temizlikten sonra %32, uyarı kapandı |
| Z3 | Son gece yedeği 26 saatten yeni; canlı veriyle geri yükleme provası başarılı (IBAN çözme dahil) | Ajan (prova), ürün sahibi (onay) | 22.12 | ✅ prova 19.12; yedeğin yaşı açılış sabahı denetlenir |
| Z4 | En az bir giriş kanalı canlıda çalışıyor ve kanal kararı (§ 4) verilmiş; `WHATSAPP_*` satırları karara uygun | Ürün sahibi | 23.12 | ✅ 23.12: B, SMS ile açılış (§ 7.2). `WHATSAPP_PROVIDER` ve `WHATSAPP_ALLOWED_RECIPIENTS` boş, `SMS_PROVIDER=Mutlucell` |
| Z5 | Hukuk metinleri yayında: OMVILA aydınlatma metni, salonlar adına standart metin, kullanım koşulları; "açılışa kadar Almanya'daki sunucu" cümlesi kaldırılmış; WhatsApp açılacaksa H-07 aktarım metni | Hukuk oturumu (metin), ürün sahibi (onay) | 24.12 | 🟡 ayrı oturumda; hukukçu incelemesi açılış koşulu değil (§ 7.4) |
| Z6 | `omvila.com.tr` ve `www` canlıda, geçerli sertifikayla | Ürün sahibi (DNS), ajan (doğrulama) | 26.12 | ✅ 19.12: DNS canlıda, Let's Encrypt sertifikaları (Mart 2027'ye kadar); `www` köke 301 |
| Z7 | Plan ve kontör paketi fiyatları canlıda sitedekilerle aynı; OMVILA banka hesabı bağlı | Ürün sahibi | — | ✅ D13 |
| Z8 | Canlıda uçtan uca tur: kayıt ve kod, kurulum, rezervasyon sayfasından talep, onay mesajı, Tamamla ve ödeme al, platform panelinde marka görünür | Ürün sahibi (telefonla), ajan (liste ve izleme) | 22.12 | Bekliyor |
| Z9 | ~~Duyuru e-postası için İYS kararı verilmiş~~ | Ürün sahibi | 23.12 | Düştü: 19.12 kararı, duyuru e-postası gönderilmez (§ 7.3) |
| Z10 | Rezervasyon çıplak alan adında (KARAR-GUNLUGU, 19.12): kök canlı sunucuda, açılıştan önce de tam tanıtım sitesiyle (ürün sahibi 19.12; Yakında yok), `r.omvila.com.tr` köke 301; bağlantı içeren 10 WhatsApp şablonu yeni adresle onaylı; mağazaya giden müşteri uygulaması yapısı `applinks:omvila.com.tr` taşıyor; canlıdaki markaların adı ayrılmış adlarla çakışmıyor | Ürün sahibi (DNS, Meta, mağaza), ajan (dağıtım, doğrulama) | 23.12 | ✅ 19.12: 21fa914d canlıda, `r.omvila.com.tr` köke 301; ayrılmış adlarla çakışma yok. 20.12: 10 WhatsApp şablonu Verimor'da `https://omvila.com.tr/…` metniyle onaylı; müşteri uygulaması yapı 125 (`applinks:omvila.com.tr`) TestFlight'ta |

### İyi olur (açılışı durdurmaz)
| # | İş | Sorumlu | Son tarih |
|---|---|---|---|
| İ1 | WhatsApp tam açık: Meta işletme doğrulaması ve görünen ad onayı (131037), gerçek telefonla giriş kodu denemesi (§ 4). Verimor'un yazılı teyidi ✅ 22.12 | Ürün sahibi | Açılıştan sonra (23.12 kararı) |
| İ2 | #580 (`job_runs` saklama) canlıda | Ürün sahibi (dağıtım; birleşti) | 24.12, açılış sürümüyle |
| İ3 | Uygulamalar App Store'da (yoksa müşteri rezervasyon sayfasından, salon web panelinden çalışır). ✅ 23.12 iki uygulama 1.0.0 (127) ile incelemeye gönderildi; onaydan sonra elle yayınlanır ([magaza-yayini.md](magaza-yayini.md) § 2.2) | App Store oturumu, ürün sahibi | Apple incelemesine bağlı |
| İ4 | Google Play: D-U-N-S talebi 21.12'de Apple'ın sayfasından D&B'ye gönderildi, numara bekleniyor; sonra Play kurumsal hesap ve dahili test ([magaza-yayini.md](magaza-yayini.md) § 2.1) | Ürün sahibi | D-U-N-S sonrası, tahminen Ocak 2027 (D2) |
| İ5 | Canlıda `/yakinda/` yolunun `/`'a yönlenmesi (açılıştan sonra Haber al formu anlamsız) | Ajan | 24.12 |
| İ6 | Test sunucusundaki Yakında kuralının kaldırılması (DNS gidince Caddy `omvila.com.tr` sertifikasını yenileyemez, günlükte hata birikir) | Ajan | 28.12 |
| İ7 | Google Takvim gerçek istemci (K7); o zamana kadar kapalı. Kapalıyken panel kartı ve uygulama menü satırı gizlenir (ürün sahibi kararı 19.12.2026, T-181; kod işi 22.12'ye kadar) | Ürün sahibi (istemci), ajan (gizleme) | Gizleme 22.12; istemci açılıştan sonra |
| İ8 | `ANDROID_CERT_SHA256` (Android uygulama bağlantıları) | Ürün sahibi | Play yayınıyla |
| İ9 | `production.env`'den kullanılmayan `ILETISIM_*` satırlarının silinmesi | Ürün sahibi | Açılıştan sonra |
| İ10 | Dilim demoları ve kapanışları (Dilim 1–6, 8–11) | Ürün sahibi | Açılıştan bağımsız |
| İ11 | WAL arşivi yaşı metriği ve uyarısı (ADR-0012 takip) | Ajan | Ocak |
| İ12 | ✅ Yedek kovasının doluluğu sunucu.com.tr panelinden (100 GB; %80'de sağlayıcı uyarır): 19.12'de 690,7 MB (%0,7), ürün sahibi baktı. Bu hızla kota yıllarca yeter; açılıştan sonra ayda bir bakılır | Ürün sahibi | 21.12 |

## 3. Takvim (19–26 Aralık)

| Gün | Ürün sahibi | Ajan |
|---|---|---|
| **19 Cmt** | Karar listesini okur (§ 7). DNS'i canlıya çevirir; tanıtım sitesini erken yayına alma kararı | ✅ Denetim, bu plan, #580 ve #581; 21fa914d teste ve canlıya; Z6, Z10; Yakında kapandı, site yayında |
| **20 Paz** | #580 ve #581'i birleştirir. İki sunucuda tek seferlik derleme önbelleği temizliğini onaylar (`docker builder prune -af`; çalışan kapsayıcılara dokunmaz). | Onaydan sonra temizlik ve `df -h`; `DiskDoluyor` uyarısının "Düzeldi" e-postası. Main'i test sunucusuna dağıtır, duman denemesi |
| **21 Pzt** | Meta işletme doğrulamasının durumuna bakar, Verimor'dan yazılı teyidi ister (T-177 (2), (3)). Yedek kovasının doluluğuna bakar (İ12). Hukuk metinleri taslaklarını okur | İ5 PR'ı (`/yakinda/` yönlendirmesi). Duyuru e-postası taslağı (§ 5 adım 7) |
| **22 Sal** | Uçtan uca turu canlıda yapar (Z8). Prova için onay verir | ✅ Prova 19.12'de yapıldı. Turu Grafana ve Loki'den izler |
| **23 Çar** | **Kanal kararı son günü** (§ 4). İYS kararı (Z9). Akşam: kod dondurma, yalnız açılışı engelleyen hata düzeltmesi birleşir | Karara göre `canli-ortam.md`, `acik-sorular.md` T-177 ve karar günlüğü satırı |
| **24 Per** | Hukuk metinlerinin son hâlini onaylar (Z5). Açılış sürümünü `canli-dagitim`'den onaylar | Açılış sürümünü teste dağıtır, testte tur; canlıda doğrulama |
| **25 Cum** | **Git / gitme kararı** (Z1–Z9). Cloudflare'de iki kaydın hazır olduğunu görür | Zorunlu ölçütlerin son durumu; açılış günü komutlarının denenmesi (taşıma betiği test veritabanında okuma) |
| **26 Cmt** | Açılış (§ 5) | Açılış adımları ve ilk 24 saat izleme |

**Kritik yol:** disk (D2) → prova (Z3) → kanal kararı (Z4) → hukuk metinleri (Z5) → açılış sürümü (Z1) → DNS (Z6). Hukuk metinleri ve kanal kararı dış bağımlıdır (hukukçu, Meta, Verimor); ikisi 23–24 Aralık'ta kapanmazsa açılış SMS ile ve bugünkü metinlerle yapılabilir mi, bu ürün sahibinin kararıdır (§ 7).

## 4. Giriş kanalı: WhatsApp hazır değilse SMS ile açılış

**Sonuç (23.12): seçenek B.** Açılış SMS ile; WhatsApp, Meta işletme doğrulaması ve görünen ad onayı tamamlanıp denendikten sonra açılır. Aşağıdaki değerlendirme karardan öncedir, kayıt için durur.

Karar (KARAR-GUNLUGU § WhatsApp kararları, 14.12.2026; kök `AGENTS.md` kural 3): canlıya WhatsApp ile çıkılır, SMS yedektir. WhatsApp tam açılışı için eksikler: Meta işletme doğrulaması (yoksa günde 250 müşteri sınırı, kodlar da buna girer), Verimor'un WhatsApp'ı canlıda onaylı SMS başlığından bağımsız çalıştırdığının yazılı teyidi, H-07 aktarım metni. Bugün canlı **deneme kipinde** (D12).

| Seçenek | Ayar (`production.env`) | Ne olur |
|---|---|---|
| **A. WhatsApp, SMS yedek** (hedef) | `WHATSAPP_PROVIDER=Verimor`, anahtar dolu, `WHATSAPP_ALLOWED_RECIPIENTS=` boş, `SMS_PROVIDER=Mutlucell` | Kod ve bildirim WhatsApp'tan, ulaşmazsa SMS'ten |
| **B. SMS ile açılış** | `WHATSAPP_PROVIDER=` boş (anahtar satırı kalabilir), `WHATSAPP_ALLOWED_RECIPIENTS=` boş, `SMS_PROVIDER=Mutlucell` | Kod ve bildirim yalnız SMS'ten; ekranlar SMS'i anlatır (`MessageChannels.WhatsAppEnabled` false) |
| C. Deneme kipi (bugünkü) | Üçü dolu | WhatsApp yalnız listedekilere; salonlar ve müşteriler SMS alır. Açılışta önerilmez: liste kişisel numara taşır ve davranış kişiye göre değişir |

**B'nin bedeli:**
- **Salonun kontörü:** WhatsApp hizmet mesajı 1 kontördür ve uzun mesaj bölünmez; SMS'te 150 birimi aşan mesaj 2 kontör düşer; WhatsApp'ta teslim edilmeyen mesajın kontörü iade edilir ([bildirimler.md](../standartlar/bildirimler.md)), SMS'te böyle bir iade tanımlı değil. Aynı bildirimler için salonun harcaması biraz artar.
- **OMVILA'nın maliyeti:** doğrulama kodları OMVILA'nın Mutlucell kontöründen gider; bütçe sınırı (`Auth:Otp:GlobalMaxPerDay`) aynı kalır.
- **Teslim bilgisi:** Mutlucell'de web kancası yok, teslim raporu 15 dakikada bir sorguyla gelir; "ulaşılamadı" uyarıları o kadar gecikir.
- **Ürün:** rakiplerin öne çıkardığı WhatsApp hatırlatması açılışta yok. Tanıtım sitesi WhatsApp vaat etmiyor; aydınlatma metni "WhatsApp ile gidebilir" diyor, B'de de doğru kalır.
- **Karar kaydı:** B, 14.12 kararından ayrılmaktır; karar günlüğüne geçici bir satır yazılır (ör. "açılış SMS ile; WhatsApp Meta doğrulamasından sonra").

**B'den A'ya geçiş (açılıştan sonra):** [canli-ortam.md](canli-ortam.md) § WhatsApp'ı açma adım 5–8: `WHATSAPP_PROVIDER=Verimor` ve anahtar yazılır, `WHATSAPP_ALLOWED_RECIPIENTS` boş kalır; `canli-dagitim` ile canlıdaki commit yeniden dağıtılır; kendi telefonunuzla giriş kodu WhatsApp'tan gelmeli, demo dışı bir salonda alınan randevunun onayı WhatsApp'tan gelmeli ve kontör 1 düşmeli. Geri alma: `WHATSAPP_PROVIDER=` boş ve yeniden dağıtım. Tarih `canli-ortam.md`'ye not edilir (değer yazılmaz).

## 5. Açılış günü (26 Aralık)

Saatler Türkiye saatidir. Her adımın sonunda sonuç bu belgeye veya `canli-ortam.md`'ye not edilir.

1. **09:00 Son kontrol** (ajan): `docker compose … ps` hepsi sağlıklı, `/health/ready` 200, son gece yedeği bu gece, Alertmanager'da açık uyarı yok, disk %70 altı. Biri tutmazsa 10:00'a kadar düzelmezse açılış ertelenir.
2. **09:15 Elle tam yedek** (ajan, onayla): `sudo systemctl start omvila-backup.service` ve `journalctl -u omvila-backup -n 30`. Geri dönüşün başlangıç noktası budur.
3. **09:30 Dağıtım** (ürün sahibi onaylar): açılış sürümü 24.12'de çıktıysa bu adım yalnız `REVISION`'ı doğrulamaktır. Değilse `canli-dagitim` (boş kutu = testte son denenen commit).
4. **09:45 "Haber al" adreslerinin taşınması** (ajan; değerler sohbete ve günlüğe çıkmaz, iki sunucu arası boru hattıyla):
   ```bash
   ssh deploy@<test> 'cd /srv/omvila/app && docker compose -f deploy/staging/compose.yml --env-file ../staging.env --env-file release.env exec -T postgres psql -U omvila_migrator -d omvila -XAt -c "\copy (SELECT id, email, consented_utc, consent_version, consent_ip FROM platform.launch_notifications) TO STDOUT"' \
   | ssh deploy@<canlı> 'cd /srv/omvila/app && docker compose -f deploy/production/compose.yml --env-file ../production.env --env-file release.env exec -T -u postgres postgres psql -U omvila_migrator -d omvila -X -c "\copy platform.launch_notifications (id, email, consented_utc, consent_version, consent_ip) FROM STDIN"'
   ```
   İki tarafta `SELECT count(*)` aynıysa test veritabanından silinir (`DELETE FROM platform.launch_notifications`; KARAR-GUNLUGU § Yakında yayında). Sütun listesi tablonun o günkü tanımıyla karşılaştırılır.
5. **~~10:00 Yakında kapanır~~ Yapıldı (19.12, ürün sahibi kararı):** tanıtım sitesi açılıştan bir hafta önce yayına alındı; `SITE_YAKINDA` silindi (yedek `production.env.bak-20261219-site`). Kaydol ve Giriş canlı salon paneline gider, yani kayıt 19.12'den beri açık. Açılış günü bu adım yalnız doğrulamadır.
6. **10:30 Doğrulama turu** (ürün sahibi telefonla, ajan izleyerek):
   - Tanıtım: `/`, `/fiyatlar/`, `/yasal/kvkk/`, `/yasal/kullanim-kosullari/`, `/yasal/iletisim/`; `/kayit` salon panelindeki kayda yönlenir.
   - Salon paneli: yeni numarayla kayıt, kod gelir (kanal kararına göre), kurulum, hizmet ve personel.
   - Rezervasyon sayfası (`omvila.com.tr/<salon>`): başka bir telefonla talep, salona bildirim, onay, müşteriye onay mesajı.
   - Kapora: IBAN girilir, kaporalı hizmette havale ekranı görünür.
   - Platform paneli: yeni marka listede; abonelik Denemede.
   - Grafana: istek ve hata panoları, `IsGecikti` yok; uyarı e-postası gelmedi.
   - Turdan sonra deneme markası ürün sahibinin kararına göre kalır veya platform panelinden kapatılır.
7. **~~11:30 Açılış duyurusu e-postası~~ Gönderilmez (ürün sahibi kararı 19.12, § 7.3; duyuru 12:00'de sosyal medya ve tanıdık salonlarla).** Eski adım, kayıt için: taşınan adres(ler)e Zoho'dan tek tek (gizli alıcı yok, adres başına ayrı ileti). Metin ajan taslağıyla, ses tonu kurallarına göre: başlık "OMVILA açıldı", iki cümle, `https://omvila.com.tr` bağlantısı, alt bilgide aydınlatma bağlantısı ve "Bu e-postayı açılış duyurusu için kayıt olduğunuz için aldınız." Adres başka iş için kullanılmaz; onay kaydı ispat için 3 yıl kalır, sonra `PurgeExpiredRecords` siler.
8. **12:00 Duyuru** (ürün sahibi): sosyal medya ve tanıdık salonlar. Uzun yayın videosu hazır (#577).
9. **Açılıştan sonraki 24 saat** (ajan): 2 saatte bir Grafana ve Alertmanager; ilk gece yedeğinin başarısı (27.12 03:30); `job_runs`, disk, outbox gecikmesi.

### Geri dönüş planı
Karar ürün sahibinindir; ajan durumu ve seçeneği yazar.

| Sorun | İlk 30 dakikada | Geri dönüş |
|---|---|---|
| Yeni sürümde hata (5xx, akış kırık) | Loki ve panodan yol bulunur | `canli-dagitim`'e önceki commit yazılır (testteki kaydı kalıcı, imajı GHCR'da; derleme yok). Migration geriye uyumludur |
| Alan adı veya sertifika açılmıyor | `docker compose … logs caddy`, Cloudflare kaydı | Kök alan adı rezervasyonu da taşıdığından test sunucusuna geri çevrilmez; canlıda `SITE_YAKINDA=1` geri yazılır (Yakında sayfası döner, rezervasyon açık kalır). Uygulama alt adları etkilenmez |
| Giriş kodu gitmiyor | `SmsSaglayiciReddi` uyarısı, Loki'de sağlayıcı hata kodu, Mutlucell panelinde kontör ve başlık | Kanal A ise `WHATSAPP_PROVIDER=` boş (yalnız SMS); kanal B'de SMS çökerse WhatsApp yalnız Meta doğrulaması tamamsa açılır. İkisi de çalışmazsa kayıt ertelenir, tanıtım sitesi açık kalır |
| Veri bozulması | Yazmayı durdurmak için api ve worker durdurulur | Sabah 09:15 yedeğine veya PITR ile önceki bir ana ([backup/README.md](../../deploy/production/backup/README.md)); RTO hedefi 4 saat |
| Sunucu düştü | Test sunucusundan `KarsiSunucuErisilemiyor` e-postası; Burtinet paneli, kritik destek talebi (ilk yanıt hedefi 4 saat) | Uzun sürerse ana alan adı Yakında sayfasına çevrilir; yeni sunucuya kurulum + PITR |

## 6. Bu planla açılan iş
- **#580** `fix(api/infra)`: `infra.job_runs` 7 gün sonra silinir (`JobRunRetentionDays`; D4).
- **#581** `fix(deploy)`: dağıtım betikleri Docker derleme önbelleğini temizler; `env.example` SMS açıklaması (D2, D3, D20). Sunucu komutu kendini dağıtımın sonunda güncellediği için temizlik bir sonraki dağıtımda başlar; açılışı beklememek için 20.12'de elle temizlik önerilir.

## 7. Ürün sahibinin kararları
1. Tek seferlik derleme önbelleği temizliği, iki sunucuda (20.12).
2. Giriş ve bildirim kanalı: A, B veya geçici C (§ 4; son gün 23.12). **Karar (19.12): koşullu.** Meta işletme doğrulaması ve Verimor'un yazılı teyidi 23.12'ye kadar gelirse A; gelmezse B ile açılır ve WhatsApp ikisi gelince açılır (§ 4 B'den A'ya geçiş; o durumda karar günlüğüne geçici satır). C (deneme kipi) açılışta kapanır: `WHATSAPP_ALLOWED_RECIPIENTS` boşaltılır. **Sonuç (23.12): B.** Verimor'un teyidi 22.12'de geldi (506149: WhatsApp için onaylı SMS başlığı şart değil, mesajlar SMS kredisinden düşer); Meta doğrulaması gelmedi. Canlıda deneme listesi boşaltıldı; çalışan kapsayıcılar yeni değeri açılış sürümünün dağıtımıyla okur, `WHATSAPP_PROVIDER` zaten boş olduğundan arada davranış değişmez.
3. Açılış duyurusu e-postası: İYS kaydı yapılıp gönderilecek mi, kayıt yapılmadan gönderilmeyecek mi (liste 1 adres; [aydinlatma-taslak.md](../hukuk/aydinlatma-taslak.md) "Metin dışı yükümlülükler" 2). **Karar (19.12): gönderilmez;** İYS kaydı yapılmaz, Z9 düşer, adres saklama süresi sonunda silinir.
4. Hukuk metinleri hukukçu incelemesi olmadan açılışta yayınlanabilir mi (H-01…H-05, H-07); olmazsa açılış ertelenir mi. **Karar (19.12): yayınlanır;** hukukçu incelemesi 31.01.2027'ye kadar yapılır, düzeltmeler yeni metin sürümüyle yayınlanır (sorumlu: ürün sahibi).
5. Canlıdaki 2 marka ve 3 kullanıcıdan hangileri açılıştan sonra kalır (D15). **Karar (19.12): ikisi de kalır** (`omvila-guzellik-salonu` ve `kuafor-defne`).
6. Mağaza inceleme girişi (D14) açılış sırasında açık kalabilir mi. **Karar (19.12): açık kalır;** App Store ve Google Play incelemeleri onaylanınca `AUTH_OTP_REVIEW_*` boşaltılır.
7. Git / gitme kararı (25.12) ve açılış saatleri (§ 5). **Saatler onaylandı (19.12)** (11:30 e-posta adımı 7.3 gereği düştü); git / gitme 25.12'de Z1–Z9'a göre.
