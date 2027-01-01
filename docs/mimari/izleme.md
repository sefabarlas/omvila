# İzleme ve uyarılar (işletim)

Karar ve gerekçe: [ADR-0012](adr/0012-izleme-ve-hata-takibi.md). Yapılandırma: [`deploy/monitoring/`](../../deploy/monitoring/). Bu belge günlük işletim içindir: nereye bakılır, uyarı gelince ne yapılır, nasıl değiştirilir.

## 1. Ne nerede
Her sunucuda (test ve canlı) aynı yığın, uygulamayla aynı Compose projesinde çalışır. Dışarı yalnız Grafana açıktır (Caddy üzerinden, § 2); diğerleri yalnız iç ağda.

| Hizmet | İş | Veri |
|---|---|---|
| `otel-collector` | api ve worker'dan OTLP (4318) alır; günlükte ikinci kişisel veri süzgeci; disk ve bellek (`job="omvila-host"`); karşı sunucuyu (ve `UPTIME_CHECK_URL` listesindeki diğer adresleri) dakikada bir yoklar (`job="omvila-uptime"`) | yok |
| `prometheus` | metrik deposu ve uyarı kuralları (`prometheus/rules.yml`) | `prometheus_data`, 30 gün / en çok 2 GB |
| `loki` | günlük deposu | `loki_data`, 14 gün |
| `alertmanager` | uyarıları gruplar, `OPS_ALERT_EMAIL`'e e-postayla gönderir (4 saatte bir hatırlatır, düzelince "Düzeldi" gönderir) | `alertmanager_data` (susturmalar) |
| `grafana` | pano ve günlük arama; `https://grafana.omvila.com.tr` (canlı), `https://grafana.test.omvila.com.tr` (test); yedek yol sunucunun `127.0.0.1:3000`'i | `grafana_data` |

