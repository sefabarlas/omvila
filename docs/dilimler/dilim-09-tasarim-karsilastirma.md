# Dilim 9: hediye çeki tasarım karşılaştırması

Bu kayıt, Dilim 9 (C4, [dilim-09-hediye-ceki.md](dilim-09-hediye-ceki.md)) ekranlarını tasarımla karşılaştırır ve kabul kriterlerini testlerle eşler. Tasarım ürün sahibince 11 Aralık 2026'da onaylandı. Yöntem önceki dilimlerdeki gibidir ([dilim-08-tasarim-karsilastirma.md](dilim-08-tasarim-karsilastirma.md)): web görüntüleri Playwright ile alınır ve `design/ekranlar/salon-paneli/` altındaki görüntüyle yan yana gözle karşılaştırılır (açık + koyu). Otomatik piksel karşılaştırması yok.

- **Komut:** `pnpm --filter @omvila/salon-panel e2e` görüntüleri `web/salon-panel/e2e-results/ekranlar/` altına yazar.
- **Ekran listesi** (`e2e/ekranlar.e2e.ts`): HediyeCekleri, HediyeCekleri1199, HediyeCekleri899, HediyeCekleriBos, HediyeCekiSat, HediyeCekiOlustu, HediyeCekiDetay, OdemeAlHediyeCeki, KasaHediyeCeki.
- **Ortam:** Masaüstü 1440×900. Saat sabit: Çarşamba 25 Kasım 2026 12:10 İstanbul.
- **Veri:**
  - Çek yanıtları `e2e/gift-vouchers-demo.ts` (tasarımdaki yedi çek ve bloklar). Uçlar durumlu: satış listeye eklenir, iptal durumu değiştirir.
  - Kasa satırları `e2e/cash-demo.ts` `cashDemo(page, { giftVouchers: true })`.

## Ekranlar

| Ekran | Tasarım | Sonuç |
|---|---|---|
| Hediye çekleri | `HediyeCekleri{,Koyu}.png` | **Uyumlu.** Görünenler: bağlam "Kasa › Kadıköy · bütün şubelerde geçerli", dört blok (Aktif çek, Bu ay satılan, Süresi yaklaşan, Bu ay kullanılan), süzgeç çipleri, "Kod ara", tablo (son günü 30 gün içindeki çek uyarı renginde), alt satır. **Sapma:** "Bu ay kullanılan" alt yazısı tasarımda "14 randevuda", panelde "randevu ödemelerinde". Sözleşme özeti kullanım sayısını vermez. 1199 px'te ikon şeridi, 899 px'te tek sütun bloklar. |
| Boş hâl | `HediyeCekleriBos{,Koyu}.png` | **Uyumlu.** "Henüz hediye çeki yok", açıklama ve "Hediye çeki sat". Bağlamda "bütün şubelerde geçerli" eki yok, tasarımdaki gibi. |
| Hediye çeki sat | `HediyeCekiSat{,Koyu}.png` | **Uyumlu.** Görünenler: şube şeridi, Tutar (1.000) ve Geçerlilik (1 yıl), isteğe bağlı müşteri, Son gün / Kullanım / Tutar özeti, Nakit/Kart/Havale (Kart seçili), "1.000 ₺ al ve çeki oluştur". |
| Hediye çeki hazır | `HediyeCekiOlustu{,Koyu}.png` | **Uyumlu.** Görünenler: kod büyük yazıyla, Tutar, Son gün, Tahsilat "Kart · bugünkü kasaya yazıldı", Satın alan, "Kodu kopyala", "Kapat". Ekran testinde müşteri seçilmediği için Satın alan "—". |
| Ayrıntı yan paneli | `HediyeCekiDetay{,Koyu}.png` | **Uyumlu.** Görünenler: kalan bakiye kartı ve durum rozeti, kod kutusu ve "Kodu kopyala", Satış listesi, Kullanımlar (−450 ₺, −300 ₺), pasif "Çeki iptal et" ve ipucu. **Sapmalar:** <ul><li>Başlık "Kadıköy şubesinde satıldı"; şube adına göre ek üretmek yerine sabit kalıp kullanıldı.</li><li>Satan adı sözleşmede boş olabilir; boşsa "—".</li><li>Kullanım satırındaki şube adı oturumdaki şubelerden okunur. Demo verisinin şube kimliği Prism oturumundakiyle aynı olmadığı için ekran görüntüsünde şube adı yok.</li></ul> |
| Tamamla ve ödeme al (hediye çeki) | `OdemeAlHediyeCeki{,Koyu}.png` | **Uyumlu.** Görünenler: Nakit/Kart/Havale/Hediye çeki, Çek kodu ve Tutar yan yana, yeşil satır "Kalan 1.500 ₺ · 18 Kasım 2027'ye kadar · ödemeden sonra 260 ₺ kalır", "İkinci ödeme ekle", bilgi cümlesinde "Çekle ödenen tutar bugünkü tahsilata girmez; çek satıldığı gün tahsil edildi." **Sapma:** tarih tasarımda "18 Kas 2027", panelde paket penceresindeki gibi uzun ay adı. |
| Kasa | `KasaHediyeCeki{,Koyu}.png` | **Uyumlu.** Görünenler: en üstte "Hediye çeki satışı · **7K4M-Q2PX**" (Kart, 1.000 ₺), çekle ödenen satır "Hediye çeki" rozetiyle ve kalın olmayan tutarla, tablo notu. Toplamlar sunucudan gelir. |

