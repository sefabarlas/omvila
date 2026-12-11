# İzleme ve uyarılar (işletim)

Karar ve gerekçe: [ADR-0012](adr/0012-izleme-ve-hata-takibi.md). Yapılandırma: [`deploy/monitoring/`](../../deploy/monitoring/). Bu belge günlük işletim içindir: nereye bakılır, uyarı gelince ne yapılır, nasıl değiştirilir.

## 1. Ne nerede
Her sunucuda (test ve canlı) aynı yığın, uygulamayla aynı Compose projesinde çalışır. Hiçbiri dışarı açık değildir.

| Hizmet | İş | Veri |
|---|---|---|
| `otel-collector` | api ve worker'dan OTLP (4318) alır; günlükte ikinci kişisel veri süzgeci; disk ve bellek (`job="omvila-host"`); karşı sunucuyu dakikada bir yoklar (`job="omvila-uptime"`) | yok |
| `prometheus` | metrik deposu ve uyarı kuralları (`prometheus/rules.yml`) | `prometheus_data`, 30 gün / en çok 2 GB |
| `loki` | günlük deposu | `loki_data`, 14 gün |
| `alertmanager` | uyarıları gruplar, `OPS_ALERT_EMAIL`'e e-postayla gönderir (4 saatte bir hatırlatır, düzelince "Düzeldi" gönderir) | `alertmanager_data` (susturmalar) |
| `grafana` | pano ve günlük arama; yalnız sunucunun `127.0.0.1:3000`'inde | `grafana_data` |

Uygulama tarafı: `Telemetry:OtlpEndpoint` (compose'da `http://otel-collector:4318`). Boşsa uygulama yalnız konsola yazar, metrik göndermez. Günlükler her durumda konsolda da durur: Loki düşerse `docker compose … logs api` yedek yoldur.

## 2. Grafana'ya bağlanmak
```bash
ssh -L 3000:127.0.0.1:3000 deploy@<sunucu>
```
Sonra tarayıcıda `http://localhost:3000`, kullanıcı `admin`, parola sunucudaki ortam dosyasındaki `GRAFANA_ADMIN_PASSWORD` (asıl kopya parola yöneticisinde). İki sunucuya aynı anda bağlanırken birinde yerel portu değiştirin (`-L 3001:127.0.0.1:3000`).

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
| `DiskDoluyor` (uyarı) / `DiskDolu` (kritik) | Bir dosya sistemi %70 / %85 üstünde | `df -h`, `docker system df`, `/srv/omvila/backups`; kalıcıysa disk büyütülür ([canli-ortam.md](canli-ortam.md) § 1) |
| `KarsiSunucuErisilemiyor` (kritik) | Diğer sunucunun `/health/live` adresi 5 dakikadır 2xx dönmüyor | Canlıdan geliyorsa test sunucusu düşmüştür (önemsiz olabilir); testten geliyorsa **canlı düşmüştür**: sağlayıcı paneli, `ssh`, `docker compose ps` |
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
- **Yerel deneme:** `docker compose -f deploy/staging/compose.yml -f deploy/staging/compose.local.yml --env-file deploy/staging/.env.local up` izleme yığınını da açar; Grafana `http://127.0.0.1:3300`.

## 6. Kurulum (sunucu başına bir kez)
Dağıtımdan önce ortam dosyasına (`/srv/omvila/staging.env`, `/srv/omvila/production.env`) eklenir:
- `GRAFANA_ADMIN_PASSWORD` (zorunlu; yoksa compose derleme adımında durur, çalışan yığın etkilenmez). Üretim: `openssl rand -base64 24`; asıl kopya parola yöneticisine.
- `OPS_ALERT_EMAIL` ve SMTP değerleri (`EMAIL_SMTP_HOST`, `EMAIL_SMTP_USER`, `EMAIL_SMTP_PASSWORD`): uyarılar bu hesapla gider. Test sunucusunda da dolu olmalı: canlı düştüğünde uyarıyı test sunucusu gönderir.
- `UPTIME_CHECK_URL` boş bırakılabilir (varsayılanlar karşı sunucunun API'si).

Port açmak, DNS veya güvenlik duvarı değişikliği gerekmez. İlk dağıtımdan sonra denetim: Grafana açılıyor, panoda istek ve disk verisi var, Prometheus › Alerts'te 12 kural yüklü; bir deneme uyarısı için `docker compose … exec alertmanager amtool alert add deneme severity=uyari --alertmanager.url=http://localhost:9093` ve e-postanın geldiği görülür.

**Durum (2026-12-11):** iki sunucuda kurulu. Test sunucusu (d3f73217) ve canlı (1b113200): 12 kural yüklü, `http_server` ve `omvila_outbox` metrikleri Prometheus'ta, Grafana sağlıklı; ortam dosyalarında `GRAFANA_ADMIN_PASSWORD`, `OPS_ALERT_EMAIL` ve `EMAIL_SMTP_*` dolu. Deneme uyarısı e-postası test sunucusundan ulaştı; canlıdan deneme uyarısı henüz gönderilmedi (yukarıdaki `amtool` komutu canlıda bir kez çalıştırılır).

## 7. Bellek ve disk
Bellek sınırları toplam ~0,9 GB (Collector 128 MB, Prometheus 256 MB, Loki 256 MB, Alertmanager 64 MB, Grafana 192 MB). Sınıra dayanan hizmet yeniden başlar; panoda bellek baskısı görülürse önce saklama süreleri kısaltılır, sonra yığın ayrı küçük bir yurt içi VDS'e taşınır (uygulamada yalnız `Telemetry__OtlpEndpoint` değişir). Disk: Prometheus en çok 2 GB, Loki 14 günlük günlük (bugünkü hacimle birkaç yüz MB).
