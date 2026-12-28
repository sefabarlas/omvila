# Dikey dilimler

Her dilim, uçtan uca çalışan ve gösterilebilen bir parçadır: sözleşme + backend + en az bir istemci + testler. Dilimler sırayla tamamlanır. Bir dilim içinde işler paralel yürüyebilir (backend ve istemciler sözleşme ve mock sayesinde birbirini beklemez).

| # | Dilim | Ana yüzeyler | Durum |
|---|---|---|---|
| 1 | [Giriş + salon kurulumu](dilim-01-giris-ve-kurulum.md) | api, salon-panel | Tamamlandı (ürün sahibi demosu yapıldı (19 Aralık 2026, test sunucusu); açık sorular 6 Aralık 2026'da onaylandı) |
| 2 | [Müsaitlik + rezervasyon sayfası + panel takvimi](dilim-02-musaitlik-rezervasyon-takvim.md) | api, rezervasyon, salon-panel | Tamamlandı (ürün sahibi demosu yapıldı (19 Aralık 2026, test sunucusu); açık sorular 6 Aralık 2026'da onaylandı) |
| 3 | [Onay akışı + SMS](dilim-03-onay-ve-sms.md) | api, salon-panel, rezervasyon | Tamamlandı (gerçek SMS sağlayıcısı Mutlucell, T-03; ürün sahibi demosu yapıldı (19 Aralık 2026, test sunucusu)) |
| 4 | [Kapora havalesi](dilim-04-kapora-havalesi.md) | api, rezervasyon, salon-panel | Tamamlandı (müşteri uygulaması ekranları ve kriter 9 Dilim 5'te, V8; ürün sahibi demosu yapıldı (19 Aralık 2026, test sunucusu)) |
| 5 | [Mobil uygulamalar + bekleme listesi + kapıda sıra + paket + kasa](dilim-05-mobil-bekleme-sira.md) | api, isletme, musteri, salon-panel, rezervasyon | Tamamlandı (mağaza yayını K4'e bağlı; açık kalanlar [karşılaştırma kaydında](dilim-05-tasarim-karsilastirma.md#açık-kalanlar)); ürün sahibi demosu yapıldı (19 Aralık 2026, test sunucusu) |
| 6 | [Abonelik + platform paneli + raporlar](dilim-06-abonelik-platform-rapor.md) | api, platform-panel, salon-panel, tanitim | Uygulandı (kart akışı T-06, fiyatlar S-14 gereği platform panelinden girilmeyi bekliyor, OMVILA banka hesabı canlıda bağlı; açık kalanlar [karşılaştırma kaydında](dilim-06-tasarim-karsilastirma.md#açık-kalanlar)); tamamlandı, ürün sahibi demosu yapıldı (19 Aralık 2026, test sunucusu) |
| 7 | [Tekrar randevu listesi (C1)](dilim-07-tekrar-randevu.md) | api, salon-panel | Tamamlandı (ürün sahibi kapattı, 9 Aralık 2026; [karşılaştırma kaydı](dilim-07-tasarim-karsilastirma.md)) |
| 8 | [Sadakat kartı (C6)](dilim-08-sadakat-karti.md) | api, salon-panel, rezervasyon, musteri | Tamamlandı ([karşılaştırma kaydı](dilim-08-tasarim-karsilastirma.md)); ürün sahibi demosu yapıldı (19 Aralık 2026, test sunucusu) |
| 9 | [Hediye çeki (C4)](dilim-09-hediye-ceki.md) | api, salon-panel | Uygulandı ([karşılaştırma kaydı](dilim-09-tasarim-karsilastirma.md)); tasarım onaylandı (11 Aralık 2026); ürün sahibi demosu yapıldı (19 Aralık 2026, test sunucusu); hukuk teyidi (H-06) bekliyor |
| 10 | [Salon yönetimi OMVILA İşletme'de (A8)](dilim-10-isletme-uygulamasi-yonetim.md) | isletme, salon-panel | Tamamlandı (Parça 1–3, 12 Aralık 2026; [karşılaştırma kaydı](dilim-10-tasarim-karsilastirma.md)); ürün sahibi demosu yapıldı (28 Aralık 2026'da bildirildi) |
| 11 | [Ürün satışı ve stok (C3)](dilim-11-urun-satisi-stok.md) | api, salon-panel | Uygulandı ([karşılaştırma kaydı](dilim-11-tasarim-karsilastirma.md)); tasarım ve varsayımlar (T-175) onaylandı (12 Aralık 2026); tamamlandı, ürün sahibi demosu yapıldı (19 Aralık 2026, test sunucusu) |
| 12 | [Platform panelinde marka takibi](dilim-12-marka-takibi.md) | api, platform-panel | Uygulandı ([karşılaştırma kaydı](dilim-12-tasarim-karsilastirma.md)); tasarım ürün sahibince onaylandı (24 Aralık 2026); ürün sahibi demosu bekliyor, canlıya dağıtım 26 Aralık 2026'dan sonra |
| 13 | [Markayı askıya alma](dilim-13-marka-askiya-alma.md) | api, platform-panel, salon-panel, isletme | Uygulandı ([karşılaştırma kaydı](dilim-13-tasarim-karsilastirma.md)); kapsam, kararlar ve tasarımlar onaylandı (24 Aralık 2026, T-189); canlıda (26 Aralık 2026); tamamlandı (ürün sahibi kapattı, 27 Aralık 2026; demo yapılmadı) |
| 14 | [Yeni işletme türleri, ilk dalga (E1)](dilim-14-yeni-isletme-turleri.md) | contracts, api, salon-panel, isletme, rezervasyon, musteri, tanitim | Başladı: kapsam ve kararlar onaylandı (28 Aralık 2026); tasarım bekliyor |

## Bir dilime başlarken (ajan)
1. Dilim belgesini, ilgili ekranları (`design/ekran-envanteri.md`) ve açık soruları okuyun.
2. Sözleşmede eksik uç varsa `contracts/yol-haritasi.md`'den alıp ekleyin (ayrı PR: `contract(...)`).
3. İşi PR'lara bölün: backend (modül/özellik bazında) ve istemci (ekran bazında). Her PR kabul kriterlerinden birini veya birkaçını kapatır.
4. Dilim, kabul kriterlerinin tümü uçtan uca testle geçince ve ürün sahibi demoyu onaylayınca biter (`tanim-bitti.md § Dilim tamamlandı`).

Kabul kriterleri Given/When/Then biçimindedir ve doğrudan entegrasyon veya uçtan uca test adına dönüşür.
