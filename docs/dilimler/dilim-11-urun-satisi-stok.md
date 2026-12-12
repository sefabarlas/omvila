# Dilim 11: Ürün satışı ve stok (C3)

## Amaç
Salon raftaki ürünleri (şampuan, maske, bakım yağı) OMVILA'da tanımlar, şube şube stoğunu tutar ve sattığı ürünü kasaya kalem olarak yazar. Satış stoktan düşer, iade stoka geri eklenir, azalan ürün listede işaretlenir. **OMVILA para almaz** (kural 1): ürün yalnız salonda satılır, tahsilat salonun kendi nakit, POS veya havalesidir ve OMVILA'da yalnız kaydı tutulur. Online ürün satışı, kart formu, fiş veya fatura kesimi yoktur. Karar: [yol-haritasi.md](../urun/yol-haritasi.md) C3, [KARAR-GUNLUGU.md](../urun/KARAR-GUNLUGU.md) § Faz C kararları (sıra 5, "tek başına bir dilim"). Ürün sahibinin notu: kasaya kalem, stok düşümü. Varsayımlar [T-175](../acik-sorular.md).

## Kapsam
- **Ürün kataloğu (marka geneli):** ad, isteğe bağlı ürün markası (üretici) ve barkod, satış fiyatı (kuruşlu olabilir; marka geneli, şube fiyatı yok), isteğe bağlı ürüne özel satış primi oranı, azalma eşiği (adet, varsayılan `ProductDefaultLowStockThreshold`). Ürün silinmez, arşivlenir: arşivdeki ürün satılamaz, geçmiş satışlarda adıyla görünür. Ad, marka içinde aktif ürünler arasında benzersizdir; barkod marka içinde benzersizdir. İzin `product.manage` (yalnız işletme sahibi).
- **Stok (şube başına):** stok bir alan değil, hareket defterinden hesaplanır: `Σ Delta` (ürün × şube). Hareket türleri: **Giriş** (tedarikçiden gelen, elle), **Satış**, **İade**, **Salonda kullanıldı**, **Fire** ve **Sayım düzeltmesi**. Giriş ve çıkışı şube yöneticisi kendi şubelerinde yapar (`stock.manage`); adet 1–`ProductMaxMovementQuantity`, not isteğe bağlı (çıkışta neden seçilir).
- **Stok sayımı:** şubenin aktif ürünleri "sistemde" adediyle listelenir, salon saydığı adedi girer; boş bırakılan satır sayılmamış sayılır ve değişmez. Kaydedince her farklı satır için bir sayım düzeltmesi yazılır (`StockCount` + satırları: beklenen, sayılan). Son sayım günü Ürünler sayfasında görünür.
- **Stok eksiye düşebilir:** satış stok yetmese de yapılır (ürün salonun elinde, kayıt eksik olabilir); stok 0 veya altındaki ürün "Tükendi" rozetini alır ve satışta "stokta yok" uyarısı görünür, engellemez. Eksi stok bir sonraki girişte veya sayımda düzelir.
- **Düşük stok göstergesi:** stok ≤ eşik ise "Azaldı", ≤ 0 ise "Tükendi" rozeti; Ürünler sayfasında "Azalan stok" bloğu ve süzgeci. Bildirim (SMS, push, e-posta, uygulama içi) yok.
- **Kasaya ürün kalemi (iki yol):**
  1. **Tamamla ve ödeme al:** randevu kalemlerinin altında "Ürünler" bölümü ve "Ürün ekle" (ad veya barkodla arama, adet). Alınacak tutar = hizmetler − kapora + ürünler. Ürün satışı randevuyla aynı işlemde yazılır (`ProductSale`, randevuya bağlı). Satan personel varsayılan olarak randevunun ilk kalemindeki personeldir, pencerede değiştirilebilir.
  2. **Ürün sat (randevusuz):** Kasa › Ürünler'deki "Ürün sat" penceresi: isteğe bağlı müşteri, ürün satırları, isteğe bağlı satan personel, ödeme yöntemi (Nakit, Kart = salonun kendi POS'u, Havale; "İkinci ödeme ekle" ile bölünebilir). Kapıdan gelip yalnız ürün alan müşteri için.
  Her iki yolda satış fiyatı katalogdan gelir, satışta değiştirilemez (indirim kapsam dışı); satır adı ve birim fiyatı satışa kopyalanır. İzin `payment.collect`, şube kapsamıyla.