## Kabul kriterleri

| # | Kriter | Kapsayan testler |
|---|---|---|
| 1 | Satış, kasa satırı, Idempotency-Key | `GiftVoucherTests` (entegrasyon: `Criterion1_…`, `SameIdempotencyKey_SellsOnce`); panel `gift-vouchers.test.tsx`; `hediye-ceki.e2e.ts` |
| 2 | Doğrulama | `GiftVoucherTests.Criterion2_Validation_400`, `Permissions_…`; alan `Omvila.Modules.Sales.Tests/GiftVoucherTests` |
| 3 | Kodla arama | `GiftVoucherTests.Criterion3_…`; panel `checkout.test.tsx` ("Hediye çekiyle ödeme") |
| 4–6 | Kasada kullanım, bölünmüş ödeme, uymayan çek | `GiftVoucherCompletionTests`; panel `checkout.test.tsx`; `hediye-ceki.e2e.ts` |
| 7 | İptal | `GiftVoucherTests.Criterion7_…`; panel `gift-vouchers.test.tsx`; `hediye-ceki.e2e.ts` |
| 8 | Süre dolumu | `GiftVoucherCompletionTests`, alan `GiftVoucherTests` |
| 9 | Liste ve özet, izolasyon | `GiftVoucherTests.Criterion3_…`, `IsolationAndPermissionTests`; panel `gift-vouchers.test.tsx` |
| 10 | Birleştirme ve KVKK | `GiftVoucherCompletionTests` |
| 11 | Mesaj yok | `GiftVoucherCompletionTests` (outbox'a satır düşmez) |
| 12 | Panel | panel `gift-vouchers.test.tsx`, `checkout.test.tsx`, `cash.test.tsx`; `ekranlar.e2e.ts`, `hediye-ceki.e2e.ts` |

## Açık kalanlar
- Hukuk teyidi (H-06) bekleniyor. Varsayımlar [dilim-09-hediye-ceki.md](dilim-09-hediye-ceki.md) § Varsayımlar (T-174).
- Yerel denemede Docker'daki Prism başka bir worktree'nin eski sözleşmesini sunuyordu. Bu yüzden `odeme.e2e.ts`, `paketler.e2e.ts`, AyarlarSadakat ve Profilim ekranları yerelde düştü; bu PR'dan önceki kodla da aynı sonuç alındı. CI kendi Prism'ini dalın sözleşmesiyle kurar.
