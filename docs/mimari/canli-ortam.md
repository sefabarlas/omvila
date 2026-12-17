# Canlı ortam (production): A1 planı

Barındırma kararı: [ADR-0011](adr/0011-barindirma.md) (T-07). Bu belge yol haritasındaki A1'in ("Canlı ortam: compose, gizli değer yönetimi, dağıtım akışı, yedekleme ve geri yükleme provası") uygulama planıdır. Adımlar uygulandıkça belge, [test-ortami.md](test-ortami.md) gibi bir işletim kılavuzuna dönüşür. Canlı sunucunun adresi ve erişim bilgisi depoya yazılmaz.

## Hedefler

| Ölçü | Hedef | Nasıl |
|---|---|---|
| RPO (en çok kaybedilecek veri) | 5 dakika | WAL arşivi en geç 60 saniyede bir nesne deposuna (`archive_timeout = 60s`) |
| RTO (geri dönme süresi) | 4 saat | Yeni sunucuya betikle kurulum + PITR geri yükleme; provada ölçülür |
| PITR penceresi | 14 gün (`guvenlik-kvkk.md` en az 7 gün ister) | Günlük tam yedek + WAL, 14 gün saklanır |
| Geri yükleme provası | Ayda bir | Aşağıda § 5 |

## Adımlar

Her adım ayrı PR'dır. Sağlayıcı ve satın alma adımları ürün sahibinindir; ödeme ve hesap açma ajanlarca yapılmaz.

### 1. Sağlayıcı seçimi ve satın alma (ürün sahibi)
Seçim 2026-12-08'de yapıldı (fiyatlar o günkü sipariş sayfalarından, KDV hariç; satın almadan önce yeniden bakılır):

| Ne | Firma ve paket | Yer | Fiyat | Neden |
|---|---|---|---|---|
| Sunucu | **Burtinet VPS-3**: 4 vCPU, 8 GB, 80 GB NVMe, KVM | İstanbul, Mars veri merkezi (Tier III) | Aylık $26,40; yıllıkta $20,70/ay | KVM, %99,9 SLA, e-Arşiv fatura; Verinox (₺395) daha ucuzdu ama firma bilgisi doğrulanamadı |
| Nesne deposu | **sunucu.com.tr Nesne Depolama**, 100 GB paket, `tr-ist-1` | İstanbul Tuzla, Star of Bosphorus (Tier III); 3 kopya İstanbul'da, diskte şifreli | $6,99/ay + KDV (≈ ₺357; TL fatura güncel kurla), ayda 200 GB dışa trafik dahil; yıllıkta 10 ay öder, 12 ay kullanırsınız | S3 (SigV4), sürümleme, nesne kilidi, yaşam döngüsü kuralları; sunucudan farklı firma ve veri merkezi |

Toplam yaklaşık ₺1.705/ay (aylık ödemede) veya ₺1.355/ay (yıllık ödemede).