- **Ödeme ve muhasebe:** ürün satışı tahsilattır: Kasa'da kendi yöntemiyle sayılır, "Bugün tahsil edilen", yöntem kartları, beklenen nakit ve raporlardaki net tahsilat ile gelir toplamına girer. Tahsilat `PaymentAllocation(TargetType = ProductSale)` ile satışa tahsis edilir. **Hediye çeki ürün kalemini ödemez** (C4: çek randevu hizmeti için): Tamamla ve ödeme al'da çek tutarı hizmet kısmını aşamaz; paketten düşme ve sadakat hediyesi ürüne uygulanmaz.
- **Satış primi:** satan personele, satır tutarı üzerinden `CommissionEntry(Type = Sale)` doğar. Oran = ürüne özel oran ?? personelin `SaleCommissionPercent`'i (paket satış primiyle aynı oran). Satan personel seçilmemişse prim yok. İadede eksi tutarlı ters kayıt.
- **İade ("Ürün iadesi"):** Kasa'daki ürün satırından açılır. İade edilecek satır ve adet seçilir; "Stoka geri ekle" varsayılan açıktır (açılmış veya hasarlı üründe kapatılır, o zaman stok değişmez); neden zorunlu. İade tutarı satışa tahsisli tahsilatta "Salon iade etti" gibi iade işaretlenir (parayı salon kendisi geri verir; nakit iade o günün beklenen nakdinden düşer, W3). Satış `PartiallyReturned` veya `Returned` olur. Süre sınırı yok. İzin `payment.collect`, satış şubesi kapsamı.
- **Ürünler sayfası ("Kasa › Ürünler"):** Kasa sayfasının başlığındaki "Ürünler" butonuyla açılan alt sayfa (kenar çubuğunda Kasa etkin kalır, yeni menü satırı yok; Hediye çekleri ile aynı desen). Şube seçicideki şubenin stoğunu gösterir. Üstte dört blok: aktif ürün sayısı ve stoktaki toplam adet, bu ay satılan (adet, tutar), azalan stok (eşik altındaki ürün sayısı), son sayım günü. Süzgeç: Tümü, Azalan, Tükendi, Arşiv; ad veya barkod araması (barkod okuyucu klavye gibi yazar). Tablo: ürün (ad, ürün markası), fiyat, stok, durum rozeti, bu ay satılan. Satıra tıklayınca yan panel: stok bloğu ve eşik, fiyat, prim, barkod, "Stok girişi" ve "Stoktan düş", son hareketler (tür, adet, kim, ne zaman, not), "Düzenle" ve "Arşivle". Görme izni `payment.collect`, `stock.manage` veya `product.manage`.
- **OMVILA İşletme** (ürün sahibi kararı, 12 Aralık 2026): panelin bütün ürün işleri uygulamada da yapılır; uçlar, izinler ve metinler aynıdır. Menü › İşletme'de "Ürünler" satırı ve Kasa başlığında "Ürünler" düğmesi (görme izni panelle aynı); Ürünler (bloklar, süzgeç, ad veya barkod araması), ürün ayrıntısı (stok, son hareketler, Düzenle, Arşivle), Ürün ekle, Stok girişi ve Stoktan düş (alt sayfa), Stok sayımı, Ürün sat (tam ekran), Tamamla ve ödeme al'da "Ürünler" bölümü, Kasa'da ürün satırı ve Ürün iadesi (alt sayfa). Kamerayla barkod okuma yok; barkod aramaya yazılır. Ekranlar `design/ekranlar/isletme-uygulamasi/` (Urunler, UrunlerBos, UrunDetay, UrunEkle, StokHareketi, StokDus, StokSayimi, UrunSat, OdemeAlUrun, KasaUrun, UrunIade).
- **Müşteri kartı:** müşterili satışın tahsilatı Ödemeler sekmesinde "Ürün satışı · Onarıcı şampuan ×2" satırıyla görünür (var olan satır deseni). Ayrı sekme yok.
- **Müşteri uygulaması:** Ödemelerim'de ürün satışı tahsilatı var olan satır deseniyle "Ürün satışı" adıyla görünür; ürün kataloğu, stok ve online satış görünmez.
- **Birleştirme:** satışlar hayatta kalan karta taşınır. **KVKK silmesi:** satışın müşteri bağlantısı boşaltılır; satış, tahsilat ve stok hareketleri kalır.
- **Demo verisi:** Kuaför Defne Kadıköy'de 8 ürün (biri azalan, biri tükenen, biri arşivde), Nişantaşı'nda farklı stok; bu ay üç satış (biri Selin Öztürk'ün randevusunda, biri randevusuz, biri kısmen iade edilmiş) ve bir sayım.

**Kapsam dışı:** online ürün satışı, rezervasyon sayfasında veya müşteri uygulamasında ürün kataloğu (kural 1); fiş, fatura, e-arşiv ve yazar kasa (ÖKC) bağlantısı (salon kendi kasasından keser); tedarikçi, satın alma siparişi ve alış maliyeti (kâr raporu); şubeler arası stok transferi (iki ayrı hareketle yapılır: bir şubede "Stoktan düş", ötekinde "Stok girişi"); şubeye özel fiyat; satışta indirim veya fiyat değiştirme; ürün varyantı (boy, renk) ve kategorisi; düşük stok bildirimi; hizmete bağlı otomatik ürün tüketimi (reçete); hediye çeki, paket veya sadakat hediyesiyle ürün ödemesi; Raporlar sayfasında ayrı ürün tablosu (Ürünler sayfasındaki bloklar yeter; ürün satışı gelir ve net tahsilat toplamlarına girer); CSV ile ürün içe aktarma.

## Ekranlar
`salon-paneli/`: Urunler, UrunlerBos, UrunEkle, UrunDetay, StokHareketi, StokSayimi, UrunSat, OdemeAlUrun, KasaUrun, UrunIade; Kasa ve KasaBos başlığına "Ürünler" butonu, Kasa tablo notunun güncellenmesi ("Ürün satışı ve fiş kesimi bu sürümde yok" kalkar). Açık + koyu.

## Alan modeli (Sales modülü)
- `Product`: `Name` (120), `Manufacturer?` (60, ekranda "Ürün markası"), `Barcode?` (40, marka içinde benzersiz), `PriceMinor`, `CurrencyCode`, `SaleCommissionPercentOverride?`, `LowStockThreshold` (int ≥ 0), `IsActive`, `Version`.
- `ProductStockMovement` (defter): `ProductId`, `BranchId`, `Kind` (`Received`, `Sold`, `Returned`, `Consumed`, `Damaged`, `Counted`), `Delta` (+/−), `ProductSaleLineId?`, `StockCountId?`, `Note?` (200), `ByUserId?`, `OccurredUtc`. Stok = `Σ Delta`. Aynı ürün ve şubeye yazan işlemler sıralı yürür (ürün-şube stok satırı kilitlenir; özet satır yalnız defterin toplamıdır).
- `StockCount`: `BranchId`, `CountedUtc`, `ByUserId`, `Note?`; `StockCountLine`: `StockCountId`, `ProductId`, `ExpectedQuantity`, `CountedQuantity`.
- `ProductSale`: `BranchId`, `BrandCustomerId?`, `AppointmentId?`, `SellerStaffId?`, `SoldUtc`, `SoldByUserId?`, `TotalMinor`, `CurrencyCode`, `Status` (`Recorded`, `PartiallyReturned`, `Returned`).
- `ProductSaleLine`: `ProductSaleId`, `ProductId`, `NameSnapshot`, `UnitPriceMinor`, `Quantity` (1–`ProductMaxLineQuantity`), `ReturnedQuantity`.
- `ProductReturn`: `ProductSaleId`, `AmountMinor`, `Restock`, `Reason`, `ByUserId`, `ReturnedUtc`; satırları `ProductReturnLine` (`ProductSaleLineId`, `Quantity`).
- `PaymentAllocation.TargetType` yeni değer `ProductSale`. `CommissionEntry` yeni alan `ProductSaleLineId?` (`Type = Sale`).

## Sözleşme
- `GET /manage/products` (`manageListProducts`; `payment.collect` veya `stock.manage` veya `product.manage`): `branchId`, `filter` (`all`, `low`, `out`, `archived`), `q` (ad veya barkod), imleç; yanıtta `items` (şube stoğu, durum, bu ay satılan) ve `summary` (dört blok).
- `POST /manage/products` (`manageCreateProduct`; `product.manage`, Idempotency-Key): `{ name, manufacturer?, barcode?, price, saleCommissionPercent?, lowStockThreshold, initialStock?: { branchId, quantity } }` → 201 `ProductDetail`.
- `GET /manage/products/{id}` (`manageGetProduct`; `branchId`): ayrıntı, şube stoğu, son hareketler; ETag.
- `PATCH /manage/products/{id}` (`manageUpdateProduct`; `product.manage`, If-Match): ad, ürün markası, barkod, fiyat, prim, eşik, `isActive` (arşiv).
- `POST /manage/products/{id}/stock-movements` (`manageRecordStockMovement`; `stock.manage`): `{ branchId, kind: Received | Consumed | Damaged, quantity, note? }`.
- `POST /manage/stock-counts` (`manageRecordStockCount`; `stock.manage`, Idempotency-Key): `{ branchId, lines: [{ productId, countedQuantity }] }` → yazılan düzeltmeler.
- `POST /manage/product-sales` (`manageSellProducts`; `payment.collect`, Idempotency-Key): `{ branchId, customerId?, sellerStaffId?, lines: [{ productId, quantity }], payments: [{ method, amount }] }` → 201 `ProductSaleDetail`. Toplam tutmazsa 409 `payment_total_mismatch`.
- `GET /manage/product-sales/{id}` (`manageGetProductSale`): satırlar, tahsilatlar, iadeler; ETag.
- `POST /manage/product-sales/{id}/returns` (`manageReturnProducts`; `payment.collect`, If-Match): `{ lines: [{ lineId, quantity }], restock, reason }`.
- `manageCompleteAppointment` gövdesine `productLines: [{ productId, quantity }]` ve `productSellerStaffId?`; toplam = hizmetler − kapora + ürünler. Çek toplamı hizmet kısmını aşarsa 400 `validation_failed`.
- `CashPaymentView.targetType`'a `ProductSale` ve satırda `productSummary` ("Onarıcı şampuan ×2"); müşteri uygulaması ödeme satırında hedef türü `ProductSale`. Enum ve alan eklemeleri kırıcı değildir (C4'teki `GiftVoucher` gibi).
- İzin kataloğuna `product.manage` ve `stock.manage` (`GET /manage/session` listesinde).

