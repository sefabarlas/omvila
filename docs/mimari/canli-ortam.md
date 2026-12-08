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
- **Sunucu:** yurt içi veri merkezi (tercihen İstanbul), KVM, 4 vCPU, 8 GB bellek, en az 100 GB NVMe, sabit IPv4, anlık görüntü imkânı, şahıs adına TL e-arşiv fatura. Aday 2–3 sağlayıcının güncel sipariş sayfası karşılaştırılır; seçilen firma ve paket buraya yazılır.
- **Nesne deposu:** sunucudan farklı bir yurt içi firmanın S3 uyumlu deposu (ör. Narbulut NOSS). Ölçüt: S3 API (imzalı istek, çok parçalı yükleme), mümkünse kova sürümleme ve nesne kilidi, TL fatura. İki kova: `omvila-prod-files` (dosyalar) ve `omvila-prod-backup` (yedekler); her biri için ayrı, yalnız o kovaya yetkili erişim anahtarı.
- **DNS:** Cloudflare'de canlı alt adları (`salon`, `admin`, `r`, `api`, çıplak alan adı ve `www`); test ortamındaki gibi proxy kapalı, sertifikayı Caddy alır. Açılışta `omvila.com.tr` test sunucusundan canlıya geçer (T-153).

### 2. Canlı compose (`deploy/production/`)
Test ortamının (`deploy/staging/`) kopyası değil, ondan türetilmiş sade bir tanım:
- Sahte sağlayıcı yok: `Staging__AllowFakeProviders` yok, SMS günlüğü yolu ve `sms.` alt adı yok, basic auth yok. Gerçek SMS sağlayıcısı gelene kadar (T-03, Faz D1) canlı açılmaz veya yalnız davetli salonlarla açılır; bu ayrı ürün kararıdır.
- İmajlar sürüm etiketi **ve** özetiyle sabit (`image@sha256:…`); `postgres` ve `caddy` de özetle sabitlenir (A3 bulgu 22). Dependabot özetleri güncel tutar.
- Caddy'de müsaitlik ve diğer anonim uçlara IP başına cömert hız sınırı (A3 bulgu 14).
- `FileStorage` S3 uygulamasına geçer (`IFileStorage`; § Kod değişiklikleri). Yerel disk birimi yalnız geçici dosyalar içindir.
- PostgreSQL yapılandırması: `wal_level = replica`, `archive_mode = on`, `archive_command` WAL-G ile; bellek ayarları 8 GB'ye göre.
- Veritabanı birimi ve Caddy sertifika birimi adlandırılmış birimlerdir; `down -v` canlı kılavuzunda yasak komut olarak geçer.

