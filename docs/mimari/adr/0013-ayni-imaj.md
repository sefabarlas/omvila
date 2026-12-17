# ADR-0013: Aynı imaj kuralı (A9)

- Durum: Kabul edildi (2026-12-17: ilk canlı dağıtım `9c7b15c7` testte denenen özetlerle yapıldı)
- Tarih: 2026-12-16
- Karar veren: Ürün sahibi (ADR-0011'deki dağıtım kararının uygulaması; yol haritası A9)

## Bağlam
ADR-0011 her sürümün GitHub Actions'ta bir kez derlenip GHCR'a konmasını, test sunucusunda denenen imaj özetinin onaylı
dağıtımla canlıya çıkmasını istiyor. Bugün iki sunucu da kaynağı indirip kendisi derliyor; testte denenen derleme
canlıdakiyle birebir aynı değil. Engel web yüzeyleri: adresleri derlemede gömüyorlar.

| Yüzey | Bugün derlemede gömülen | Nerede kullanılıyor |
|---|---|---|
| Salon paneli, platform paneli (Vite SPA) | `VITE_API_URL` | Tarayıcıdaki API istemcisi |
| Rezervasyon (Next, sunucu + istemci) | `NEXT_PUBLIC_API_URL`, `NEXT_PUBLIC_SITE_URL`, `NEXT_PUBLIC_PRIVACY_NOTICE_VERSION` | Sunucu ve tarayıcıdaki API istemcisi, Open Graph adresi, aydınlatma sürümünün yedeği |
| Tanıtım (Next statik dışa aktarım) | `NEXT_PUBLIC_SITE_URL`, `_PANEL_URL`, `_API_URL`, `_NOINDEX`, veri sorumlusu ve iletişim bilgisi | Canonical ve sitemap, "Giriş yap"/"Ücretsiz dene" bağlantıları, "Haber al" formu, robots |

API imajı zaten ortamdan bağımsızdır. CSP (#354): paneller `script-src 'self'`; rezervasyon istek başına nonce verir;
tanıtım sitesi her sayfaya, derleme anında alınan satır içi betik özetlerini meta etiketiyle yazar.

## Karar

### 1. Web yüzeyleri adresi çalışma zamanında okur
Tarayıcıya giden ayar tek biçimdedir: `window.__OMVILA_CONFIG__ = { apiUrl, privacyNoticeVersion? }`. Okuyan yardımcı
`@omvila/ui-web/runtime-config`'tedir; ayar yoksa yerel geliştirme yedeğine düşülür (`VITE_API_URL`, `NEXT_PUBLIC_*`
ya da `localhost`). İmajlar bu yedek değişkenleri artık almaz.

- **Paneller:** `index.html` uygulama betiğinden önce eşzamanlı `<script src="/config.js">` yükler. İmajın içindeki Caddy
  `/config.js`'i kapsayıcı ortamındaki `API_URL`'den üretir. Depodaki `public/config.js` boş ayardır (Vite geliştirme
  sunucusu onu verir).
- **Rezervasyon:** sunucu tarafı ortam değişkeni kullanılır: `API_URL`, `SITE_URL`, `PRIVACY_NOTICE_VERSION` (`NEXT_PUBLIC_`
  öneki yok, bu yüzden Next onları derlemede gömmez; standalone sunucu her açılışta ortamdan okur). Sayfalar zaten
  dinamik çizilir (nonce). Kök düzen tarayıcı payını, tema betiği gibi nonce'lu bir satır içi betikle `__OMVILA_CONFIG__`
  olarak yazar.
- **Tanıtım (statik):** derleme ortamdan bağımsız hâle getirilir, ortama bağlı üç parça HTML'in dışına alınır:
  - Panel bağlantıları site içi yoldur (`/giris`, `/kayit`); imajdaki Caddy bunları `PANEL_URL`'ye yönlendirir (302).
  - "Haber al" formu API kökünü gönderimden önce aynı kökenden `/config.json`'dan okur; imajdaki Caddy onu `API_URL`'den
    üretir.
  - Arama motoru kapısı derlemede değil kenarda: test sunucusunun Caddy'si bütün adlarına `X-Robots-Tag: noindex` zaten
    veriyor, `robots.txt`'yi de "Disallow: /" olarak kendisi yanıtlar.
  - Ortamdan bağımsız olanlar derlemede kalır: canonical ve sitemap kökü her iki ortamda canlı adrestir
    (`https://omvila.com.tr`; test kopyası noindex olduğundan doğru davranış budur); veri sorumlusu ve iletişim bilgisi
    iki ortamda aynı kişidir ve GitHub Actions değişkenlerinden (`vars.VERI_SORUMLUSU_AD` …) verilir. Depoya girmez.
- **Denetim:** Caddy'li üç imaj, `deploy/web/baslat.sh` ile açılır: istenen değişkenler `https://alan.adi[:port]`
  biçiminde değilse kapsayıcı açılmaz, `up --wait` dağıtımı durdurur. Biçim denetimi değerin `/config.js` ve
  `/config.json` içine kaçışsız yazılmasını da güvenli kılar.

### 2. CSP ile uyum
- Paneller: `/config.js` aynı kökenden dosyadır, `script-src 'self'` karşılar; satır içi betik eklenmez.
- Rezervasyon: ayar betiği isteğin nonce'unu taşır (`'strict-dynamic'` politikası değişmez).
- Tanıtım: HTML ortamdan ortama değişmez, derleme anı özetleri geçerli kalır. `/config.json` `connect-src 'self'` ile,
  API çağrısı kenarın `connect-src {$API_URL}`'siyle izinlidir. Yönlendirme HTTP düzeyindedir.
- Kenar CSP'si (`{$API_URL}` connect-src ve img-src'de) zaten ortamdan okunuyor; değişmez.