## Kabul kriterleri
1. **Ürün tanımı:** Given işletme sahibi, When `manageCreateProduct` "Onarıcı şampuan 250 ml", 420 ₺, eşik 3, Kadıköy başlangıç stoku 12, Then 201, Kadıköy stoku 12 (bir `Received` hareketi), Nişantaşı stoku 0. Aynı adla ikinci aktif ürün veya aynı barkod → 400 `validation_failed` (alan hatası); fiyat ≤ 0 → 400; şube yöneticisi veya personel → 403.
2. **Stok girişi ve çıkışı:** Given Kadıköy yöneticisi, When `manageRecordStockMovement` Received 6, Then stok 18; Consumed 1 "Salonda kullanıldı" → 17. Nişantaşı için → 404 (kapsam dışı şube); personel → 403; adet 0 veya sınır üstü → 400.
3. **Ürün sat (randevusuz):** Given stok 17, When `manageSellProducts` Selin Öztürk, 2 × Onarıcı şampuan, Nakit 840 ₺, satan Alya, Then 201, stok 15, Kasa'da Nakit 840 ₺ "Ürün satışı · Onarıcı şampuan ×2" satırı, "Bugün tahsil edilen" 840 ₺ artar, Alya'ya ürün satış primi (oran ürün ?? personel) yazılır. Aynı Idempotency-Key ikinci satış yazmaz. Toplam tutmazsa 409 `payment_total_mismatch`, stok değişmez.
4. **Tamamla ve ödeme al'da ürün:** Given Boya (1.250 ₺) + Fön (190 ₺), 200 ₺ kapora, When 1 × Onarıcı şampuan ile Kart 1.660 ₺ tamamlanır, Then randevu `Completed`, randevuya bağlı `ProductSale` 420 ₺, stok 1 azalır, tahsilat randevuya 1.240 ₺ ve satışa 420 ₺ tahsis edilir, hizmet primi 1.240 ₺ tabanıyla, ürün primi 420 ₺ tabanıyla randevunun personeline yazılır.
5. **Çek ürünü ödemez:** Given 2.000 ₺ bakiyeli çek ve 1.240 ₺ hizmet + 420 ₺ ürün, When çek 1.660 ₺ gönderilir, Then 400 `validation_failed`, hiçbir şey yazılmaz; çek 1.240 ₺ + Nakit 420 ₺ kabul edilir.
6. **Eksi stok:** Given stok 0, When ürün satılır, Then satış yazılır, stok −1, ürün "Tükendi"; listede eksi adet görünür.
7. **Düşük stok:** stok ≤ eşik olan aktif ürün `low`, ≤ 0 olan `out` süzgecinde döner; `summary` azalan sayısını verir; arşivdeki ürün bu sayılara girmez. Hiçbir bildirim üretilmez.
8. **Sayım:** Given sistemde 15 ve 4 adet iki ürün, When `manageRecordStockCount` 14 ve 4 gönderilir, Then yalnız ilk ürüne −1 `Counted` hareketi ve sayım satırları yazılır; gönderilmeyen ürün değişmez; son sayım günü `summary`'de.
9. **İade:** Given 2 adetlik nakit satış, When `manageReturnProducts` 1 adet, `restock = true`, neden "Alerji yaptı", Then stok 1 artar, tahsilat 420 ₺ iade işaretlenir, o günün beklenen nakdi 420 ₺ azalır, satış `PartiallyReturned`, prime −pay ters kayıt; `restock = false` stok değiştirmez. İade edilenden fazla adet → 409 `invalid_state_transition`; neden boş → 400; If-Match tutmazsa 412.
10. **Arşiv:** arşivdeki ürün satışta 409 `product_unavailable` (yeni hata kodu) döner; geçmiş satışlarda adı görünür; arşivden çıkarılınca yeniden satılır.
11. **İzolasyon ve kapsam:** başka markanın ürünü ve satışı görünmez (RLS); şube yöneticisi yalnız kendi şubelerinin stoğunu, satışını ve hareketini görür ve yazar; başka şubenin satışını iade edemez (404).
12. **Birleştirme ve KVKK:** müşteri kartı birleşince satışları hayatta kalan karta bağlanır; KVKK silmesinde bağlantı boşalır, satış ve stok hareketleri kalır.
13. **Online yok, mesaj yok:** public uçlarda ve müşteri uygulamasında ürün kataloğu ve stok alanı yoktur (yalnız ödeme satırında `ProductSale` hedef türü); satış, iade, stok ve sayım hiçbir bildirim üretmez; `scripts/check_no_payments.py` geçer.
14. **Panel:** Kasa › Ürünler sayfası (bloklar, süzgeç, arama, boş hâl), "Ürün ekle" penceresi, ürün yan paneli ve stok hareketi penceresi, stok sayımı sayfası, "Ürün sat" penceresi; Tamamla ve ödeme al'da "Ürünler" bölümü alınacak tutarı günceller; Kasa'da ürün satırları ve "Ürün iadesi" penceresi.

