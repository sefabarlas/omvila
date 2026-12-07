# Yük testi (A3)

Rezervasyon sayfasının en sık ve en pahalı uçlarını [k6](https://k6.io) ile ölçer (yol-haritasi.md A3).

| Senaryo | Ne yapar | Beklenen |
|---|---|---|
| `gezinme` | Müşteri akışı: marka → katalog → 14 günlük gün şeridi → bir günün saatleri; istek hızı `HIZ`'a çıkar, `SURE` kadar kalır | Hata < %1; p95 katalog < 300 ms, gün şeridi < 800 ms, saatler < 500 ms |
| `ayni_saat` | Jetonlu N müşteri aynı personelin aynı saatine aynı anda randevu ister (gezinme tepe hızdayken) | Tam bir randevu oluşur, kalanlar 409 `slot_taken`; başka yanıt yok |

`ayni_saat` çifte rezervasyon engelini (kilit + `23P01`, musaitlik.md) yük altında doğrular.

## Kurulum
- k6: `brew install k6` (yalnız geliştirici makinesinde; depoya bağımlılık eklemez).
- Docker (ayrı PostgreSQL, 55432) ve .NET SDK.

## Çalıştırma
```bash
scripts/yuk-testi/ortam.sh                       # PostgreSQL 55432 + migration + demo verisi
```
Aynı kabukta API'yi Release derlemesiyle başlatın (ortam.sh'nin ürettiği IBAN anahtarı aynı kabukta kalır):
```bash
source scripts/yuk-testi/env.sh && (cd api && dotnet run --project src/Omvila.Host -c Release --no-launch-profile -- --role=all --urls http://localhost:5090)
```
Başka bir kabukta:
```bash
scripts/yuk-testi/jetonlar.sh 60                 # 60 uydurma telefon için rezervasyon jetonu (30 dk geçerli)
HIZ=50 SURE=2m k6 run scripts/yuk-testi/rezervasyon.js
```
Değişkenler: `API_URL` (varsayılan `http://localhost:5090`), `BRAND_SLUG` (`kuafor-defne`), `HIZ` (saniyede yeni müşteri, 50), `SURE` (2m), `SENARYO=gezinme` (yalnız okuma; jeton gerekmez, randevu yazılmaz).

- `jetonlar.sh` kodu sahte SMS günlüğünden (`infra.dev_sms_log`) okur; yalnız bu ortamda çalışır. Tek IP'den çok kod istediği için `env.sh` IP başına ve platform geneli OTP sınırlarını yalnız bu ortamda yükseltir.
- Test sunucusuna karşı yalnız `SENARYO=gezinme` ve düşük hızla çalıştırın: `ayni_saat` demo markasına randevu yazar. Canlıya karşı çalıştırmayın.
- Temizlik: `docker rm -f omvila-yuk-pg`.

## Sonuçlar (7 Aralık 2026)
Yerel ölçüm: Apple Silicon geliştirici makinesi, API Release, PostgreSQL 17 Docker'da, k6 aynı makinede. Test sunucusu: Hostinger VPS (docs/mimari/test-ortami.md), k6 İstanbul'daki geliştirici makinesinden.

| Ortam | Hız | İstek/sn | Hata | p95 katalog | p95 gün şeridi | p95 saatler | `ayni_saat` (60 eşzamanlı) |
|---|---|---|---|---|---|---|---|
| Yerel | 50 müşteri/sn | 173 | %0 | 3 ms | 5 ms | 5 ms | 1 randevu, 59 `slot_taken` |
| Yerel | 300 müşteri/sn | 943 | %0 | 7 ms | 13 ms | 13 ms | 1 randevu, 59 `slot_taken` |
| Test sunucusu | 30 müşteri/sn (yalnız gezinme) | 95 | %0 | 72 ms | 85 ms | 123 ms | çalıştırılmadı |

Test sunucusundaki sürelerin yaklaşık 50 ms'si ağ gidiş-dönüşüdür (en kısa istek 49 ms). Demo markası küçüktür (2 şube, 4 personel, 10 hizmet); büyük markalarda müsaitlik hesabı personel ve randevu sayısıyla büyür, canlı öncesi daha büyük demo verisiyle tekrarlanmalıdır.

**Bulgu:** müsaitlik uçları (`availability/days`, `availability/slots`) anonimdir ve hız sınırı yoktur; tek istemci saniyede yüzlerce gün şeridi hesabı isteyebilir. Canlıda ters vekilde veya API'de IP başına sınır önerilir (güvenlik incelemesi, docs/mimari/a3-guvenlik-ve-yuk.md).
