# Test ortamı (staging)

Ürün sahibinin demo yaptığı ve uçtan uca denemelerin yapıldığı tek sunucu. Canlı ortam değildir: OMVILA'ya gerçek kişi verisi girilmez (bu kural OMVILA'nın verisi içindir; sunucudaki ayrı yığınlar: [Ek siteler](#ek-siteler)), SMS ve push sahte sağlayıcıyla çalışır (canlıda Verimor kullanılır, T-03). Kararlar ve varsayımlar: [acik-sorular.md](../acik-sorular.md) T-73 (API'nin Staging ortamı), T-74 (demo verisi), T-75 (imajlar ve compose), T-76 (SMS günlüğü, ters vekil).

## Ortamlar

| Ortam | Nerede | Veri | SMS / push |
|---|---|---|---|
| Development | Geliştiricinin bilgisayarı (`docker compose up -d`, `--role=all`) | Demo verisi (`--role=seed`) | Sahte; metin konsolda |
| Testing | Otomatik testler (WebApplicationFactory, Testcontainers) | Test başına | Sahte |
| Staging | Bu belge: tek sunucu, Docker Compose | Demo verisi; gerçek kişi yok | Sahte (`Staging__AllowFakeProviders=true`); metin yalnız SMS günlüğü sayfasında |
| Production | Henüz yok; yurt içi VDS kararı ve plan: [canli-ortam.md](canli-ortam.md) (T-07) | Gerçek | Gerçek sağlayıcı; sahte sağlayıcı hiçbir ayarla açılmaz |

## Adresler

| Adres | Ne | Erişim |
|---|---|---|
| `https://salon.test.omvila.com.tr` | Salon paneli | Telefon + SMS kodu |
| `https://admin.test.omvila.com.tr` | Platform paneli (iç ekip) | Platform kullanıcısının telefonu + SMS kodu ([Platform kullanıcısı](#platform-kullanıcısı)) |
| `https://www.test.omvila.com.tr` | Tanıtım sitesi (statik; robots.txt ve meta robots ile de kapalı) ve rezervasyon sayfası aynı adda (demo: `/kuafor-defne`); canlıdaki çıplak alan adının karşılığı: Caddyfile tanıtım yollarını sayar, gerisi rezervasyona gider. Eski `r.test.omvila.com.tr` ve `randevu.test.omvila.com.tr` bağlantıları buraya yönlenir (301) | Açık |
| `https://api.test.omvila.com.tr` | API | Açık (tarayıcı çapraz köken isteğinde basic auth göndermez); SMS günlüğü yolu bu adreste 404 (Caddy kuralı ve API'de `Sms:DevLog:AllowedHost`) |
| `https://sms.test.omvila.com.tr` | Sahte SMS günlüğü (giriş kodları burada) | Basic auth |

Bütün yanıtlarda `X-Robots-Tag: noindex, nofollow` vardır. Basic auth yalnız geliştirici aracındadır (sms: giriş kodları); ürün yüzeyleri ürün sahibinin kararıyla açıktır (2026-11-23). Basic auth kullanıcısı tektir; parolayı ürün sahibi ve geliştiriciler bilir, depoya girmez.

## Yapı

```mermaid
flowchart LR
  U[Tarayıcı] -->|443| C[caddy<br/>TLS, yönlendirme, araçlarda basic auth]
  C --> SP[salon-panel<br/>statik, :8080]
  C --> PP[platform-panel<br/>statik, :8080]
  C --> RZ[rezervasyon<br/>Next.js, :3000]
  C --> TN[tanitim<br/>statik, :8080]
  C --> API[api<br/>--role=api, :8080]
  RZ -->|SSR, iç ağ| C
  API --> PG[(postgres 17)]
  W[worker<br/>--role=worker] --> PG
  W -->|SMTP 587, STARTTLS| Z[Zoho Mail]
  M[migrate<br/>tek seferlik] --> PG
  API -->|OTLP| OC[otel-collector]
  W -->|OTLP| OC
  OC --> PR[(prometheus)]
  OC --> LK[(loki)]
  PR --> AM[alertmanager] -->|e-posta| Z
```

- Tanım: [`deploy/staging/compose.yml`](../../deploy/staging/compose.yml), kenar sunucusu [`deploy/staging/Caddyfile`](../../deploy/staging/Caddyfile), ortam değişkenleri [`deploy/staging/env.example`](../../deploy/staging/env.example).
- Dışarı yalnız Caddy açılır (80, 443/tcp, 443/udp). Postgres, API ve worker yalnız compose iç ağındadır.
- İç ağın alt ağı sabittir (`STAGING_SUBNET`, varsayılan `172.30.0.0/24`). API, `X-Forwarded-For` ve `X-Forwarded-Proto` başlıklarına yalnız bu ağdan gelirse güvenir; OTP'nin IP başına sınırı böylece ziyaretçinin gerçek IP'sini görür.
- İzleme yığını (otel-collector, prometheus, loki, alertmanager, grafana) aynı compose'ta, dışarı kapalı; yalnız Grafana Caddy üzerinden `https://grafana.test.omvila.com.tr`'de, kendi girişiyle (basic auth yok; yedek yol `127.0.0.1:3000`, ssh -L). Test sunucusu canlının `/health/live` adresini yoklar: canlı düşünce uyarıyı bu sunucu gönderir. İşletim: [izleme.md](izleme.md) (ADR-0012).
- api, worker, migrate ve seed aynı imajdır; yalnız `--role` değişir. `migrate` her açılışta önce çalışır ve çıkar; api ve worker onu bekler.
- İmajlar: `ghcr.io/sefabarlas/omvila-<api|salon-panel|platform-panel|rezervasyon|tanitim>`, `imajlar` iş akışının main'deki her commit için derleyip ittiği, canlıyla aynı imajlar (aynı imaj kuralı, [ADR-0013](adr/0013-ayni-imaj.md)). Sunucu onları commit etiketiyle çeker ve özetlerini `app/release.env`'ye yazar. Web imajları ortamdan bağımsızdır: API ve site adresleri kapsayıcılara ortam değişkeniyle verilir (`staging.env`'deki `API_URL`, `SALON_URL`, `RANDEVU_URL`); adres değişince yeniden derleme gerekmez, `dc up -d` yeter. Tanıtım sitesinin arama motoru kapısı kenardadır: Caddy bütün test adlarında `X-Robots-Tag` verir ve `robots.txt`'yi `Disallow: /` olarak kendisi yanıtlar.
- Yüklenen dosyalar (dekont, marka logosu, personel fotoğrafı) api'nin `/data/files` biriminde (`FileStorage__RootPath`). Logo adresinin kökü `FileStorage__PublicBaseUrl` (compose'da `https://${API_HOST}/`; yeni gizli değer gerekmez): `logoUrl` = `https://api.test.omvila.com.tr/api/v1/public/brand-logos/<kimlik>.png` (T-159). Personel fotoğrafı aynı kökle: `photoUrl` = `…/api/v1/public/staff-photos/<kimlik>.jpg` (T-160).

### Güvenlik başlıkları

Tarayıcı güvenlik başlıklarını kenardaki Caddy verir ([`deploy/staging/Caddyfile`](../../deploy/staging/Caddyfile), `(security)` ve `(csp)` parçaları); uygulama kapsayıcılarındaki Caddyfile'lar başlık koymaz, tek yer kenardır.

- Her adres (yönlendirmeler dahil): `Strict-Transport-Security: max-age=31536000` (`includeSubDomains` ve `preload` yok: alan adının her alt adının HTTPS olduğu güvence altında değil), `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin` (arka uç kendi değerini verdiyse o kalır), `Server` başlığı silinir.
- Ön yüzler (salon, admin, r, www, çıplak alan adı) CSP: `default-src 'self'`, `img-src` ve `connect-src`'de ek olarak API kökeni (`API_URL`, web imajlarına gömülen adresle aynı; Caddy'ye compose'dan geçer), `img-src`'de `data:` ve `blob:` (kırpma önizlemesi), `object-src 'none'`, `base-uri 'self'`, `form-action 'self'`, `frame-ancestors 'none'`. `style-src 'self' 'unsafe-inline'` (Next sunucuda `style=""` yazar). `script-src`: Vite panellerinde yalnız `'self'`. Next uygulamalarında (rezervasyon, tanıtım) kenarın politikası `'self' 'unsafe-inline'` der, çünkü Next RSC yükünü ve tema betiğini satır içi `<script>` ile verir; ama uygulama betikleri ikinci bir politikayla daraltır ve tarayıcı iki politikayı kesiştirir (yalnız ikisinin de izin verdiği betik çalışır; A3 bulgu 19):
  - Rezervasyon: `web/rezervasyon/src/proxy.ts` her sayfa isteğine 128 bitlik yeni nonce üretir ve `Content-Security-Policy: script-src 'nonce-…' 'strict-dynamic'; object-src 'none'; base-uri 'self'` başlığını hem isteğe (Next nonce'u buradan okuyup kendi betiklerine yazar) hem yanıta koyar; kök düzen tema betiğine `x-nonce`'u verir. Sayfalar zaten dinamik çizilir. Satır içi olay işleyicisi ve araya sokulan `<script>` çalışmaz.
  - Tanıtım (statik): `pnpm build` = `next build` + `scripts/csp-hashes.mjs`; betik `out/` altındaki her HTML'in satır içi `<script>` içeriklerinin sha256 özetlerini o sayfanın başına `<meta http-equiv="Content-Security-Policy" content="script-src 'self' 'sha256-…' …; object-src 'none'; base-uri 'self'">` olarak yazar. Özetler her derlemede yeniden hesaplanır (içerik değişince değişir); Caddyfile'a özet yazılmaz.
  - Kenar bu yüzden CSP'yi `?` (yoksa koy) ile değil `+` ile (ertelenmiş, ikinci başlık olarak) ekler: arka ucun politikası kalır, kenarınki ortak kuralları (çerçeveleme, köken listeleri) taşır.
- API: `Content-Security-Policy: default-src 'none'; frame-ancestors 'none'` (JSON, görsel, dosya). SMS günlüğü sayfası kendi CSP'sini verir; kenar onu ezmez.
- Salon panelinde Zod 4 açılışta `Function("")` ile JIT denemesi yapar; CSP bunu engeller, Zod `try/catch` ile JIT'siz doğrulamaya düşer. Konsolda bir CSP ihlali görünmesi beklenir, işlev bozulmaz (`z.config({ jitless: true })` ile susturulabilir).
- Daha sıkı politika için: panellerde `style-src`'den `'unsafe-inline'`ı kaldırmak için satır içi `<style>` ve `style=""` olmadığının tarayıcıda doğrulanması; `report-to` ile ihlal raporu toplamak.

### Ek siteler

Test sunucusunda OMVILA dışında, kendi verisini taşıyan ayrı bir yığın (ayrı Compose projesi) bulunabilir (ürün sahibi kararı, 1 Ocak 2027). 80 ve 443'ü OMVILA'nın Caddy'si tuttuğundan o yığının sitesini de o sunar. "Gerçek kişi verisi girilmez" kuralı OMVILA'nın verisi içindir; öbür yığının verisi, yedeği ve saklama kuralları kendi deposundadır. Depo herkese açık olduğundan o yığının adı, adresi ve dosyaları buraya yazılmaz.

- **Klasör:** Caddyfile'ın sonundaki `import`, kapsayıcıdaki `/etc/caddy/ek/*.caddy` dosyalarını okur. Sunucudaki yeri `CADDY_EK_KLASORU`'dur: tam yol verilir ve uygulama kopyasının dışında durur (`/srv/omvila/caddy-ek`), çünkü `app` her dağıtımda yenilenir. Değişken boşsa depodaki boş klasör ([`deploy/staging/caddy-ek`](../../deploy/staging/caddy-ek/README.md)) takılır; Caddy yalnız "No files matching import glob pattern" uyarısı yazar.
- **Ağ:** öbür yığın `omvila-kenar` ağına dışarıdan (`external: true`) katılır. Ağı OMVILA açar, bu yüzden OMVILA öbür yığın yokken de açılır; öbür yığın ise OMVILA'dan sonra açılır. OMVILA'dan bu ağda yalnız Caddy vardır: postgres, api ve diğerleri oradan erişilemez. Öbür yığın Caddy'yi alt ağından tanır (`KENAR_SUBNET`, varsayılan `172.30.1.0/24`); ağın adı veya alt ağı değişirse orada da değişir. Ağa bağlı kapsayıcı varken `dc down` ağı silmez, "Resource is still in use" yazar; sonraki `dc up -d` aynı ağı kullanır.
- **Dosya:** günlük adı tam olarak `ek` olmalıdır. Caddyfile'daki genel ayar yalnız `http.log.error.ek`'i dışlar; `log ek` yazılmazsa veya başka ad verilirse, sitenin arkası kapalıyken bağlananın IP'si Caddy'nin günlüğüne düşer. OMVILA'nın hata günlüğü değişmez.
  ```caddyfile
  ek-site.example {
  	log ek {
  		output discard
  	}
  	reverse_proxy <kapsayıcı>:<port>
  }
  ```
- **Önce denetim:** bozuk bir ek dosya (yazım hatası, OMVILA'nınkiyle çakışan adres) Caddy'nin tamamını açtırmaz: ilk yeniden başlatmada, yani en geç sonraki dağıtımda, bütün test adresleri kapanır. Çalışan Caddy etkilenmediğinden dosya eklenince veya değişince hemen denetleyin:
  ```bash
  dc exec caddy caddy validate --config /etc/caddy/Caddyfile   # "Valid configuration" demeli; demezse dosyayı geri alın
  dc exec caddy caddy reload --config /etc/caddy/Caddyfile     # kesintisiz uygular
  ```
- **İzleme:** ek sitenin canlılık adresi `UPTIME_CHECK_URL` listesine eklenebilir ([izleme.md § 6](izleme.md#6-kurulum-sunucu-başına-bir-kez)).

## Sunucu

- Hostinger KVM 2 VPS (Almanya), 21 Kasım 2026'da 12 aylık alındı. Ubuntu 26.04 LTS, 2 vCPU, 8 GB bellek, 96 GB disk, 2 GB takas. Adres ve erişim ekipte bilinir; depo herkese açık olduğundan burada yazmaz. Komutlarda `<sunucu>` olarak geçer.
- Erişim yalnız SSH anahtarıyla, `deploy` kullanıcısıyla (root ve parola girişi kapalı; `deploy` parolasız sudo yetkili).
- Güvenlik duvarı (ufw): yalnız 22, 80, 443 (tcp ve udp).
- Docker Engine 29 ve Compose v5, resmi Docker deposundan.
- Hostinger'ın ücretsiz haftalık yedeği açık; ücretli günlük yedek alınmadı (veritabanı yedeği aşağıda).
- Canlı barındırma ayrı sunucudadır (yurt içi; T-07, [canli-ortam.md](canli-ortam.md)); OMVILA'nın test ortamı gerçek kişi verisi taşımadığından ona bağlı değildir.

Sunucudaki düzen:

| Yol | Ne |
|---|---|
| `/srv/omvila/app` | Çalışan kaynak kopyası (`git archive`; hangi commit olduğu `REVISION` dosyasında). Git deposu değildir. |
| `/srv/omvila/app.prev` | Bir önceki dağıtımın kopyası |
| `/srv/omvila/staging.env` | Gizli değerler ve adresler (izin 600) |
| `/srv/omvila/basic-auth.txt` | Basic auth parolasının açık hâli (izin 600) |
| `/srv/omvila/bin/pg-backup.sh` | Günlük veritabanı yedeği betiği |
| `/srv/omvila/backups` | Yedekler (14 gün) |
| `/srv/omvila/caddy-ek` | Ek sitelerin Caddy dosyaları (`CADDY_EK_KLASORU`; yalnız [ek site](#ek-siteler) varsa) |

## İlk kurulum

Test sunucusu 21 Kasım 2026'da bu adımlarla kuruldu. Yeniden kurmak veya ikinci bir sunucu açmak için:

1. **DNS:** Cloudflare'de `*.test.omvila.com.tr` için sunucunun IP'sine joker A kaydı açın. Proxy **kapalı** olmalı (gri bulut): Cloudflare'in ücretsiz sertifikası ikinci düzey jokeri kapsamaz, sertifikayı Caddy Let's Encrypt'ten alır. Kayıt yayılmadan yığın başlatılırsa sertifika alınamaz, Caddy bir süre sonra yeniden dener. Açılışa kadar (T-153) `omvila.com.tr` ve `www.omvila.com.tr` için de aynı IP'ye A kaydı, proxy kapalı; MX, SPF, DKIM ve DMARC kayıtlarına dokunulmaz.
2. **Sunucu:** `deploy` kullanıcısı (SSH anahtarı, sudo), ufw, Docker ve `/srv/omvila` klasörü (sahibi `deploy`).
3. **Gizli değerler:** [`deploy/staging/env.example`](../../deploy/staging/env.example)'ı `/srv/omvila/staging.env` olarak kopyalayın (`chmod 600`) ve doldurun. Dosya depoya girmez; yedeği parola yöneticisinde tutulur. Her değerin üretim komutu `env.example`'da yazar:

   | Değişken | Ne | Üretim |
   |---|---|---|
   | `OMVILA_MIGRATOR_DB_PASSWORD` | Postgres süper kullanıcısı ve tablo sahibi | `openssl rand -base64 32 \| tr -d '/+='` |
   | `OMVILA_APP_DB_PASSWORD` | Uygulama rolü (RLS'e tabi) | aynı |
   | `AUTH_SIGNING_KEY_ID`, `AUTH_SIGNING_KEY_PEM` | JWT imza anahtarı (ES256, P-256) | `openssl ecparam -name prime256v1 -genkey -noout \| openssl pkcs8 -topk8 -nocrypt` |
   | `AUTH_OTP_HMAC_KEY` | OTP kod özeti anahtarı | `openssl rand -base64 32` |
   | `TENANCY_IBAN_KEY` | Kapora IBAN'ı şifreleme anahtarı (AES-256-GCM, tam 32 bayt; değişirse kayıtlı IBAN'lar okunamaz) | `openssl rand -base64 32` |
   | `EMAIL_SMTP_HOST`, `EMAIL_SMTP_USER`, `EMAIL_SMTP_PASSWORD` | Zoho Mail SMTP sunucusu, posta kutusu ve uygulama parolası (T-05); port 587 + STARTTLS varsayılan | Zoho hesabından |
   | `SMS_FAKE_WEBHOOK_SECRET` | Sahte sağlayıcının teslim raporu imzası | `openssl rand -hex 32` |
   | `BASIC_AUTH_USER`, `BASIC_AUTH_HASH` | Basic auth kullanıcısı ve bcrypt özeti | `docker run --rm caddy:2 caddy hash-password --plaintext '<parola>'` |

   Test ortamının anahtarları canlıda kullanılmaz; canlı için ayrı üretilir.
4. **İlk dağıtım** (kendi bilgisayarınızdan, depo kökünde; bkz. Güncelleme):
   ```bash
   STAGING_SSH=deploy@<sunucu> deploy/staging/deploy.sh
   ```
5. **Demo verisi:** sunucuda, aşağıdaki `dc` kısaltmasıyla `dc --profile seed run --rm seed`.
6. **Yedek zamanlayıcısı:** `pg-backup.sh` ve systemd `omvila-backup.service` + `omvila-backup.timer` (her gün 00:30 UTC).
7. **Denetim:** `https://api.test.omvila.com.tr/health/ready` 200 dönmeli; `https://salon.test.omvila.com.tr`'de giriş ekranı açılmalı.

## Demo verisi

`--role=seed` "Kuaför Defne" markasını ve abonelik durumu örneği iki küçük markayı (Berber Kemal, Nar Güzellik; Dilim 6) kurar. Kuaför Defne: (`kuafor-defne`; Kadıköy ve Nişantaşı şubeleri, 10 hizmet, 15 müşteri, son ve gelecek iki haftanın randevuları, kapora hesabı, 1000 kontör). Kişiler uydurmadır.

| Telefon | Kişi | Rol |
|---|---|---|
| 0555 000 00 01 | Defne Kaya | Sahip |
| 0555 000 00 02 | Mert Demir | Personel |
| 0555 000 00 03 | Can Yücel | Personel |
| 0555 000 00 04 | Zeynep Aksoy | Şube yöneticisi (Nişantaşı) |
| 0555 000 00 05 | Seda Aydın | Personel (Nişantaşı; randevusu yok) |
| 0555 000 00 11 | Kemal Aslan | Sahip, Berber Kemal (ödeme gecikti) |
| 0555 000 00 21 | Nazlı Erdem | Sahip, Nar Güzellik (aktif) |

Giriş: salon panelinde telefonu yazın, gelen kodu `https://sms.test.omvila.com.tr`'den okuyun (en yeni üstte; `?telefon=05550000001` ile süzülür).

**Kapora (Dilim 4, T-85):** Kapora ve IBAN'da aktif hesap (Defne Kaya, Ziraat Bankası, uydurma test IBAN'ı `TR29 0006 4000 0011 2345 6789 01`, havale süresi 2 saat); politika "Yalnızca riskli müşterilerde", eşik 2 gelmeme; Balyaj %30, Keratin 150 ₺ kapora. Demo randevularında yarından sonraki ilk iki çalışma gününde Defne Kaya ve Zeynep Aksoy'un günün ikinci randevusu sırayla Kapora bekleniyor, Havale bildirildi, Kapora alındı ve Kaporasız onaylandı'dır. Kapora bekleyen ikisi seed'den 2 saat sonra otomatik iptal olur ve müşteriye "kapora gelmedi" SMS'i gider; demodan hemen önce `--reset` çalıştırın.

- **KK2'yi denemek:** Gizem Arslan (0555 001 00 01) ve Ece Koç (0555 001 00 02) 2 kez gelmemiştir. Rezervasyon sayfasında bu numarayla Balyaj veya Keratin alın: Havale ekranı açılır; başka numarayla aynı hizmette kapora istenmez. Kod SMS günlüğündedir.
- IBAN şifreli yazılır: seed, API ve worker'la aynı `TENANCY_IBAN_KEY`'i kullanır (compose'da ortak). Anahtar değişirse demo IBAN'ı okunamaz; `--reset` ile yeniden kurun.

**Dilim 5 (T-114):** geçmişte biten randevular tamamlanmıştır (Nakit, Kart, Havale tahsilatları; Defne Kaya'ya %24 hizmet primi). Paketler: "Fön paketi" (10 seans, satış primi %10) ve "Saç bakımı paketi"; Selin Öztürk'ün paketinde 2 seans kaldı, Derya Şahin'in paketi 10 gün içinde biter, Melis Tunç'a dün paket satıldı. Kasa'da Kadıköy'ün son nakitli günü (genellikle dün) kapatılmıştır, sayılan beklenenden 50 ₺ az. Değerlendirmeler'de altı kayıt (biri yanıtlı, 2 puanlı biri yanıt bekliyor), bekleme listesinde 2 kişi, kapıda sırada bugün 2 bilet (Kadıköy). Şu an süren randevu Geldi'dir: "Tamamla ve ödeme al" onunla denenir. Personel bildirim tercihleri varsayılandır.

**Dilim 6 (T-131):** üç abonelik durumu ve platform panelinin kuyrukları.

| Marka | Abonelik | Ne görülür |
|---|---|---|
| Kuaför Defne | Denemede | Bekleyen kontör havalesi (en küçük paket, `KNT-` kodu), bekleyen SMS gönderen adı başvurusu (`KUAFORDEFNE`), Defne Kaya'da Google Takvim bağlı (sahte sağlayıcı), Ayarlar → Roller'de beş kullanıcı |
| Berber Kemal | Ödeme gecikti (deneme 3 gün önce bitti; 4 gün sonra salt okunur) | Turuncu şerit; bekleyen abonelik havalesi ve iki aday banka hareketi: açıklamasında `ABN-` kodu olan ve olmayan (tutarı 50 ₺ eksik) |
| Nar Güzellik | Aktif (havalesi eşleşti) | Eşleşmiş bildirim ve banka hareketi, denetim kaydında eşleştirme |

Platform paneli girişi (`admin.test.omvila.com.tr`; kod yine SMS günlüğünde): 0555 000 99 01 Deniz Yılmaz (Yönetici), 0555 000 99 02 Burak Şen (Destek), 0555 000 99 03 İpek Doğan (Finans). Denetim kaydında altı örnek satır vardır (giriş, marka görüntüleme, eşleştirme).

- **KK1'i denemek:** Berber Kemal ile girin (turuncu şerit, "N. gün"). Durum `AdvanceSubscriptionStatuses` işiyle (saatlik) gerçek günlerle ilerler: seed'den 4 gün sonra marka salt okunur olur (kırmızı şerit, yeni randevu pasif, rezervasyon sayfası kapalı). Salt okunuru hemen göstermek için demo verisinde hazır marka yoktur; uçtan uca testler ve ekran görüntüleri kapsar.
- **KK2'yi denemek:** Finans veya Destek ile Onay kuyrukları → Berber Kemal bildirimi → kodu taşıyan hareketi seçip eşleştirin; marka Aktif olur. KK4: Destek ile bir markanın detayında "Kontör ekle" ve "Planı değiştir" kilitlidir.
- **Fiyat ve OMVILA hesabı (S-14):** fiyatlar 2 Aralık 2026'da karara bağlandı (`sureler-ve-ayarlar.md`) ama veridir: seed yalnız üç planı (Tekil, Salon, Salon Plus) fiyatsız açar, değerler platform panelinden girilir. OMVILA hesabı tanımlı değildir. Fiyat girilmeden: fatura kesilmez, tutarlar boş döner, kodu taşıyan hareket de "Kontrol edin" görünür (tutar karşılaştırılamaz). Faturaları ve "Kod tutuyor" rozetini görmek için önce Yönetici ile Planlar ve fiyat'tan Salon Plus'a bir deneme fiyatı girin, sonra `--reset` çalıştırın: Berber Kemal'e Kesildi, Nar Güzellik'e Ödendi fatura yazılır (PDF iner). "Havaleyi bildir" butonu OMVILA hesabı (`Platform__OmvilaBankAccount__*`) tanımlanınca görünür.
- Google Takvim bağlantısı yalnız `CALENDAR_TOKEN_KEY` tanımlıyken ve sahte sağlayıcıyla yazılır (compose'da ikisi de var). Gerçek Google OAuth istemcisi `staging.env`'de (`CALENDAR_GOOGLE_CLIENT_ID`, `CALENDAR_GOOGLE_CLIENT_SECRET`); `CALENDAR_PROVIDER=Google` ile açılır, izin ekranı Testing modunda olduğundan yalnız Google Cloud'da test kullanıcısı olarak eklenen hesaplar bağlanabilir (T-134).
- Banka hareketleri markaya bağlı değildir; demo hareketlerinin referansı `DEMO-` ile başlar ve `--reset` yalnız bunları siler. Denetim kaydı silinmez: `--reset` sonrasında eski demo markasının satırları listede kalır.

- Komut idempotenttir: demo markalarından biri varsa bir şey yazmaz. Dilim 6'dan önce kurulmuş ortamda yeni kayıtlar için `--reset` gerekir.
- **Demodan önce sıfırlama:** randevu tarihleri çalıştırma anına göre yazıldığından demodan önce yenileyin. `--reset` yalnız demo markalarını (üçü) silip yeniden kurar; başka markalara dokunmaz:
  ```bash
  dc --profile seed run --rm seed --role=seed --reset
  ```
- Test ortamında kayıt akışıyla açılan markalar da gerçek kişi verisi taşımamalıdır; deneme için `0555 000 …` biçimli uydurma numaralar kullanın.

## Platform kullanıcısı

Platform paneli (iç ekip) hesapları web'den açılmaz; sunucuda komutla oluşturulur (K2, T-119). Demo verisi üç platform kullanıcısını kendisi açar (yukarıda); başka hesap için komut kullanılır. Komut idempotenttir: numara zaten platform kullanıcısıysa rolü ve adı güncellenir. Numara bir markanın üyesiyse de platform kullanıcısı olur; salon ve platform oturumları ayrıdır, salonda görünen adı değişmez (T-128). Rol: `PlatformAdmin` (Yönetici), `PlatformSupport` (Destek) veya `PlatformFinance` (Finans).

```bash
dc --profile seed run --rm seed --role=platform-user --platform-phone=05550009901 --platform-name="Deniz Yılmaz" --platform-role=PlatformAdmin
```

Giriş: platform panelinde (`admin.test.omvila.com.tr`, T-123) telefonu yazın, kodu SMS günlüğünden okuyun. Oturum tarayıcı oturumu kadardır (yenileme jetonu HttpOnly oturum çerezinde, `omvila_admin_rt`; tarayıcı kapanınca yeniden giriş). Yerelde panel `pnpm --filter @omvila/platform-panel dev` ile `http://localhost:5174`'te açılır; kullanıcı yerelde `dotnet run --project src/Omvila.Host -- --role=platform-user --platform-phone=… --platform-name=… --platform-role=…` ile oluşturulur.

## Günlük işler

Sunucuda kısaltma olarak (`/srv/omvila/app` içinde çalışır):

```bash
alias dc='cd /srv/omvila/app && docker compose -f deploy/staging/compose.yml --env-file ../staging.env --env-file release.env'
```

| İş | Komut |
|---|---|
| Durum | `dc ps` |
| Günlük | `dc logs -f api worker` (SMS metni, telefon, ad günlüğe yazılmaz); arama ve pano Grafana'da ([izleme.md](izleme.md)) |
| Yeniden başlatma | `dc restart api worker` |
| Durdurma (veri kalır) | `dc down` ([ek siteler](#ek-siteler) de kapanır) |
| Veritabanına bağlanma | `dc exec postgres psql -U omvila_migrator -d omvila` |

### Güncelleme

Kendi bilgisayarınızdan, depo kökünde (`gh` oturumu açık):

```bash
STAGING_SSH=deploy@<sunucu> deploy/staging/deploy.sh                    # origin/main'in son commit'i
STAGING_SSH=deploy@<sunucu> deploy/staging/deploy.sh 1a2b3c4            # main'deki belirli bir commit
STAGING_SSH=deploy@<sunucu> deploy/staging/deploy.sh --derle [revizyon]  # birleşmemiş dal: sunucuda derle
```

[`deploy/staging/deploy.sh`](../../deploy/staging/deploy.sh) (aynı imaj kuralı, [ADR-0013](adr/0013-ayni-imaj.md)):
1. Commit main'de olmalı ve `imajlar` iş akışı onun imajlarını GHCR'a itmiş olmalı (Actions › imajlar; birleşmeden birkaç dakika sonra).
2. Commit `git archive` ile `/srv/omvila/app.new`'e kopyalanır (compose, Caddyfile, izleme yapılandırması).
3. Sunucu beş imajı commit etiketiyle çeker, her imajın revizyon etiketini commit'le karşılaştırır ve çektiği özetleri `app.new/release.env`'ye yazar. Çalışan yığın bu sürede eski imajlarla sürer.
4. Kopya `app` olur (eskisi `app.prev`), yığın `up -d --wait` ile bu özetlerle başlar. Migration'lar `migrate` hizmetiyle kendiliğinden uygulanır, demo verisine dokunulmaz.
5. Başarıdan sonra GitHub'da `test` ortamına bir dağıtım kaydı açılır (Environments › test); kaydın yükünde beş özet vardır. **Canlıya yalnız bu kaydı olan commit ve bu özetler çıkar** (`canli-dagitim`, [canli-ortam.md](canli-ortam.md) § 4).

`--derle` eski yoldur: revizyon (varsayılan HEAD) kopyalanır, imajlar sunucuda derlenir. Birleşmemiş bir dalı denemek içindir; kayıt açmaz, bu yüzden canlıya gidemez. İşlenmemiş yerel değişiklikler gönderilmez.

Hangi sürümün çalıştığı: `cat /srv/omvila/app/REVISION` ve `cat /srv/omvila/app/release.env`.

**Geri dönüş:** önceki commit'i betikle yeniden dağıtın; imajları GHCR'da durur, aynı özet yeniden çekilir. Migration geri alınmaz; geri dönüş yalnız şemayı değiştirmeyen sürümler arasında güvenlidir.

**GHCR erişimi:** paketler herkese açıksa sunucuda giriş gerekmez. Kapalıysa bir kez `docker login ghcr.io -u sefabarlas` (`read:packages` izinli jetonla).

Otomatik test dağıtımı (main'e her birleşmede GitHub Actions) henüz yok: deponun GitHub ayarlarına test sunucusu için bir dağıtım SSH anahtarı eklenmesini gerektirir.

### Yedek ve geri yükleme

`omvila-backup.timer` her gün 00:30 UTC'de `/srv/omvila/bin/pg-backup.sh`'ı çalıştırır: `pg_dump` özel biçimde `/srv/omvila/backups/omvila-YYYYMMDD-HHMM.dump`, 14 gün saklanır. Sunucu dışına kopya yoktur (yalnız demo verisi; demo verisi her zaman yeniden kurulabilir).

```bash
sudo systemctl start omvila-backup.service                 # elle yedek
systemctl list-timers omvila-backup.timer                  # sıradaki çalışma
dc exec -T postgres pg_restore -U omvila_migrator -d omvila --clean --if-exists < /srv/omvila/backups/omvila-20261122-0030.dump
```

### Parola veya anahtar değiştirme

- `OMVILA_APP_DB_PASSWORD` yalnız veritabanı birimi ilk açıldığında uygulanır. Sonradan değiştirmek için önce veritabanında, sonra `.env`'de değiştirip api ve worker'ı yeniden başlatın:
  ```bash
  dc exec postgres psql -U omvila_migrator -d omvila -c "ALTER ROLE omvila_app PASSWORD '<yeni>'"
  ```
- `OMVILA_MIGRATOR_DB_PASSWORD` için aynısı `ALTER ROLE omvila_migrator` ile yapılır.
- İmza anahtarı değişirse açık oturumlar düşer; kullanıcılar yeniden giriş yapar. OTP anahtarı değişirse bekleyen kodlar geçersiz olur.
- Basic auth parolası: yeni özeti `.env`'ye yazın, `dc up -d caddy`.

### Tamamen sıfırlama

`dc down -v` veritabanı ve sertifika birimlerini **kalıcı olarak siler**. Ardından `dc up -d --build --wait` ve demo verisi komutu. Sertifika birimini silmek Let's Encrypt sınırlarına takılabilir; yalnız veritabanını silmek için `docker volume rm omvila-staging_pgdata` kullanın (önce `dc down`).

## Bilinen sınırlar

- **Sahte SMS, WhatsApp ve push:** hiçbir telefona mesaj gitmez (sahte WhatsApp mesajı günlükte gönderen "WhatsApp" ile görünür; `WHATSAPP_PROVIDER=Verimor` gerçek mesaj gönderir, `SMS_PROVIDER=` boş satırı SMS'i kapatır); kodlar ve mesajlar yalnız SMS günlüğü sayfasındadır. Gerçek sağlayıcı (Verimor, T-03) yalnız canlıda.
- **Push:** varsayılan sahte. `staging.env`'de `PUSH_FCM_PROJECT_ID` ve `PUSH_FCM_CREDENTIALS_JSON` (yalnız FCM gönderim rolü olan hizmet hesabı) var; `PUSH_PROVIDER=Fcm` ile gerçek FCM'e geçilir (T-134).
- **E-posta gerçektir:** test sunucusu Zoho Mail'den gönderir (T-05; ürün sahibi kararı 2026-12-01). İşletme e-postası girilmiş her markaya ve dışa aktarma isteyen adrese e-posta gerçekten gider; denemede kendi adresinizi kullanın. Mailpit yalnız yerelde (kök `docker-compose.yml`) ve yerel staging denemesindedir; otomatik testler sahte sağlayıcı (`Fake`) kullanır. Konu `[Test]` ile başlar (`Email:SubjectPrefix`, `appsettings.Staging.json`); canlıda önek yoktur.
- **DataProtection anahtarları** kapsayıcı içinde: api yeniden başlayınca açılışta uyarı yazar. Şu an bu anahtarlarla korunan kalıcı veri yok (T-75 (12)).
- **Tek sunucu:** yedeklilik ve ölçekleme yok; bakım sırasında ortam kapalıdır.
- **Deneme kontörü:** kayıt akışıyla açılan markaya deneme hediyesi kontörü yazılmaz (değer belirlenmedi, T-73 (5)); demo markasında 1000 kontör vardır.

## Yerel deneme

Staging yığınını kendi bilgisayarınızda `*.localhost:8443` adresleriyle çalıştırmak için [`deploy/staging/compose.local.yml`](../../deploy/staging/compose.local.yml) (Caddy iç CA kullanır; tarayıcı sertifika uyarısı verir). Gizli değerleri `deploy/staging/.env.local`'e veya kabuk ortamına yazın; her denemede yeni parola üretiyorsanız önce `down -v` ile birimi silin, yoksa veritabanı eski parolayı bekler. Yerel denemede e-posta Zoho'ya değil yığındaki Mailpit'e gider (`.env.local`'de `EMAIL_SMTP_HOST=mailpit`, `EMAIL_SMTP_PORT=1025`, `EMAIL_SMTP_SSL=false`; arayüz `http://localhost:8026`).
