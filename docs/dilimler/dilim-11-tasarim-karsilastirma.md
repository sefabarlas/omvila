# Dilim 11: ürün satışı ve stok tasarım karşılaştırması

Bu kayıt, Dilim 11 (C3, [dilim-11-urun-satisi-stok.md](dilim-11-urun-satisi-stok.md)) ekranlarını tasarımla karşılaştırır ve kabul kriterlerini testlerle eşler. Tasarım ürün sahibince 12 Aralık 2026'da onaylandı. Yöntem önceki dilimlerdeki gibidir ([dilim-09-tasarim-karsilastirma.md](dilim-09-tasarim-karsilastirma.md)): web görüntüleri Playwright ile alınır ve `design/ekranlar/salon-paneli/` altındaki görüntüyle yan yana gözle karşılaştırılır (açık + koyu). Otomatik piksel karşılaştırması yok.

- **Komut:** `pnpm --filter @omvila/salon-panel e2e` görüntüleri `web/salon-panel/e2e-results/ekranlar/` altına yazar.
- **Ekran listesi** (`e2e/ekranlar.e2e.ts`): Urunler, UrunlerBos, UrunEkle, UrunDetay, StokHareketi, StokSayimi, UrunSat, OdemeAlUrun, KasaUrun, UrunIade.
- **Ortam:** Masaüstü 1440×900. Saat sabit: Çarşamba 25 Kasım 2026 12:10 İstanbul.
- **Veri:**
  - Ürün, sayım ve satış yanıtları `e2e/products-demo.ts` (tasarımdaki sekiz ürün ve bloklar). Uçlar durumlu: stok hareketi, sayım, satış ve iade stoğu değiştirir.
  - Kasa satırları `e2e/cash-demo.ts` `cashDemo(page, { products: true })`.
  - Oturum sahibi Defne Kaya'dır; tasarımdaki "Alya Kaya" yerine ekranlarda bu ad görünür (T-133).

## Ekranlar

| Ekran | Tasarım | Sonuç |
|---|---|---|
| Ürünler | `Urunler{,Koyu}.png` | **Uyumlu.** Görünenler: bağlam "Kasa › Kadıköy · stok bu şube için", Stok sayımı / Ürün ekle / birincil Ürün sat, dört blok (Aktif ürün · stokta 69 adet, Bu ay satılan 46 adet · 17.628,80 ₺, Azalan stok 3 · 1 ürün tükendi, Son sayım 22 Kas), Tümü / Azalan 3 / Tükendi 1 / Arşiv, "Ürün adı veya barkod", tablo (stok adedi durum renginde, Stokta / Azaldı / Tükendi rozetleri, satış yoksa "—"), alt satır "8 ürün gösteriliyor" ve "Ürün yalnız salonda satılır; fiş ve faturayı kendi kasanızdan kesersiniz." Ekran görüntüsündeki deneme ve kontör şeritleri demo oturumundandır (bütün panel ekranlarında). |
| Boş hâl | `UrunlerBos{,Koyu}.png` | **Uyumlu.** "Henüz ürün yok", açıklama ve "Ürün ekle" (boşken birincil). Bloklarda 0 ve "—". |
| Ürün ekle | `UrunEkle{,Koyu}.png` | **Uyumlu.** Ürün adı, ürün markası, barkod, satış fiyatı, satış primi (boşsa personel oranı), azalma eşiği 3, "Başlangıç stoku · Kadıköy". |
| Ayrıntı yan paneli | `UrunDetay{,Koyu}.png` | **Uyumlu.** Başlık "Ürün · Lumen · barkod 8680001234574", stok kartı (2 adet, Azaldı, azalma eşiği 3), Stok girişi / Stoktan düş, fiyat, satış primi "Personel oranı", bu ay satılan "6 adet · 3.360 ₺", son hareketler ve Düzenle / Arşivle. **Sapmalar:** <ul><li>Stok kartında "Nişantaşı'nda 7 adet" yok: ayrıntı yanıtı yalnız istekteki şubenin stoğunu verir.</li><li>Satış hareketi tasarımda "Satış · Selin Öztürk", panelde "Satış · randevuda" / "Satış · randevusuz": hareket görünümü müşteri adı taşımaz (kişisel veri hareket defterine kopyalanmaz).</li></ul> |
| Stok hareketi | `StokHareketi{,Koyu}.png` | **Uyumlu.** Stok girişi / Stoktan düş, adet, not, "2 → 14 adet" önizlemesi. |
| Stok sayımı | `StokSayimi{,Koyu}.png` | **Uyumlu.** Bağlam "Kasa › Ürünler › Kadıköy", Sistemde / Sayılan / Fark (eksik kırmızı, fazla yeşil, boş satır "sayılmadı"), sağda Sayım özeti (3 / 8, 2 ürün, −1 / +1 adet, son sayım), alt not. |
| Ürün sat | `UrunSat{,Koyu}.png` | **Uyumlu.** Müşteri (isteğe bağlı), "Ürün adı veya barkodla ekle", Onarıcı şampuan ×2 (840 ₺) ve Argan bakım yağı ×1 (stok 0, uyarı metni), Satan personel, Toplam 1.530 ₺, Nakit/Kart/Havale, İkinci ödeme ekle, bilgi cümlesi, "1.530 ₺ al ve satışı kaydet". Ekran testinde müşteri ve satan personel seçilmedi. |
| Tamamla ve ödeme al (ürün) | `OdemeAlUrun{,Koyu}.png` | **Uyumlu.** Hizmet kalemleri, kapora −200 ₺, "Ürünler" bölümü ve "Ürün ekle", Onarıcı şampuan ×1 (420 ₺), "Satan personel · ürün primi" (Defne Kaya), Alınacak 1.660 ₺, Kart 1.660, bilgi cümlesinde "ürün stoktan düşer" ve "Hediye çeki ürün tutarını ödemez." Sadakat kuralı açık olduğundan cümlede damga da geçer (demo oturumu). |
| Kasa | `KasaUrun{,Koyu}.png` | **Uyumlu.** En üstte 12:40 "Ürün satışı · El kremi 75 ml ×2" (müşteri "—", Nakit, Mert, 299,80 ₺), Selin Öztürk satırında "Boya ve fön · kalan + Onarıcı şampuan 250 ml ×1" (1.660 ₺), bloklar 11.709,80 ₺ / 3.299,80 ₺ / 7.310 ₺, tablo notu. Yalnız ürünlü satırlar tıklanır. |
| Ürün iadesi | `UrunIade{,Koyu}.png` | **Uyumlu.** Satış şeridi "Selin Öztürk · bugün 12:05 · Kart · satan Defne", satır onay kutusu ve adet, "Stoka geri ekle", İade nedeni, "Kadıköy stoku 15 → 16 adet", "İade tutarı 420 ₺ · Kart", bilgi cümlesi, "420 ₺ iadeyi kaydet". Şube adı oturumda bulunamazsa satır "Şube stoğu" yazar. |