Uygulama tarafı: `Telemetry:OtlpEndpoint` (compose'da `http://otel-collector:4318`). Boşsa uygulama yalnız konsola yazar, metrik göndermez. Günlükler her durumda konsolda da durur: Loki düşerse `docker compose … logs api` yedek yoldur.

## 2. Grafana'ya bağlanmak
Tarayıcıda `https://grafana.omvila.com.tr` (canlı) veya `https://grafana.test.omvila.com.tr` (test); kullanıcı `admin`, parola sunucudaki ortam dosyasındaki `GRAFANA_ADMIN_PASSWORD` (asıl kopya parola yöneticisinde). Adres `GRAFANA_HOST` ile değişir (Caddy ve Grafana'nın kök adresi birlikte).

Tek koruma bu giriştir (ürün sahibi kararı 2026-12-11; ADR-0012 madde 8): önde basic auth ve IP kısıtı yok. Kayıt, anonim erişim ve HTTP basic auth kapalı; art arda 5 hatalı girişte kullanıcı birkaç dakika kilitlenir (doğru parola da reddedilir, bekleyin); çerez `Secure` ve `SameSite=Strict`. Parolayı paylaşmayın; sızdığından şüphelenirseniz ortam dosyasında değiştirip Grafana'da da güncelleyin (`docker compose … exec grafana grafana cli admin reset-admin-password '<yeni>'`; ortam değişkeni yalnız ilk açılışta uygulanır).

Yedek yol (Caddy veya DNS sorunluyken):
```bash
ssh -L 3000:127.0.0.1:3000 deploy@<sunucu>
```
Sonra `http://localhost:3000`. İki sunucuya aynı anda bağlanırken birinde yerel portu değiştirin (`-L 3001:127.0.0.1:3000`). Canlının dağıtım anahtarı tünel açamaz; yönetici anahtarıyla bağlanın.

- **OMVILA › Genel bakış** panosu: istek hızı, 5xx oranı, en yavaş yollar (p95), outbox gecikmesi, periyodik işlerin son başarısı, SMS gönderim ve teslim, disk, bellek, karşı sunucu, hata günlükleri.
- **Explore › Loki**: `{service_name="omvila-api"}` veya `{service_name="omvila-worker"}`; hata için `| detected_level="error"`. İstek sırasında yazılan satırlarda `trace_id` bulunur; aynı isteğin diğer satırları onunla aranır. İstisnanın türü, iletisi ve yığın izi `exception_type`, `exception_message`, `exception_stacktrace` alanlarındadır (maskeli).
- **Explore › Prometheus**: metrik adları `omvila_*`, `http_server_request_duration_seconds_*`, `dotnet_*`, `db_client_*`, `system_*`, `httpcheck_*`.

Pano dosyadan gelir (`grafana/dashboards/omvila-genel.json`); arayüzde değiştirilemez. Değiştirmek için JSON'u düzenleyip dağıtın (Grafana'da düzenleyip "Save as JSON" ile dosyaya kopyalamak en kolayı).

## 3. Uyarılar
E-posta konusu `[OMVILA canlı] Uyarı: <ad>` veya `[OMVILA test] …`. Eşikler bilinçli olarak kabadır; açılıştan sonra gerçek trafiğe göre ayarlanır.

| Uyarı | Koşul | İlk bakılacak |
|---|---|---|
| `ApiHataOrani` (kritik) | 10 dakikada 5xx oranı > %5 ve en az 5 adet, 5 dk sürerse | Panoda hangi yol; Loki'de `{service_name="omvila-api"} \| detected_level="error"`. Veritabanı (`/health/ready`), son dağıtım |
| `ApiMetrikGondermiyor`, `WorkerMetrikGondermiyor` (kritik) | 5 dakikadır `omvila_process_up` yok | `docker compose ps`, `logs --tail 200 api` (veya worker); Collector ayakta mı |
| `OutboxGecikmesi` (kritik) | En eski bekleyen entegrasyon olayı 5 dakikadan eski, 5 dk sürerse | worker ayakta mı; Loki'de "Integration event handler … failed" |
| `IsGecikti` (kritik) | İş, aralığının iki katı + 15 dakikadır başarıyla çalışmadı | `infra.job_runs` (son satırlar, `error`), Loki'de "Job {ad} failed" |
| `IsArtArdaHata` (uyarı) | İş 30 dakikada en az 3 kez hata verdi | Aynı |
| `SmsSaglayiciReddi` (kritik) | 15 dakikada gönderimlerin > %20'si reddedildi veya hata verdi (en az 5) | Giriş kodları gitmiyor olabilir. Loki'de "[Verimor]" (hata kodu), sağlayıcı panelinde kontör ve başlık |
| `SmsTeslimHatasi` (uyarı) | 1 saatte teslim raporlarının > %20'si teslim edilemedi (en az 5) | Sağlayıcı panelinde operatör ve BTK başlık durumu |
| `DiskDoluyor` (uyarı) / `DiskDolu` (kritik) | Bir dosya sistemi %70 / %85 üstünde | `df -h`, `docker system df` (derleme önbelleği: `docker builder prune -af`; dağıtım betikleri her dağıtımda temizler), `/srv/omvila/backups`; kalıcıysa disk büyütülür ([canli-ortam.md](canli-ortam.md) § 1) |
| `KarsiSunucuErisilemiyor` (kritik) | Diğer sunucunun `/health/live` adresi (veya `UPTIME_CHECK_URL` listesindeki başka bir adres) 5 dakikadır 2xx dönmüyor | Düşen adres uyarının özetinde yazar; adres bir [ek siteyse](test-ortami.md#ek-siteler) sorun onun yığınındadır. Karşı sunucuysa: canlıdan geliyorsa test sunucusu düşmüştür (önemsiz olabilir); testten geliyorsa **canlı düşmüştür**: sağlayıcı paneli, `ssh`, `docker compose ps` |
| `YedekEski` (kritik, yalnız canlı) | Son başarılı gece yedeği 26 saatten eski | `journalctl -u omvila-backup -n 100` ([backup/README.md](../../deploy/production/backup/README.md)) |

Bakım sırasında beklenen uyarıyı susturmak: Grafana › Alerting › Silences (Alertmanager veri kaynağı) veya `docker compose … exec alertmanager amtool silence add alertname=<ad> --duration=2h --comment="bakım" --alertmanager.url=http://localhost:9093`.

## 4. Kişisel veri
Günlüğe telefon, ad, IBAN, not içeriği, OTP kodu ve jeton yazılmaz ([guvenlik-kvkk.md](../standartlar/guvenlik-kvkk.md)). İki güvence:
1. Uygulamada bütün günlük hedeflerinin önünde süzgeç (`api/src/Omvila.Host/Observability/LogRedaction.cs`, testi `LogRedactionTests`): hassas adlı özellik `[gizli]`, metindeki telefon, TR IBAN, JWT, Bearer ve e-posta kalıpları maskelenir.
2. Collector'da aynı kalıplar günlük gövdesine ve özniteliklerine yeniden uygulanır (`otel-collector.yml`, `transform/redact`).

Metrik etiketlerinde kişi, marka veya kayıt kimliği yoktur (yalnız yol şablonu, iş adı, sonuç). İz (trace) toplanmaz. Grafana ve Loki dışarıya kullanım istatistiği göndermez. Loki'de kişisel veri görürseniz: kaynağı düzeltin (kod), süzgece kalıp ekleyin (iki katman), gerekirse `loki_data` birimini silerek günlükleri temizleyin (yalnız günlükler gider).

## 5. Değiştirmek ve sınamak
- **Uyarı kuralı:** `deploy/monitoring/prometheus/rules.yml` ve aynı PR'da `rules.test.yml`'e sınama. Kuralları sınamak:
  ```bash
  docker run --rm -v "$PWD/deploy/monitoring/prometheus:/r:ro" -w /r --entrypoint promtool prom/prometheus:v3.16.0 test rules rules.test.yml
  ```
- **Yeni uygulama metriği:** `OmvilaMetrics` (api, Infrastructure `Observability/`). Prometheus adı: noktalar alt çizgi, birim eki (`s` → `_seconds`), sayaçta `_total`.
- **Yapılandırma dosyaları** bağlama ile takılıdır; dağıtım betikleri (`deploy/production/server/deploy.sh`, `deploy/staging/deploy.sh`) her dağıtımda izleme hizmetlerini yeniden başlatır. Elle değiştirdiyseniz: `docker compose … restart otel-collector prometheus loki alertmanager grafana`.
- **Yerel deneme:** `docker compose -f deploy/staging/compose.yml -f deploy/staging/compose.local.yml --env-file deploy/staging/.env.local up` izleme yığınını da açar; Grafana `https://grafana.localhost:8443` (`.env.local`'de `GRAFANA_HOST=grafana.localhost`) veya doğrudan `http://127.0.0.1:3300`.

## 6. Kurulum (sunucu başına bir kez)
Dağıtımdan önce ortam dosyasına (`/srv/omvila/staging.env`, `/srv/omvila/production.env`) eklenir:
- `GRAFANA_ADMIN_PASSWORD` (zorunlu; yoksa compose derleme adımında durur, çalışan yığın etkilenmez). Üretim: `openssl rand -base64 24`; asıl kopya parola yöneticisine.
- `OPS_ALERT_EMAIL` ve SMTP değerleri (`EMAIL_SMTP_HOST`, `EMAIL_SMTP_USER`, `EMAIL_SMTP_PASSWORD`): uyarılar bu hesapla gider. Test sunucusunda da dolu olmalı: canlı düştüğünde uyarıyı test sunucusu gönderir.
- `UPTIME_CHECK_URL` boş bırakılabilir (varsayılanlar karşı sunucunun API'si). Birden çok adres `[https://a, https://b]` biçiminde yazılır; liste varsayılanın yerine geçer, karşı sunucunun adresi de listede olmalı.
- `GRAFANA_HOST` boş bırakılabilir (varsayılanlar `grafana.omvila.com.tr`, `grafana.test.omvila.com.tr`).

**Grafana adresi (DNS):** test sunucusunda `*.test.omvila.com.tr` joker kaydı `grafana.test` adını kapsar, iş yok. Canlıda dağıtımdan **önce** Cloudflare'de `grafana` için canlı sunucunun IP'sine A kaydı eklenir, proxy kapalı (gri bulut; sertifikayı Caddy Let's Encrypt'ten alır). Kayıt yokken dağıtılırsa yalnız bu adın sertifikası alınamaz (Caddy arka planda yeniden dener), diğer adlar etkilenmez. Dağıtım betiği Caddy'yi ve Grafana'yı zaten yeniden başlatır; DNS dağıtımdan sonra eklendiyse sertifikayı hemen almak için: `docker compose … restart caddy`. Denetim: `curl -sI https://grafana.omvila.com.tr/login` 200 ve `strict-transport-security` başlığı; `curl -s -o /dev/null -w '%{http_code}' https://grafana.omvila.com.tr/api/search` 401.

Port açmak veya güvenlik duvarı değişikliği gerekmez (Caddy zaten 80/443'te). İlk dağıtımdan sonra denetim: Grafana açılıyor, panoda istek ve disk verisi var, Prometheus › Alerts'te 12 kural yüklü; bir deneme uyarısı için `docker compose … exec alertmanager amtool alert add deneme severity=uyari --alertmanager.url=http://localhost:9093` ve e-postanın geldiği görülür.

**Durum (2026-12-11):** iki sunucuda kurulu. Test sunucusu (d3f73217) ve canlı (1b113200): 12 kural yüklü, `http_server` ve `omvila_outbox` metrikleri Prometheus'ta, Grafana sağlıklı; ortam dosyalarında `GRAFANA_ADMIN_PASSWORD`, `OPS_ALERT_EMAIL` ve `EMAIL_SMTP_*` dolu. Deneme uyarısı e-postası iki sunucudan da ulaştı. Grafana f0199ffb'den beri `https://grafana.omvila.com.tr` ve `https://grafana.test.omvila.com.tr`'de (Let's Encrypt sertifikası, `/login` 200, oturumsuz API 401). Açık kurulum adımı yok.

## 7. Bellek ve disk
Bellek sınırları toplam ~0,9 GB (Collector 128 MB, Prometheus 256 MB, Loki 256 MB, Alertmanager 64 MB, Grafana 192 MB). Sınıra dayanan hizmet yeniden başlar; panoda bellek baskısı görülürse önce saklama süreleri kısaltılır, sonra yığın ayrı küçük bir yurt içi VDS'e taşınır (uygulamada yalnız `Telemetry__OtlpEndpoint` değişir). Disk: Prometheus en çok 2 GB, Loki 14 günlük günlük (bugünkü hacimle birkaç yüz MB).
