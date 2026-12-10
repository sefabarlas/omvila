# A3: güvenlik gözden geçirmesi ve yük testi (7 Aralık 2026)

Yol haritası A3 ([yol-haritasi.md](../urun/yol-haritasi.md)). Kod OWASP Top 10 ve ASVS başlıklarına göre üç alanda okundu: kimlik doğrulama ve kötüye kullanım; yetkilendirme ve kiracı izolasyonu; girdi, dosya, web istemcisi ve altyapı. Bulgular kodda doğrulandı, düzeltmeler testleriyle birlikte üç PR'da. Yük testi: [scripts/yuk-testi/README.md](../../scripts/yuk-testi/README.md).

## Özet
- Yüksek önem derecesinde bulgu yok. Kiracı izolasyonu (RLS, jetondan marka, başka markanın kimliğine 404), JWT (ES256, yüzey başına audience, saat kayması sıfır), yenileme jetonu (döndürme, yeniden kullanımda aile iptali, HttpOnly/SameSite=Strict çerez), OTP özeti (HMAC, sabit zamanlı karşılaştırma), SQL (parametreli), CSV formül enjeksiyonu, XSS (ham HTML yok, e-posta kodlanıyor), SSRF (kullanıcı adresi çekilmiyor), dosya yükleme (imzadan biçim, yeniden kodlama), konteynerler (root değil, PostgreSQL dışarı açık değil) sağlam.
- Yük: rezervasyon sayfası akışı yerelde saniyede yaklaşık 950 istekte hatasız (p95 < 15 ms), test sunucusunda 95 istek/sn'de hatasız (p95 72–123 ms, ~50 ms ağ). 60 eşzamanlı aynı saat isteğinde tam bir randevu oluştu, kalanı `slot_taken`.