## Kabul kriterleri

| # | Kriter | Kapsayan testler |
|---|---|---|
| 1 | Ürün tanımı, ad ve barkod tekliği, izin | `ProductEndpointTests`; panel `products.test.tsx` (Ürün ekle) |
| 2 | Stok girişi ve çıkışı | `ProductEndpointTests`, alan `ProductStockTests`; panel `products.test.tsx`; `urun-stok.e2e.ts` |
| 3 | Ürün sat (randevusuz), Idempotency-Key, prim | `ProductSaleEndpointTests`, alan `ProductSaleTests`; panel `products.test.tsx` (Ürün sat); `urun-stok.e2e.ts` |
| 4 | Tamamla ve ödeme al'da ürün | `ProductCompletionTests`; panel `checkout.test.tsx` (OdemeAlUrun) |
| 5 | Çek ürünü ödemez | `ProductCompletionTests`; panel `checkout.test.tsx` |
| 6 | Eksi stok | `ProductSaleEndpointTests`, alan `ProductStockTests`; panel `products.test.tsx` ("Stokta görünmüyor") |
| 7 | Düşük stok, süzgeçler, bildirim yok | `ProductEndpointTests`, alan `ProductStockTests`; panel `products.test.tsx` |
| 8 | Sayım | `ProductEndpointTests`; panel `products.test.tsx`; `urun-stok.e2e.ts` |
| 9 | İade, beklenen nakit, prim ters kaydı | `ProductSaleEndpointTests`, alan `ProductSaleTests`; panel `products.test.tsx` (Kasa ve iade); `urun-stok.e2e.ts` |
| 10 | Arşiv, `product_unavailable` | `ProductEndpointTests`, `ProductSaleEndpointTests`, `ProductCompletionTests` |
| 11 | İzolasyon ve kapsam | `IsolationAndPermissionTests`, `ProductEndpointTests` |
| 12 | Birleştirme ve KVKK | `ProductSaleEndpointTests` (`CustomerProductSalesParticipant`), `DataExportAndRetentionTests` |
| 13 | Online yok, mesaj yok | `ProductSaleEndpointTests` (outbox'a satır düşmez), `check_no_payments.py` |
| 14 | Panel | panel `products.test.tsx`, `checkout.test.tsx`, `cash.test.tsx`; `ekranlar.e2e.ts`, `urun-stok.e2e.ts` |

Demo verisi: `DemoSeedTests.Seed_AddsProductsStockAndSales`.

## Açık kalanlar
- 4010 portunda başka bir worktree'nin Prism'i çalıştığı için yerel deneme dalın sözleşmesiyle 4011'de açılan Prism'e karşı yapıldı. CI kendi Prism'ini dalın sözleşmesiyle kurar.