- **Disk:** 80 GB başlangıç için yeterli: dosyalar nesne deposunda, sunucuda yalnız veritabanı, imajlar ve 7 günlük yerel `pg_dump`. Disk %70'i geçerse (A2 uyarısı) paket büyütülür.
- **Depo boyutu:** 100 GB; veritabanı yedeği, 14 günlük WAL ve dosyalar bunu aşarsa üst pakete geçilir. Kota sert sınırdır; %80 ve %95'te sağlayıcı uyarı gönderir, yükseltme panelden kesintisiz yapılır. Ek indirme trafiği GB başına 0,01 USD.
- **Satın alma sırası:** ilk ay aylık ödenir; WAL-G yedeği, S3 bağlantısı ve A3 yük testi bu sunucuda denendikten sonra yıllığa geçilir. Performans yetmezse aynı yapı sunucu.com.tr Bulut Sunucu #2'ye (4 vCPU, 8 GB, 120 GB; ₺1.531/ay) taşınır; o durumda nesne deposu başka bir firmaya (ör. CloudRUX) alınır.
- **Satın almadan önce sorulacaklar:** şahıs adına e-Arşiv fatura; KVKK veri işleyen sözleşmesinin imzalanması (iki firma için de; imzalamayan firma seçilmez, A4 ile birlikte); Burtinet'te vCPU'nun ayrılmış mı paylaşımlı mı olduğu ve SLA belgesi.
- **Burtinet yanıtı (2026-12-09, uygun):** şahıs adına fatura kesilir. Veri İstanbul'da, yurt dışına gitmez. vCPU paylaşımlıdır, firma aşırı satış (overselling) yapmadığını söylüyor; ilk ay A3 yük testiyle doğrulanır. Port 10 Gbit, adil kullanım en çok 1 Gbit. Disk kesintisiz büyütülür. Snapshot ücretsizdir, destek talebiyle 48 saat içinde alınır. Ubuntu LTS, SSH anahtarı ve Docker kısıtsız. Aylıktan yıllığa geçilebilir. Sözleşmeler (`burtinet.com/sozlesmeler`):
  - **Veri işleme sözleşmesi** (`burtinet.com/sozlesmeler/dpa`): Burtinet veri işleyen, OMVILA veri sorumlusu; yalnız yazılı talimatla işleme, personel erişimi yalnız talep üzerine ve kayıtlı, ihlal bildirimi en geç 48 saat (Kurul'a 72 saatlik bildirim süremize sığar), sözleşme bitince sunucu verisi ve yedekler en geç 40 günde silinir. Ayrıca imza gerektirmez, hizmet sözleşmesiyle yürürlüğe girer; firma metni tek taraflı değiştirebildiği için **satın alma günü metnin PDF kopyası** alınıp KVKK belgeleriyle saklanır. `burtinet.com/sozlesmeler/kvkk` firmanın kendi aydınlatma metnidir, bizim sözleşmemiz değildir.
  - **Alt işleyenler:** Mars Data Center (İstanbul); DDoS saldırısı sırasında yurt dışından gelen trafik Voxility ve StormWall altyapısında temizlenir (müşteri kapatamaz). TLS sunucumuzda (Caddy) sonlandığından bu altyapı yalnız şifreli trafiği görür; veri veya yedek yurt dışına taşınmaz.
  - **Disk şifrelemesi taahhüdü yok, snapshot'lar şifrelenmez.** Bu yüzden snapshot yalnız canlı veri girmeden önce (işletim sistemi kurulumu) alınır; canlı veriyle snapshot gerekirse iş bitince silinir. IBAN ve takvim jetonları uygulama düzeyinde, nesne deposundaki yedek istemci tarafında şifrelidir.
  - **SLA** (`burtinet.com/sozlesmeler/sla`): aylık %99,9 hedef (firmanın kendi ölçümü, 15 dakikadan kısa kesintiler sayılmayabilir); tutmazsa talep üzerine en çok bir aylık bedel kadar kredi, nakit tazminat yok. Planlı bakım en az 48 saat önce duyurulur. Kritik destek talebinde ilk yanıt hedefi 4 saat (7/24).
- **sunucu.com.tr yanıtı (2026-12-08, uygun):** şahıs adına e-Arşiv fatura kesilir; şirket kurulunca paneldeki fatura bilgisi güncellenir, hizmet ve veri taşınmaz. Object Storage için ayrı bir veri işleme sözleşmesi var (`sunucu.com.tr/veri-isleme-sozlesmesi/object-storage`); hizmet açılınca panelde çevrim içi imzalanır. Veri yalnız İstanbul'da, yurt dışına aktarım yok. Yüzdeli SLA belgesi yok (durum sayfası `sunucu.com.tr/durum`, planlı bakım 72 saat önce duyurulur); yedek deposu için kabul edilebilir, çünkü depo kesintisi canlıyı durdurmaz, yalnız yedeği ve dosya yüklemeyi geciktirir. Anahtar yetkileri sabittir (okuma, yükleme, listeleme, silme birlikte); salt okuma, silmesiz yazma ve bucket policy yok. Governance kipindeki nesne kilidini hiçbir anahtar aşamaz, panelde de kaldırılamaz. Aylık ödemede ilk ay 30 gün içinde iade edilir. Anahtar sınırı talep üzerine artırılır.
- **Depo düzeni:** sağlayıcıda silme yetkisi olmayan anahtar tanımlanamadığı için yedeği silmeye karşı nesne kilidi korur:
  - `omvila-prod-backup`: kova oluşturulurken nesne kilidi açılır, varsayılan saklama **14 gün**; sürümleme açık. Yaşam döngüsü kuralı: güncel olmayan sürümler kilit süresi dolduktan 1 gün sonra silinir. Sunucu ele geçirilse bile son 14 günün yedeği silinemez; WAL-G'nin sildikleri silme işareti olarak kalır ve kilit dolunca temizlenir. Böylece yedekteki veri en çok yaklaşık 16 gün kalır.
  - `omvila-prod-files`: sürümleme açık, nesne kilidi **kapalı** (KVKK silmesi ve galeriden kaldırma dosyayı gerçekten silebilmeli). Yaşam döngüsü kuralı: güncel olmayan sürümler 7 gün sonra silinir; yanlışlıkla silinen dosya bu sürede geri alınır.
  - Anahtarlar kova başınadır ve her biri yalnız canlı sunucunun IP'sine açılır (anahtar başına 20 IP/CIDR): `files` anahtarı uygulamada, `backup` anahtarı yalnız WAL-G'de. Geri yükleme provası için üçüncü anahtar yalnız `omvila-prod-backup`'a, prova sunucusunun IP'siyle ve provadan sonra silinir (hesap sınırı 4 anahtar).
- **DNS:** Cloudflare'de canlı alt adları (`salon`, `admin`, `r`, `api`, `grafana`, çıplak alan adı ve `www`); test ortamındaki gibi proxy kapalı, sertifikayı Caddy alır. Açılışta `omvila.com.tr` test sunucusundan canlıya geçer (T-153).

- **Satın alma (2026-12-10):** iki hizmet de alındı (ilk ay aylık). Kovalar § Depo düzenindeki gibi açıldı (yedek kovasında nesne kilidi 14 gün; dosya kovasında kilit yok); kova başına IP sınırlı anahtarlar açıldı ve parola yöneticisinde. Yaşam döngüsü kuralları panelde yok, S3 API ile WAL-G adımında konur.
- **Sunucu kurulumu (2026-12-10):** Ubuntu 24.04 LTS. Giriş yalnız `deploy` kullanıcısıyla, SSH anahtarıyla (root ve parola girişi kapalı, `AllowUsers deploy`); ufw yalnız 22, 80, 443 (tcp ve udp); otomatik güvenlik güncellemeleri açık; Docker ve Compose resmî depodan, kapsayıcı günlükleri 20 MB × 5 ile sınırlı. Uygulama klasörü `/srv/omvila` (test sunucusuyla aynı düzen).

### 2. Canlı compose (`deploy/production/`)
✅ Dosyalar yazıldı: `compose.yml`, `Caddyfile`, `postgresql.conf`, `env.example`, `deploy.sh`. Test ortamının (`deploy/staging/`) kopyası değil, ondan türetilmiş sade bir tanım:
- Sahte sağlayıcı yok: `Staging__AllowFakeProviders` yok, SMS günlüğü yolu ve `sms.` alt adı yok, basic auth yok. SMS sağlayıcısı (T-03: Mutlucell, OMVILA başlığı onaylı; adaptör hazır, `SMS_PROVIDER=Mutlucell` ve iki `SMS_MUTLUCELL_*` değeri; teslim raporu 15 dakikada bir sorguyla, `PollSmsDeliveries`. Verimor adaptörü yedek: `SMS_PROVIDER=Verimor` ve üç `SMS_VERIMOR_*` değeri, `deploy/production/env.example`) hesabı açılıp başlık onaylanana kadar (Faz D1) canlı açılmaz veya yalnız davetli salonlarla açılır; bu ayrı ürün kararıdır.
- `postgres` ve `caddy` sürüm **ve** özetle sabit (`postgres:17.12@sha256:…`; A3 bulgu 22); Dependabot (`docker-compose`, `/deploy/production`) ikisini birlikte günceller. Uygulama imajları da özetle çekilir: GHCR'dan, testte denenmiş özet (§ 4, [ADR-0013](adr/0013-ayni-imaj.md)); canlı compose'ta `build` bölümleri yok, özetler `app/release.env`'de. Yalnız `postgres` (WAL-G'li altyapı imajı) sunucuda derlenir.
- ✅ Anonim uçlara IP başına cömert hız sınırı (A3 bulgu 14), API'de (`PublicRateLimiting`): public yüzeye genel `PublicMaxPerIpPerMinute`, müsaitlik uçlarına `PublicAvailabilityMaxPerIpPerMinute`. Kapsayıcı ağı muaf (`RateLimit__ExemptNetworks__0`, compose). **Canlıda denendi (2026-12-10):** rezervasyon sayfasına 650 yükleme (her biri sunucu tarafında salon kartını API'den okur) hiç 429 almadı, yani iç ağ muafiyeti çalışıyor; dışarıdan gelen 130 müsaitlik isteğinin 120'si geçti, kalan 10'u 429 aldı.
- Sahte SMS sağlayıcısı Production'da hiçbir ayarla açılmaz. Canlıda `SMS_PROVIDER=Mutlucell` (15.12.2026; iki `SMS_MUTLUCELL_*` değeri `production.env`'de ve parola yöneticisinde). Boşken SMS kapalıdır (T-177): kod ve bildirim WhatsApp'tan gider (`WHATSAPP_PROVIDER=Verimor`, `WHATSAPP_VERIMOR_API_KEY`); ikisi de boşsa giriş çalışmaz. Google Takvim de boş sağlayıcıyla kapalıdır (Fake Production'da açılışı durdurur).
- Tanıtım sitesi çıplak alan adında (`omvila.com.tr`), `www` ona 301 ile yönlenir; arama motorlarına açık. Paneller ve API `noindex`; rezervasyon sayfası robots kararını kendisi verir.
- Kapsayıcılara bellek sınırı (postgres 3 GB, api 1,5 GB, worker 1 GB, web 128–512 MB); toplam 8 GB'nin altında, işletim sistemi ve önbellek için pay kalır.
- PostgreSQL günlüğüne sorgu metni ve hata ayrıntısı (`DETAIL`, ör. benzersizlik ihlalindeki değer) yazılmaz (`log_min_error_statement = panic`, `log_error_verbosity = terse`).
- Geçici dağıtım: `PRODUCTION_SSH=deploy@<sunucu> deploy/production/deploy.sh <revizyon>`. Yalnız `origin/main`'deki bir commit kabul edilir, onay sorar, imajları sunucuda derler, `production.env` izni 600 değilse durur.
- `FileStorage` S3 uygulamasına geçer (`IFileStorage`; § Kod değişiklikleri). Yerel disk birimi yalnız geçici dosyalar içindir.
- PostgreSQL yapılandırması (`postgresql.conf`): `wal_level = replica`, bellek ayarları 8 GB'ye göre; `archive_mode` ve `archive_command` WAL-G adımında eklenir.
- Veritabanı birimi ve Caddy sertifika birimi adlandırılmış birimlerdir; `down -v` canlı kılavuzunda yasak komut olarak geçer.