## Düzeltilen bulgular
| # | Bulgu | Önem | Düzeltme |
|---|---|---|---|
| 1 | Platform girişi SMS göndermeden kod kaydı açtığı için, numarayı bilen biri 5 istekle kurbanın bütün akışlarını bir saat kilitleyebiliyordu (saatlik telefon sınırı amaç ayırmadan sayıyordu) | Orta | #312: yalnız SMS'i giden kod sayılır; SMS'siz kodun deneme kilidi telefonu değil yalnız kendi amacını kilitler |
| 2 | Deneme kilidi koda bağlıydı; farklı amaçlarla açılan kodlarla saatte ~25 tahmin yapılabiliyordu | Düşük | #312: doğrulamada telefonun gönderilmiş kodlarından biri kilitliyse 429 |
| 3 | IP başına OTP sınırı tam IPv6 adresiyle sayılıyordu; bir /64 sınırsız anahtar demek | Orta (SMS maliyeti) | #312: IPv6 /64 önekiyle sayılır ("Haber al" formu dahil) |
| 4 | Gönderilen OTP kodu bildirim satırında düz metin kalıyordu | Düşük | #312: gönderim sonuçlanınca kod satırdan silinir, metin maskelenir |
| 5 | Bozuk JSON gövdesi Development'ta 500 ve hata günlüğü üretiyordu | Düşük | #313: 400 `validation_failed`, bilgi düzeyinde günlük |
| 6 | Şube yöneticisi, başka şubede de çalışan personeli düzenlerken onu öbür şubeden çıkarabiliyor veya marka genelinde pasifleştirebiliyordu | Orta-düşük | #313: kapsam dışı şube bağları korunur; öyle personeli yalnız sahip pasifleştirir |
| 7 | Tüm veriler dışa aktarma indirmesi önbelleğe kapalı değildi ve denetim kaydına yazılmıyordu | Düşük | #313: `Cache-Control: no-store` ve her indirme denetim kaydında |
| 8 | Test sunucusunda `/dev/sms` yalnız Caddy yol kuralıyla API alan adından gizleniyordu | Düşük | #313: API, `Sms:DevLog:AllowedHost` dışındaki Host'a 404 döner |
| 9 | Yüklemelerde dosya boyutu tüm form okunduktan sonra denetleniyordu (30 MB'a kadar gövde) | Düşük | #313: uç başına gövde sınırı (dosya sınırı + 64 KB) form okunmadan |
| 10 | Hiçbir yüzeyde tarayıcı güvenlik başlığı yoktu (HSTS, CSP, çerçeveleme, nosniff) | Orta | #314: kenar Caddy'de HSTS, CSP (`frame-ancestors 'none'`), X-Frame-Options, nosniff, Referrer-Policy, `Server` kaldırıldı |
| 11 | Bağımlılık güncelleme/taraması yoktu | Düşük | #314: Dependabot (nuget, npm, pub, docker, actions; haftalık, gruplu) |
| 12 | Yerel docker-compose portları bütün ağ arayüzlerinde açıktı | Bilgi | #314: 127.0.0.1'e bağlandı |
| 13 | Genel OTP ve SMS bütçesi yoktu: IP sınırı aşılabilirse (botnet) OMVILA'nın OTP SMS maliyeti büyüyordu | Orta | #331: platform genelinde SMS'i giden kod saatte 300, günde 3.000 (ürün sahibi kararı 2026-12-07, T-167); dolunca 429 `rate_limited`, %50'de ve dolunca Critical günlük ve `Platform:OpsAlertEmail`'e e-posta (pencere ve düzey başına bir kez). Anormal trafikte doğrulama sorusu açık değil; izleme (A2) ile değerlendirilir |
| 15 | Müşteri kartı Paketler sekmesi şube kapsamı uygulamıyordu (Ödemeler ve Değerlendirmeler uyguluyor): şube yöneticisi ve personel başka şubede satılan paketi görüyordu | Düşük | #328 (ürün sahibi kararı 7 Ara 2026, T-168): kapsamı bütün şubeler olmayan çağıran yalnız kendi şubelerinde satılan ve bütün şubelerde geçerli paketleri görür; roller-yetkiler.md § Kapsam kuralları |
| 16 | Platform paneli yenileme jetonu `sessionStorage`'daydı (salon paneli HttpOnly çerez kullanıyor) | Düşük | #357: jeton HttpOnly oturum çerezi `omvila_admin_rt`'de (Secure, SameSite=Strict, Path=/api/v1/admin/auth); yenileme ve çıkış `X-Requested-With` ister, admin CORS'u çerez kabul eder; `AdminAuthResult.refreshToken` artık doldurulmaz (kırıcı, ürün sahibi onayıyla) |
| 17 | 25 MP sınırındaki geçerli bir resim çözülürken ~100 MB bellek; yükleme uçlarında eşzamanlılık sınırı yoktu | Düşük | #359: JPEG 1/8 adımlarla ölçekli çözülür; çözülen bitmap `ImageProcessing:MaxDecodedPixels` (8 MP), aynı anda çözme `MaxConcurrentDecodes` (2) ile sınırlı; büyük PNG `too_large` |
| 19 | Next uygulamalarında CSP `script-src 'unsafe-inline'` gerektiriyordu | Düşük | #354: rezervasyonda istek başına nonce (`proxy.ts`), tanıtımda derleme anı sha256 özetleri (sayfa başına meta); kenar ortak politikayı ikinci başlık olarak ekler, tarayıcı kesiştirir (test-ortami.md § Güvenlik başlıkları) |

## Açık kalanlar
| # | Konu | Önem | Öneri / bağımlılık |
|---|---|---|---|
| 14 | Müsaitlik uçları anonim ve hız sınırsız; tek istemci saniyede yüzlerce hesap isteyebilir | Düşük-orta | ✅ API'de IP başına sınır: public yüzeye genel 600/dk, müsaitlik uçlarına 120/dk (`PublicRateLimiting`, sureler-ve-ayarlar.md; 2026-12-10) |
| 18 | SMS teslim raporu web kancasında tekrar oynatma koruması yok (zaman damgası) | Düşük | A5 (Verimor adaptörü): rapor HMAC-SHA256 imzalı (`X-Verimor-Signature`, ham gövde, sabit zamanlı); Verimor zaman damgası imzalamadığı için pencere yerine her gönderim denemesi yeni mesaj kimliği alır ve rapor yalnız teslim edilmemiş Sent satıra uygulanır: yeniden gönderilen eski rapor hiçbir satırı değiştirmez, kontörü ikinci kez iade etmez (entegrasyon testi `VerimorSmsDeliveryReportTests`) |
| 20 | Erişim jetonu (15 dk) çıkışta veya yetki değişince iptal edilmiyor; yenileme her seferinde denetleniyor | Bilgi | Kabul |
| 21 | FCM jetonunu bilen biri cihazı kendi hesabına bağlayabilir | Bilgi | Kabul (jeton elde etmek zor) |
| 22 | İmajlar sürüm özetiyle sabitlenmemiş (`postgres:17`, `caddy:2`, `latest`) | Düşük | Canlı ortamda (A1) özetle sabitleme; Dependabot güncel tutar |
| 23 | Boş `BranchIds` girişte "bütün şubeler" sayılıyor; bugün hiçbir yol boş liste yazamıyor | Bilgi | Gelecekte kapalı varsayılana çevrilebilir |