### 3. Gizli değerler
- `/srv/omvila/production.env`, izin 600, sahibi `deploy`. Asıl kopya parola yöneticisinde; sunucudaki dosya ondan üretilir.
- Test ortamındaki her anahtarın canlı karşılığı ayrı üretilir (üretim komutları `deploy/production/env.example`'da). Ek değerler: S3 uç noktası, iki kova için erişim anahtarları, WAL-G şifreleme anahtarı.
- **Kaybı geri dönülmez olan anahtarlar** (`TENANCY_IBAN_KEY`, `CALENDAR_TOKEN_KEY`, WAL-G şifreleme anahtarı) parola yöneticisine ek olarak çevrim dışı ikinci bir yerde (şifreli USB veya basılı kâğıt, kasada) saklanır. Bunlar kaybolursa kayıtlı IBAN'lar, takvim jetonları ve yedekler okunamaz.
- Anahtar değiştirme adımları test ortamındakiyle aynıdır ([test-ortami.md](test-ortami.md) § Parola veya anahtar değiştirme); canlıda her değişiklik tarihle bu belgeye not edilir (değer yazılmaz).

### 4. Dağıtım akışı
- **Derleme:** GitHub Actions, main'e birleşen commit'ten imajları bir kez derler ve GHCR'a `<commit>` etiketiyle koyar (test ortamında bugün imajlar sunucuda derleniyor; bu adımla o da değişir).
- **Test:** imajlar test sunucusuna otomatik veya elle dağıtılır, duman testi (`/health/ready`, giriş ekranı) geçer.
- **Canlı:** `workflow_dispatch` ile elle tetiklenen bir iş, GitHub Environment `production` onayıyla (onaylayan: ürün sahibi) aynı imaj özetlerini canlı sunucuya SSH ile çeker ve `up -d --wait` yapar. Dağıtım anahtarı yalnız `deploy` kullanıcısının sınırlı komutuna yetkilidir.
- **Migration:** `migrate` rolü dağıtımda önce çalışır. Canlıda migration'lar geriye uyumlu yazılır (genişlet → daralt): sütun silen veya yeniden adlandıran değişiklik iki sürüme bölünür. Veri silen migration'dan önce elle tam yedek alınır (kök `AGENTS.md` § 7).
- **Geri dönüş:** bir önceki imaj etiketiyle yeniden dağıtım. Şemayı değiştiren sürümden geri dönüş, migration geriye uyumlu olduğu için eski imajla çalışır; değilse PITR ile geri yükleme gerekir.
- **Sürüm kaydı:** canlıda çalışan sürüm `REVISION` ve imaj özetleriyle sunucuda, dağıtım geçmişi GitHub Environment'ta.

### 5. Yedekleme ve geri yükleme provası
- **Sürekli:** WAL-G ile WAL arşivi `omvila-prod-backup` kovasına, istemci tarafında şifreli (libsodium). Günlük tam yedek (`wal-g backup-push`, 03:30 Europe/Istanbul), 14 gün saklama (`wal-g delete retain`).
- **Ek yerel kopya:** günlük `pg_dump` sunucu diskinde 7 gün (test ortamındaki `pg-backup.sh` deseni); nesne deposuna erişilemediğinde hızlı geri dönüş için.
- **Dosyalar:** `omvila-prod-files` kovasında sürümleme açık (sağlayıcı destekliyorsa); desteklemiyorsa günlük kopya yedek kovasına.
- **Sunucu:** sağlayıcının anlık görüntüsü yalnız işletim sistemi kurulumu için kolaylıktır; veritabanı yedeği yerine geçmez.
- **İzleme:** son başarılı WAL arşivi ve son tam yedek yaşı metrik olarak toplanır; eşiği aşarsa uyarı (A2).
- **Prova (ilk kez canlı açılmadan önce, sonra ayda bir):**
  1. Boş, geçici bir sunucuda (veya test sunucusunda ayrı bir compose projesinde) PostgreSQL'i yalnız yedek kovasına okuma yetkili anahtarla kurun.
  2. Belirli bir ana PITR geri yükleme (`wal-g backup-fetch` + `recovery_target_time`).
  3. Doğrulama: tablo satır sayıları kaynakla karşılaştırılır, `migrate` rolü "yapılacak migration yok" der, API bu veritabanıyla `/health/ready` 200 döner, şifreli bir IBAN anahtarla çözülür.
  4. Süre ölçülür (RTO) ve tarih, süre, sonuç bu belgedeki prova tablosuna yazılır. Geçici sunucu ve veri silinir.

| Tarih | Yedek anı | Süre | Sonuç | Not |
|---|---|---|---|---|
| — | — | — | — | İlk prova canlı açılmadan önce |

### 6. İzleme bağlantısı (A2, T-10)
A1 bittiğinde A2 başlar; A1 yalnız zemini hazırlar:
- Uygulama zaten OpenTelemetry + Serilog kullanıyor; canlı compose'a bir OpenTelemetry Collector eklenir, hedefleri A2'de kurulur.
- Hedef yığın kendi sunucumuzda: Prometheus (metrik), Loki (günlük), Grafana (pano ve uyarı); iz (trace) için Tempo isteğe bağlı. 8 GB sunucuda bellek sınırlarıyla çalışır; yetmezse ayrı küçük bir yurt içi VDS'e taşınır.
- Sunucunun kendisi düştüğünde uyarı verebilmek için dışarıdan basit bir erişilebilirlik denetimi gerekir (ayrı VDS veya yurt içi bir denetim hizmeti); A2'de seçilir.
- Uyarılar e-postayla (Zoho, T-05). Günlüklerde telefon, ad, IBAN, not içeriği yoktur (kök `AGENTS.md` § 5); A2'de buna bir denetim eklenir.

### 7. Açılış öncesi taşıma
- "Haber al" adresleri test veritabanından canlıya taşınır ve testten silinir (KARAR-GUNLUGU, Yakında yayında).
- Aydınlatma metnindeki "açılışa kadar Almanya'daki sunucu" cümlesi açılışta kaldırılır (`docs/hukuk/aydinlatma-taslak.md`).

## Kod değişiklikleri (A1 içinde)
- **S3 uyumlu `IFileStorage`:** bugün yalnız `DiskFileStorage` var. S3 uygulaması ayarla seçilir (`FileStorage:Provider = Disk | S3`); geliştirmede kök `docker-compose.yml`'a eklenecek yerel S3 uyumlu bir depoyla denenir (bugün yok). Yeni bağımlılık (S3 istemcisi) PR'da gerekçelendirilir.
- **Web imajlarında ortamdan bağımsız adres:** API ve site adresleri bugün derlemede gömülüyor; aynı imajın test ve canlıda çalışması için adres çalışma zamanında verilir (ör. Caddy'nin sunduğu `config.js` veya ortam değişkeni). Olmazsa web imajları ortam başına derlenir ve "aynı özet" kuralı yalnız api imajı için geçerli olur.
- **Veritabanı yedeği için WAL-G:** postgres imajına eklenen ikili veya yan kapsayıcı; özetle sabitlenir.

## Açık konular
- Gerçek SMS sağlayıcısı (T-03) olmadan salon girişi yalnız telefon + SMS koduyla yapıldığından canlı herkese açılamaz. Canlı ortam önce kurulup prova edilir; açılış tarihi D1'e bağlıdır.
- Sunucu ve depo şahıs adına alınır; şirket kurulunca (Faz D) sözleşmeler şirkete devredilir.