### 3. Derleme, etiket ve özet
- `imajlar` iş akışı main'e her birleşmede beş imajı (api, salon-panel, platform-panel, rezervasyon, tanıtım) bir kez
  derler ve `ghcr.io/sefabarlas/omvila-<servis>:<40 haneli commit>` etiketiyle iter. İmaja
  `org.opencontainers.image.revision` etiketi konur. Özetler iş özetine yazılır.
- **Test dağıtımı** (`deploy/staging/deploy.sh <commit>`): sunucu imajları commit etiketiyle çeker, her imajın revizyon
  etiketinin commit'le aynı olduğunu doğrular, çekilen özeti (`RepoDigests`) `release.env`'ye yazar ve yığını bu
  özetlerle açar. Başarılı dağıtımdan sonra betik GitHub'da `test` ortamına bir dağıtım kaydı açar; kaydın `payload`'ında
  beş özet vardır. Birleşmemiş dalı denemek için eski yol (`--derle`, sunucuda derleme) kalır; o dağıtım kayıt açmaz,
  bu yüzden canlıya gidemez.
- **Canlı dağıtım** (`canli-dagitim`): verilen commit için başarılı `test` dağıtım kaydını arar, yoksa durur. Kayıttaki
  özetleri SSH komutuyla sunucuya verir: `<commit> api=sha256:… salon-panel=sha256:… …`. Sunucu komutu yalnız bilinen
  beş servis adını ve `sha256:<64 hane>` biçimini kabul eder, imaj adını kendisi kurar (`ghcr.io/sefabarlas/omvila-<servis>@…`;
  sızan anahtar başka kayıt defterine yönlendiremez), çektiği imajın revizyon etiketini commit'le karşılaştırır.
  Kaynak arşivi yine indirilir (compose, Caddyfile, izleme yapılandırması, yedek betikleri), ama uygulama derlenmez:
  canlı compose'ta uygulama servislerinin `build` bölümü yoktur.
- `postgres` altyapı imajı (resmî imaj + WAL-G) commit'e değil sürüme bağlıdır. `postgres-imaji` iş akışı onu Dockerfile
  değişince GHCR'da derler, dener ve `ghcr.io/sefabarlas/omvila-postgres:<pg>-walg-<WAL-G>` etiketiyle iter. Canlı compose
  etiketi özetle sabitler; Dependabot yeni özeti PR olarak getirir. Özet değişince dağıtımda postgres yeniden başlar
  (kısa kesinti). Test sunucusu bu imajı kullanmaz (resmî `postgres:17`); deneme iş akışının içindedir.

### 4. Geri dönüş
- Olağan yol: `canli-dagitim`'e önceki commit verilir; o commit'in `test` kaydı kalıcıdır (GitHub dağıtım kayıtları
  silinmez), GHCR'daki imajlar silinmez, sunucu aynı özetleri yeniden çeker. Derleme olmadığı için dakikalar değil
  saniyeler sürer.
- A9'dan önceki bir commit'e bu yolla dönülemez (kaydı yoktur); A9 ile çıkan ilk sürüm başlangıç noktasıdır.
- Migration kuralı değişmez (genişlet → daralt; canli-ortam.md § 4).

## Sonuçlar
- Test ve canlı aynı özeti çalıştırır; canlıda uygulama derlenmez, dağıtım hızlanır.
- Ortam farkı yalnız compose'un ortam değişkenlerindedir. Web adresi değişince imaj değil kapsayıcı yeniden açılır.
- GHCR paketleri herkese açık olmalıdır (depo zaten açık, imajlarda gizli değer yoktur) ya da iki sunucuda salt okunur
  bir jetonla `docker login ghcr.io` yapılmalıdır.
- Geçiş adımları: web ayarı (1) mevcut derleme yoluyla birlikte çalışır; iş akışı (2) yalnız iter; test (3) ve canlı (4)
  sırayla geçer. Canlı sunucu komutu bir kez elle güncellenir (eski komut yeni biçimi tanımaz).

## Değerlendirilen alternatifler
- **Başlangıçta dosyalarda yer tutucu değiştirmek (sed):** tanıtım sitesinde değerler RSC yükünün satır içi betiklerinde de
  geçer; değiştirmek derleme anı CSP özetlerini bozar, kaçış her bağlamda ayrı ayrı doğru yapılmalıdır.
- **Tanıtım sitesini iki ortam için ayrı derlemek:** aynı imaj kuralını tanıtımda deler; ortam farkı üç küçük parçaya
  indirgenebildiği için gerekmedi.
- **Özeti iş akışı eserinden (artifact) okumak:** eserler en çok 90 gün yaşar; geri dönüş eski sürüme ulaşamaz. Dağıtım
  kaydı kalıcıdır ve "testte denendi" bilgisini de taşır.
