# ADR-0012: İzleme ve hata takibi

- Durum: Kabul edildi
- Tarih: 2026-12-11
- Karar veren: Ürün sahibi (A2 onayı 2026-12-11; hedef T-10, 2026-12-08; Grafana'nın alt alan adında açılması 2026-12-11, madde 8)

## Bağlam
Canlıda bir sorunu (5xx, takılan iş, gitmeyen SMS, dolan disk) kullanıcıdan önce görmemiz gerekiyor (yol haritası A2). Kısıtlar:

- **Veri yurt dışına çıkmaz, harici SaaS yok** (ADR-0011, T-10). Araçlar kendi sunucumuzda çalışır.
- **Kaynak:** canlı Burtinet VPS-3 (4 vCPU, 8 GB, 80 GB NVMe, 3,8 GB takas); kapsayıcı bellek sınırları bugün postgres 3 GB + api 1,5 GB + worker 1 GB + web ~0,9 GB ≈ 6,4 GB. Test sunucusu Hostinger KVM 2 (2 vCPU, 8 GB, 96 GB). İzleme yığınına en çok ~1 GB sınır kalır; gerçek kullanım bunun yarısı civarında olmalı.
- **Kişisel veri günlüğe girmez:** telefon, ad, IBAN, not içeriği, OTP kodu, jeton ([guvenlik-kvkk.md](../../standartlar/guvenlik-kvkk.md), kök `AGENTS.md` § 5). Bugün güvence kod disiplinine dayanıyor; denetlenen bir süzgeç yok.
- **Uygulama:** Serilog konsola JSON yazıyor (`RenderedCompactJsonFormatter`); OpenTelemetry henüz bağlı değil (T-10 kararı OpenTelemetry + Serilog). Canlı sunucunun Docker günlük sürücüsü `local` (ikili biçim); kapsayıcı günlük dosyaları doğrudan okunamaz.
- **Uyarı kanalı:** e-posta (Zoho SMTP, T-05); alıcı `OPS_ALERT_EMAIL`.
- Tek kişilik ekip: az parça, dosyayla yapılandırılan (sürüm denetiminde), elle kurulum gerektirmeyen yığın.

## Karar
Her sunucuda (test ve canlı) aynı küçük yığın, Compose içinde, dışarı kapalı:

| Parça | İmaj | İş | Bellek sınırı |
|---|---|---|---|
| OpenTelemetry Collector (contrib) | `otel/opentelemetry-collector-contrib` | Uygulamadan OTLP (metrik + günlük) alır; ikinci kişisel veri süzgeci; disk/bellek (hostmetrics); karşı sunucuya erişilebilirlik denetimi (httpcheck) | 128 MB |
| Prometheus | `prom/prometheus` | Metrik deposu (OTLP alıcısı), uyarı kuralları; 30 gün / 2 GB | 256 MB |
| Loki (tek ikili) | `grafana/loki` | Günlük deposu (OTLP alıcısı); 14 gün saklama | 256 MB |
| Alertmanager | `prom/alertmanager` | Uyarıları gruplar, e-postayla gönderir | 64 MB |
| Grafana | `grafana/grafana` | Pano ve günlük arama; kendi alt alan adında, kendi girişiyle (madde 8) | 192 MB |

Toplam sınır ~0,9 GB. İmajlar sürüm ve özetle sabitlenir (A3 bulgu 22).

1. **Uygulama (api, worker):** OpenTelemetry SDK metrikleri ve Serilog günlükleri OTLP/HTTP ile Collector'a gönderilir. Ayar `Telemetry:Otlp:Endpoint`; boşsa (geliştirme, testler) hiçbir dışa aktarıcı kurulmaz, davranış bugünküyle aynıdır. Konsol günlüğü sürer (`docker logs` yedek yol olarak kalır).
2. **Metrikler:** .NET'in yerleşik ölçerleri (ASP.NET Core istek süresi ve durum kodu, HttpClient, çalışma zamanı, Npgsql bağlantı havuzu) ve `Omvila` ölçeri: outbox gecikmesi, periyodik iş çalışmaları ve son başarılı çalışma, SMS gönderim sonucu ve teslim raporu sonucu, süreç ayakta. Etiketlerde marka, kişi, telefon veya yol değeri yoktur (yalnız `http.route` şablonu, iş adı, sonuç).
3. **İz (trace) v1'de dışa aktarılmaz.** İz deposu (Tempo) ~250 MB daha ister ve URL, sorgu, dış servis adresleri kişisel veri ve gizli değer taşıyabilir. Günlüklerde `TraceId` durur; ihtiyaç olursa Tempo, URL süzgeciyle birlikte ayrı bir kararla eklenir.
4. **Kişisel veri süzgeci (iki katman):**
   - Uygulamada, bütün Serilog hedeflerinin önünde bir süzgeç: adı hassas olan özellikler (telefon, ad, IBAN, OTP, jeton, parola, gizli, e-posta, not, yetki başlığı, çerez) değerinden bağımsız `[gizli]` olur; geri kalan metin değerlerinde, ileti şablonunda ve istisna metninde telefon (E.164 ve `05xx` biçimleri), TR IBAN, JWT, `Bearer` jetonu ve e-posta kalıpları maskelenir. Birim testleriyle denetlenir.
   - Collector'da aynı kalıplar günlük gövdesine ve özniteliklerine yeniden uygulanır (uygulama süzgecinden kaçan için).
5. **Uyarılar** Prometheus kurallarıyla, `promtool test rules` ile sınanmış dosyada: API 5xx oranı, API süreci metrik göndermiyor, outbox gecikmesi, periyodik iş gecikmesi ve art arda hata, SMS sağlayıcı reddi ve teslim edilemeyen SMS oranı, disk doluluğu (%70 uyarı, %85 kritik), karşı sunucuya erişilemiyor, gece yedeğinin yaşı. Alertmanager e-postayla gönderir; `OPS_ALERT_EMAIL` boşsa uyarılar yalnız Grafana'da görünür.
6. **Sunucunun kendisi düşerse:** iki sunucu birbirini denetler. Test sunucusunun Collector'ı canlının `/health/live` adresini, canlınınki test sunucusununkini dakikada bir yoklar; ulaşılamazsa yoklayan taraf e-posta gönderir. Giden tek şey bir HTTP isteğidir; kişisel veri taşınmaz. İki sunucu birlikte düşerse uyarı gelmez (kabul edilen risk).
7. **İstemci (tarayıcı, mobil) hata bildirimi v1'de yok.** Sentry uyumlu kendi barındırılan bir takipçi (GlitchTip vb.) PostgreSQL, Redis ve işçi ister (~1 GB), herkese açık bir hata alma ucu açar (kötüye kullanım, kişisel veri taşıyan form ve adres) ve bugünkü yük için gereksizdir: istemci hatalarının çoğu API'de 4xx/5xx olarak zaten görünür. Rezervasyon sayfasının sunucu tarafı hataları kapsayıcı günlüğünde kalır. Açılıştan sonra gerçek ihtiyaç görülürse yeniden değerlendirilir.
8. **Erişim:** Collector, Prometheus, Loki ve Alertmanager dışarı açılmaz. Grafana kenardaki Caddy'den kendi alt alan adında açıktır: canlıda `grafana.omvila.com.tr`, testte `grafana.test.omvila.com.tr` (ürün sahibi kararı 2026-12-11; ilk karar yalnız `ssh -L` tüneliydi, ama dağıtım anahtarı tünel açamaz ve ekip tarayıcıdan bakmak istiyor). Tek koruma Grafana'nın kendi girişidir: önde basic auth ve IP kısıtı yok; kayıt, anonim erişim ve HTTP basic auth kapalı; art arda hatalı girişte kullanıcı geçici kilitlenir; oturum çerezi `Secure`, `SameSite=Strict`. Yönetici parolası uzun ve rastgeledir (sunucudaki ortam dosyasında, asıl kopya parola yöneticisinde). `127.0.0.1:3000` yayını yedek yol olarak kalır (`ssh -L`). Kabul edilen risk: giriş sayfası internetten görünür; parola sızarsa pano ve günlükler (kişisel veri süzülmüş) okunabilir.
9. **Saklama:** metrik 30 gün, günlük 14 gün. Günlükte kişisel veri olmadığından KVKK saklama süresine bağlı değildir; kısa tutulur.

## Sonuçlar
- Olumlu: veri sunucudan çıkmaz; tek `docker compose up` ile gelir; yapılandırma depoda ve gözden geçirilebilir; uyarı kuralları sınanır; ek ücret yok.
- Olumsuz: izleme, izlenen sunucuyla aynı makinede; sunucu bellek baskısındaysa izleme de etkilenir (sınırlar ve karşılıklı denetim bunu hafifletir). Birden çok parça güncellenmeli (Dependabot imajları izler). İz yok; yavaş isteğin nedeni günlük ve metrikten çıkarılır.
- Takip: iz gerekirse Tempo; WAL arşivi yaşı metriği (postgres alıcısı ve izleme rolü ister); bellek baskısı görülürse yığının ayrı küçük bir yurt içi VDS'e taşınması (yalnız `Telemetry:Otlp:Endpoint` değişir). İşletim belgesi `docs/mimari/izleme.md` (yığınla birlikte gelir).

## Değerlendirilen alternatifler
- Sentry veya Grafana Cloud (SaaS): kurulumsuz; veri yurt dışına çıkar, ADR-0011 ile çelişir.
- Kendi barındırılan Sentry: ~8 GB bellek ister, bu sunucuya sığmaz. GlitchTip: madde 7.
- Grafana Alloy (Collector yerine): aynı işi görür; OpenTelemetry Collector T-10 kararıyla uyumlu ve satıcıdan bağımsız.
- Günlükleri Docker'dan okumak (Promtail, Alloy `loki.source.docker`, Loki Docker sürücüsü): bütün kapsayıcıların günlüğünü toplar; Docker soketi (kök yetkisine eşdeğer) veya sunucuya eklenti kurulumu ister, `local` sürücüsüyle dosya okunamaz. Uygulama günlüğünü OTLP ile göndermek daha dar ve süzgeçli.
- Grafana uyarıları (Alertmanager yerine): bir kapsayıcı daha az; kurallar uzun JSON/YAML olur ve `promtool` ile sınanamaz.
- Uptime Kuma veya harici erişilebilirlik hizmeti: ayrı kapsayıcı veya yurt dışı hizmet; karşılıklı httpcheck ek parça istemez.