## İş planı (PR'lar)
1. Bu belge ve alan belgeleri (alan-modeli, sözlük, roller-yetkiler, sureler-ve-ayarlar, açık sorular T-175, yol haritası C3 "Yapılıyor").
2. Tasarım: salon paneli tuvali ve `design/ekranlar/salon-paneli/` (açık + koyu), envanter.
3. **Ürün sahibi onayı** (tasarım ve T-175): verildi, 12 Aralık 2026.
4. Sözleşme: yukarıdaki uçlar, alanlar, izinler → lint → generate.
5. API: ürün, stok defteri, hareket, sayım, liste ve ayrıntı (1, 2, 7, 8, 10, 11).
6. API: randevusuz satış, tamamlamada ürün, kasa ve net tahsilat, prim, iade, birleştirme ve KVKK katılımcıları, demo verisi (3–6, 9, 12, 13).
7. Salon paneli: Kasa › Ürünler, ürün ekle, yan panel, stok hareketi, sayım (14).
8. Salon paneli: Ürün sat, Tamamla ve ödeme al'da ürünler, Kasa satırları ve iade (14).
9. Uçtan uca testler, tasarım karşılaştırması (`dilim-11-tasarim-karsilastirma.md`), yol haritası C3 durumu.

## Uçtan uca ve tasarım
- `web/salon-panel/e2e/urun-stok.e2e.ts` (14), `ekranlar.e2e.ts`'e on ekran.
- API: `ProductStockTests` (alan; defter, durum, eşik), `ProductEndpointTests`, `ProductSaleTests` ve `ProductCompletionTests` (entegrasyon; 1–13). `IsolationAndPermissionTests`'te `SeedBrandAsync`'e ürün, satış ve sayım kimlikleri.
- Tasarım karşılaştırması: `dilim-11-tasarim-karsilastirma.md`.