- **İlk dağıtım (2026-12-10):** yığın `deploy.sh` ile kaldırıldı; tüm kapsayıcılar sağlıklı, migration'lar uygulandı. Canlı veri yok, `SMS_PROVIDER` boş. DNS henüz canlıyı göstermiyor: `omvila.com.tr` test sunucusunda (Yakında sayfası), canlı alt adların kaydı yok. Caddy bu yüzden sertifika alamıyor ve geri çekilerek yeniden deniyor. DNS geçişinde kayıtlar eklenip `docker compose … restart caddy` yapılır. Açılıştan önce de **SMS sağlayıcısı (T-03) ve hukuk metinleri** gerekir.
- **SMS açıldı (2026-12-15):** `production.env`'de `SMS_PROVIDER` Verimor'dan Mutlucell'e çevrildi, Mutlucell kimliği eklendi; `canli-dagitim` ile `b3d4b19e` dağıtıldı (önceki canlı sürüm `f0199ffb`). Kapsayıcılar sağlıklı, `/health/ready` 200; salon panelinde istenen doğrulama kodu gerçek telefona SMS ile ulaştı. WhatsApp ayarı boş: kod ve bildirim şimdilik yalnız SMS'le gider. Teslim raporu sorgusu (#522) bu sürümde yok.
- **WhatsApp'ı açma (yapılmadı; T-177, A10):** kod hazır, açmak yalnız ayar ve gizli değerdir; ürün sahibi sırayla yapar:
  1. Meta: işletme doğrulaması tamamlanır (Business Manager › Güvenlik Merkezi; 16.12.2026'da başvuruldu). Görünen ad "Omvila" bağlı. Portföy uygulamanın tarayıcısındaki Facebook hesabında ve Brave'deki ikinci yöneticide açılır.
  2. ✅ Verimor paneli › WhatsApp › Şablonlar: [bildirimler.md](../standartlar/bildirimler.md) § WhatsApp şablonları'ndaki 11 hizmet şablonu (Utility, dil `tr`, alt bilgi aynı) ve `giris_kodu` (Authentication) "Onaylı" (16.12.2026). Ad ve metin tablodakiyle birebir aynı olmalıdır; Meta metni değiştirirse önce tasarım ve belge, sonra kod güncellenir, ayar ondan sonra açılır.
  3. ✅ Verimor: WhatsApp'ın canlıda çalıştığı 17.12.2026 denemesiyle görüldü; teslim edilemeyen mesaj hata kodundan bağımsız SMS'e geçer. 60 istek/dk sınırına dağıtıcı uyar (`WhatsApp:Providers:verimor:MaxRequestsPerMinute`, 55); Verimor sınırı yükseltirse bu değer ortamdan (`WhatsApp__Providers__verimor__MaxRequestsPerMinute`) değiştirilir (T-176 (3), T-177 (3), (4)).
  4. Hukukçu onayı: aydınlatma metinlerinde Meta ve Verimor aktarımı (H-07).
  5. OİM › WhatsApp › API anahtarları: canlı için ayrı anahtar (`omvila-prod`) üretilir, parola yöneticisine ve `production.env`'e yazılır: `WHATSAPP_PROVIDER=Verimor`, `WHATSAPP_VERIMOR_API_KEY=…`. `SMS_PROVIDER=Mutlucell` olduğu gibi kalır (yedek).
  6. `canli-dagitim` ile testte en son denenen commit dağıtılır. Anahtar eksikse API açılmaz (`/health/ready` gelmez); o durumda satır düzeltilip yeniden dağıtılır.
  7. Deneme: kendi telefonunuzla salon paneline girin; kod WhatsApp'tan gelmeli. WhatsApp'ı olmayan bir numarada ilk kod gelmeyebilir (Verimor hemen reddederse SMS'ten gelir); bekleme süresi dolunca aynı numarayla istenen yeni kod SMS'ten gelmeli (#533 birleşmiş olmalı). Demo dışı bir salonda kendinize randevu alın; onay mesajı WhatsApp'tan gelmeli, salonun kontörü 1 düşmeli.
  8. Geri alma: `WHATSAPP_PROVIDER=` boş yazılıp yeniden dağıtılır; bildirim ve kod SMS'ten gider. Tarih bu belgeye not edilir (değer yazılmaz).
- **Ders:** resmî `postgres` imajında kök sertifikalar yoktu. WAL-G HTTPS'i doğrulayamadı ve hata vermeden yeniden denedi, ilk açılış takıldı (#392 ile `ca-certificates` eklendi). Yerel deneme HTTP benzetimine karşı yapıldığı için görünmemişti; bundan sonra yedek denemeleri gerçek uç noktayla da yapılır.

### 3. Gizli değerler
- `/srv/omvila/production.env`, izin 600, sahibi `deploy`. Asıl kopya parola yöneticisinde; sunucudaki dosya ondan üretilir.
- Test ortamındaki her anahtarın canlı karşılığı ayrı üretilir (üretim komutları `deploy/production/env.example`'da). Ek değerler: S3 uç noktası, iki kova için erişim anahtarları, WAL-G şifreleme anahtarı.
- **Kaybı geri dönülmez olan anahtarlar** (`TENANCY_IBAN_KEY`, `CALENDAR_TOKEN_KEY`, WAL-G şifreleme anahtarı) parola yöneticisine ek olarak çevrim dışı ikinci bir yerde (şifreli USB veya basılı kâğıt, kasada) saklanır. Bunlar kaybolursa kayıtlı IBAN'lar, takvim jetonları ve yedekler okunamaz.
- Anahtar değiştirme adımları test ortamındakiyle aynıdır ([test-ortami.md](test-ortami.md) § Parola veya anahtar değiştirme); canlıda her değişiklik tarihle bu belgeye not edilir (değer yazılmaz).

### 4. Dağıtım akışı
**Kuruldu (2026-12-10):** onaylı tetik. **Aynı imaj kuralı (A9, [ADR-0013](adr/0013-ayni-imaj.md)):** canlıda derleme yok; testte denenmiş imaj özeti canlıya çıkar.
- **Derleme:** `imajlar` iş akışı main'e her birleşmede api ve dört web imajını bir kez derler, web imajlarını duman testinden geçirir (`deploy/web/smoke.sh`) ve `ghcr.io/sefabarlas/omvila-<servis>:<commit>` olarak iter. Web imajları ortamdan bağımsızdır; adresler kapsayıcı ortamından okunur.
- **Test:** `deploy/staging/deploy.sh <commit>` ([test-ortami.md](test-ortami.md) § Güncelleme) imajları etiketle çeker, çektiği özetleri sunucuda `release.env`'ye yazar ve GitHub `test` ortamına özetleri taşıyan bir dağıtım kaydı açar.
- **Canlı (olağan yol):** GitHub › Actions › `canli-dagitim` › "Run workflow" (boş bırakılırsa testte en son başarıyla denenen commit; main ilerlemiş olsa da). İş GitHub Environment `production`'da çalışır: onaylayan ürün sahibi, yalnız main dalı. Onaydan sonra iş, commit'in `test` kaydından beş özeti okur (`deploy/production/tested-images.sh`); kayıt yoksa durur. Bir kez `success` almış kayıt yeter (GitHub yeni kayıt açılınca öncekini `inactive` yapar), bu yüzden geri dönüş için önceki commit'i kutuya yazmak yeterlidir. `--derle` ile yapılan test dağıtımı kayıt açmaz; boş kutu onu seçmez. Sunucuya SSH ile commit ve özetler gider.
- **Dağıtım anahtarı:** `authorized_keys`'te `restrict,command="/srv/omvila/bin/deploy"` ile kısıtlıdır: kabuk, dosya okuma ve tünel açılamaz, yalnız dağıtım komutu çalışır. Gizli değerler ortam düzeyindedir (`PRODUCTION_SSH_KEY`, `PRODUCTION_HOST`, `PRODUCTION_KNOWN_HOSTS`); anahtarın özel kısmı yalnız GitHub'dadır. Anahtar sızarsa yapılabilecek tek şey main'deki bir commit'i yeniden dağıtmaktır.
- **Sunucu komutu** (`deploy/production/server/deploy.sh`, `/srv/omvila/bin/deploy`): 40 haneli commit ve beş `servis=sha256:…` ister; bilinen servis adı ve özet biçimi dışında hiçbir şey kabul etmez, imaj adını kendisi kurar (`ghcr.io/sefabarlas/omvila-<servis>@<özet>`). GitHub API'den commit'in main'de olduğunu ayrıca doğrular, aynı anda tek dağıtıma izin verir (`flock`). Kaynak arşivini indirir (compose, Caddyfile, izleme, yedek), imajları özetle çeker ve revizyon etiketlerini commit'le karşılaştırır; bunlar bitmeden çalışan yığına dokunmaz. Sonra `up -d --wait` yapar ve kendini yeni sürümden günceller.
- **Elle (yedek yol):** `PRODUCTION_SSH=deploy@<sunucu> deploy/production/deploy.sh <commit>` özetleri aynı betikle bulur ve aynı sunucu komutunu çağırır.
- **Compose'u elle çalıştırırken** ikinci ortam dosyası gerekir: `docker compose -f deploy/production/compose.yml --env-file ../production.env --env-file release.env …` (`release.env` yoksa compose açılmaz).
- **Migration:** `migrate` rolü dağıtımda önce çalışır. Canlıda migration'lar geriye uyumlu yazılır (genişlet → daralt): sütun silen veya yeniden adlandıran değişiklik iki sürüme bölünür. Veri silen migration'dan önce elle tam yedek alınır (kök `AGENTS.md` § 7).
- **Geri dönüş:** önceki commit'le yeniden dağıtım (`canli-dagitim`'e o commit verilir). O commit'in `test` kaydı kalıcıdır, GHCR'daki imajları silinmez; derleme olmadığı için hızlıdır. A9'dan önceki commit'lere bu yolla dönülemez (kayıtları yok). Şemayı değiştiren sürümden geri dönüş, migration geriye uyumlu olduğu için eski kodla çalışır; değilse PITR ile geri yükleme gerekir.
- **Sürüm kaydı:** canlıda çalışan sürüm sunucuda `/srv/omvila/app/REVISION`'da, özetleri `/srv/omvila/app/release.env`'de; dağıtım geçmişi GitHub Environment `production`, testte denenenler `test` sayfasında.
- **GHCR:** paketler herkese açıktır (depo açık, imajlarda gizli değer yok); kapalı tutulursa iki sunucuda `read:packages` jetonuyla `docker login ghcr.io` gerekir. Tanıtım imajının veri sorumlusu ve iletişim bilgisi GitHub Actions değişkenlerindedir (`VERI_SORUMLUSU_*`, `ILETISIM_*`), `production.env`'de değil.

### 5. Yedekleme ve geri yükleme provası
✅ Dosyalar yazıldı: `deploy/production/postgres/Dockerfile` (resmî imaj + WAL-G v3.0.10, ikili sha256 ile doğrulanır), `postgresql.conf` arşiv ayarları, `deploy/production/backup/` (`backup.sh`, systemd zamanlayıcısı, kurulum ve geri yükleme kılavuzu). Yerelde S3 benzetimine karşı denendi: WAL arşivi, tam yedek ve belirli bir ana geri yükleme (PITR) doğru satır sayısıyla döndü, depodaki nesneler şifreli. Dosya kovasına eski sürümleri 7 günde silen kural kondu (2026-12-10). Yedek kovasında nesne kilidi gerçek anahtarla denendi: kilitli sürümü silme ve kilidi aşma (`--bypass-governance-retention`) reddedildi. Kovaya eski sürümleri 15 günde silen kural kondu. İlk gerçek tam yedek 2026-12-10'da alındı, WAL arşivi akıyor, gece zamanlayıcısı (`omvila-backup.timer`) kurulu. İlk geri yükleme provası 2026-12-10'da yapıldı (aşağıdaki tablo).
- **Sürekli:** WAL-G ile WAL arşivi `omvila-prod-backup` kovasına, istemci tarafında şifreli (libsodium). Günlük tam yedek (`wal-g backup-push`, 03:30 Europe/Istanbul), 14 gün saklama (`wal-g delete retain`); kova nesne kilidiyle korunur (§ 1).
- **Ek yerel kopya:** günlük `pg_dump` sunucu diskinde 7 gün (test ortamındaki `pg-backup.sh` deseni); nesne deposuna erişilemediğinde hızlı geri dönüş için.
- **Dosyalar:** `omvila-prod-files` kovasında sürümleme açık, güncel olmayan sürümler 7 gün (§ 1 Depo düzeni). Kova aynı sağlayıcıda tek kopyadır (İstanbul'da 3 düğüm); ayrı bir sunucu dışı kopyası yoktur. Dosyalar (logo, fotoğraf, galeri, dekont) yeniden yüklenebilir türdendir; ihtiyaç doğarsa haftalık kopya canlı sunucunun diskine alınır.
- **Sunucu:** sağlayıcının anlık görüntüsü yalnız işletim sistemi kurulumu için kolaylıktır; veritabanı yedeği yerine geçmez.
- **İzleme:** gece yedeği son başarı anını izleme yığınına gönderir; 26 saatten eskiyse `YedekEski` uyarısı ([izleme.md](izleme.md)). WAL arşivi yaşı henüz ölçülmüyor (ADR-0012 takip).
- **Prova (ilk kez canlı açılmadan önce, sonra ayda bir):** `ssh deploy@<sunucu> /srv/omvila/app/deploy/production/backup/prova.sh` aşağıdaki 1–4'ü canlı sunucuda, canlıdan yalıtılmış geçici kapsayıcılarda (ayrı ağ, port yok, arşiv kapalı) yapar ve kendini temizler. Veri sunucudan çıkmaz. **Test sunucusu prova için kullanılmaz:** Almanya'dadır, canlı veriyi oraya geri yüklemek yurt dışı aktarım olur. Yılda bir, sunucunun tamamen kaybını denemek için geçici bir yurt içi VDS'e kurulumla birlikte prova yapılır (RTO'nun asıl ölçümü); bunun için üçüncü, yalnız yedek kovasına açık ve prova sonrası silinen anahtar kullanılır.
  1. Boş bir birime son tam yedek çekilir (prova betiği canlı sunucuda, yıllık prova geçici VDS'te).
  2. Belirli bir ana PITR geri yükleme (`wal-g backup-fetch` + `recovery_target_time`).
  3. Doğrulama: tablo satır sayıları kaynakla karşılaştırılır, `migrate` rolü "yapılacak migration yok" der, API bu veritabanıyla `/health/ready` 200 döner, şifreli bir IBAN anahtarla çözülür.
  4. Süre ölçülür (RTO) ve tarih, süre, sonuç bu belgedeki prova tablosuna yazılır. Geçici sunucu ve veri silinir.

| Tarih | Yedek anı | Süre | Sonuç | Not |
|---|---|---|---|---|
| 2026-12-10 | 17:24:33 UTC (PITR) | 9 sn geri yükleme | ✅ | İlk prova, canlı sunucuda yalıtılmış kapsayıcıda; canlı veri yok (93 tablo, 527 satır: plan, migration geçmişi, iş kayıtları). 92 tablo aynı; `infra.job_runs`'ta hedef andan 0,16 sn sonra yazılan 1 kayıt beklendiği gibi yok. `migrate` yeni migration bulmadı, api `/health/ready` 200. Şifreli IBAN denemesi yapılamadı (IBAN kaydı yok); ilk salon kaydından sonraki provada yapılır |
| 2026-12-10 | 17:26:54 UTC (PITR) | 22 sn toplam | ✅ | `prova.sh`'ın ilk çalıştırması; aynı sonuç |

### 6. İzleme bağlantısı (A2, T-10)
Araç kararı [ADR-0012](adr/0012-izleme-ve-hata-takibi.md) (2026-12-11): Collector, Prometheus, Loki, Alertmanager, Grafana aynı sunucuda; dış erişilebilirlik denetimini iki sunucu karşılıklı yapar; Tempo ve istemci hata bildirimi v1'de yok. A1'deki ilk notlar:
- Uygulama zaten OpenTelemetry + Serilog kullanıyor; canlı compose'a bir OpenTelemetry Collector eklenir, hedefleri A2'de kurulur.
- Hedef yığın kendi sunucumuzda: Prometheus (metrik), Loki (günlük), Grafana (pano ve uyarı); iz (trace) için Tempo isteğe bağlı. 8 GB sunucuda bellek sınırlarıyla çalışır; yetmezse ayrı küçük bir yurt içi VDS'e taşınır.
- Sunucunun kendisi düştüğünde uyarı verebilmek için dışarıdan basit bir erişilebilirlik denetimi gerekir (ayrı VDS veya yurt içi bir denetim hizmeti); A2'de seçilir.
- Uyarılar e-postayla (Zoho, T-05). Günlüklerde telefon, ad, IBAN, not içeriği yoktur (kök `AGENTS.md` § 5); A2'de buna bir denetim eklenir.

### 7. Açılış öncesi taşıma
- **DNS (2026-12-10):** uygulama alt adları (`salon`, `admin`, `api`, `r`) canlı sunucuya yönlendi, sertifikaları Caddy alır. `omvila.com.tr` ve `www` açılışa kadar test sunucusundaki Yakında sayfasında kalır; canlı Caddy bu iki ad için `SITE_TLS=tls internal` (production.env) ile Let's Encrypt'e gitmez. **Açılış günü:** Cloudflare'de iki A kaydı canlı sunucuya çevrilir (proxy kapalı), `SITE_TLS` satırı silinir, `docker compose … up -d caddy` yapılır.
- "Haber al" adresleri test veritabanından canlıya taşınır ve testten silinir (KARAR-GUNLUGU, Yakında yayında).
- Aydınlatma metnindeki "açılışa kadar Almanya'daki sunucu" cümlesi açılışta kaldırılır (`docs/hukuk/aydinlatma-taslak.md`).

## Kod değişiklikleri (A1 içinde)
- **Web imajlarının ortamdan bağımsız olması:** ✅ yapıldı (A9, [ADR-0013](adr/0013-ayni-imaj.md)). Adresler kapsayıcı ortamından okunur: paneller `/config.js`, rezervasyon sunucu tarafı `API_URL`/`SITE_URL`, tanıtım `/config.json` ve `/giris`, `/kayit` yönlendirmesi.
- **S3 uyumlu `IFileStorage`:** ✅ yapıldı (T-170). `S3FileStorage` (AWSSDK.S3) ayarla seçilir: `FileStorage__Provider=S3`, `FileStorage__S3__ServiceUrl`, `__Region` (`tr-ist-1`), `__Bucket` (`omvila-prod-files`), `__AccessKey`, `__SecretKey` (yalnız `production.env`), `__ForcePathStyle` (varsayılan `true`). Varsayılan `Disk`; test sunucusu diskte kalır. Ayar eksikse API açılmaz. Dosyalar yine API'den sunulur, kova herkese açık değildir. Silme güncel nesneyi siler; sürümlemeli kovada silme işareti kalır, eski sürümü § 1'deki yaşam döngüsü kuralı (7 gün) temizler: bu kural kova açılırken panelde kurulmalıdır, kod kurmaz. Yerelde `docker compose --profile s3 up -d s3` ([api/AGENTS.md](../../api/AGENTS.md) § S3 deposu). Canlıya geçişte test sunucusundaki dosyalar taşınmaz (canlı boş başlar).
- **Web imajlarında ortamdan bağımsız adres:** API ve site adresleri bugün derlemede gömülüyor; aynı imajın test ve canlıda çalışması için adres çalışma zamanında verilir (ör. Caddy'nin sunduğu `config.js` veya ortam değişkeni). Olmazsa web imajları ortam başına derlenir ve "aynı özet" kuralı yalnız api imajı için geçerli olur.
- **Veritabanı yedeği için WAL-G:** ✅ postgres imajına eklendi (`deploy/production/postgres/Dockerfile`); taban imaj özetle, WAL-G ikilisi sha256 ile sabit, Dependabot taban imajı izler.

## Açık konular
- Gerçek SMS sağlayıcısı (T-03) olmadan salon girişi yalnız telefon + SMS koduyla yapıldığından canlı herkese açılamaz. Canlı ortam önce kurulup prova edilir; açılış tarihi D1'e bağlıdır.
- Sunucu ve depo şahıs adına alınır; şirket kurulunca (Faz D) sözleşmeler şirkete devredilir.