## Varsayımlar (T-175; ürün sahibince onaylandı, 12 Aralık 2026)
1. **Yer:** Ürünler Kasa'nın alt sayfasıdır (Kasa › Ürünler), kenar çubuğunda yeni menü yok (Hediye çekleri gibi). Ayrı "Ürünler" menüsü istenirse bütün ekranların kenar çubuğu değişir.
2. **Katalog marka geneli, stok şube başına, fiyat marka geneli.** Şubeye özel fiyat yok.
3. **Stok eksiye düşebilir;** satış engellenmez, "Tükendi" ve uyarı gösterilir.
4. **Azalma eşiği** ürün başına (varsayılan 3); bildirim yok, yalnız gösterge.
5. **Satış primi var:** oran ürüne özel ?? personelin satış primi oranı (paketle aynı); satan personel seçilmezse prim yok. Tamamlamada varsayılan satan, randevunun ilk kalemindeki personel.
6. **Hediye çeki, paket ve sadakat hediyesi ürünü ödemez.** Ürün nakit, kart veya havaleyle ödenir.
7. **İade:** süre sınırı yok, neden zorunlu, "Stoka geri ekle" varsayılan açık; para iadesini salon yapar, OMVILA kaydı iade işaretler.
8. **Fiyat satışta değiştirilemez** (indirim yok).
9. **Yetki:** ürün tanımı `product.manage` (yalnız işletme sahibi; Roller ekranında "Hizmet ve fiyat düzenleme" grubuna bağlı); stok girişi, çıkışı ve sayım `stock.manage` (sahip ve şube yöneticisi; "Kasa ve ödeme alma" grubuna bağlı); satış ve iade `payment.collect`. Roller ekranında yeni satır yok.
10. **Fiş/fatura yok:** OMVILA satış kaydı tutar, mali belgeyi salon kendi kasasından keser.
