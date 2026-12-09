# Dilim 8: sadakat kartı tasarım karşılaştırması

Dilim 8 (C6, [dilim-08-sadakat-karti.md](dilim-08-sadakat-karti.md)) ekranlarının tasarımla karşılaştırma kaydı ve kabul kriterlerinin test eşlemesi. Yöntem önceki dilimlerdeki gibi ([dilim-06-tasarim-karsilastirma.md](dilim-06-tasarim-karsilastirma.md)): web görüntüleri Playwright ile alınır ve `design/ekranlar/` altındaki görüntüyle yan yana gözle karşılaştırılır (açık + koyu); otomatik piksel karşılaştırması yok. Flutter ekranı golden testiyle sınanır.

- Salon paneli: `pnpm --filter @omvila/salon-panel e2e` → `web/salon-panel/e2e-results/ekranlar/` (`e2e/ekranlar.e2e.ts`: AyarlarSadakat, AyarlarSadakat899, MusteriKarti, SadakatDuzelt, OdemeAlHediye). Masaüstü 1440×900. Saat sabit: Çarşamba 25 Kasım 2026 12:10 İstanbul. Sadakat yanıtları `e2e/loyalty-demo.ts` (hedef 10, 7 damga, bir Fön hakkı).
- Rezervasyon sayfası: `pnpm --filter @omvila/rezervasyon e2e` (`e2e/randevum.e2e.ts`: Randevum, RandevumSadakatHediye).
- Müşteri uygulaması: `mobile/musteri/test/features/hesap_test.dart` (Paketlerim golden `test/goldens/goldens/ci/paketler.png`).

## Ekranlar

| Ekran | Tasarım | Sonuç |
|---|---|---|
| Ayarlar › Sadakat kartı | `salon-paneli/AyarlarSadakat{,Koyu}.png` | Uyumlu: kural anahtarı kart başlığında, hedef (2–50, "randevu" son eki), hediye hizmet, Tüm / Seçili hizmetler, geçerlilik (Süresiz / 90 / 180 / 365 gün), "Nasıl işler" ve "Müşteri nasıl görür" önizlemesi. 899 px'te tek sütun. |
| Müşteri kartı sadakat bloğu | `salon-paneli/MusteriKarti{,Koyu}.png` | Uyumlu: "7/10 damga · 3 randevu sonra Fön hediye", on damga (sonuncu hediye ikonu), "1 hediye hakkı · Fön / Tamamla ve ödeme al ekranında kullanılır", "Düzelt" (yalnız loyalty.adjust). Kural kapalıysa blok yok. Hak kutusunun ikinci satırı yan sütun genişliğinde iki satıra sarılabilir. |
| Damgayı düzelt | `salon-paneli/SadakatDuzelt{,Koyu}.png` | Uyumlu: açıklama, Damga ekle / Damga geri al, sayı adımlayıcısı, zorunlu Neden ve ipucu, "Düzeltmeden sonra 9/10 damga", Vazgeç / Düzeltmeyi kaydet. Hedefi geçen eklemede önizleme "· 1 hediye hakkı" ekler (tasarımda bu durum yok). |
| Tamamla ve ödeme al (hediye) | `salon-paneli/OdemeAlHediye{,Koyu}.png` | Uyumlu: "Sadakat hediyesini kullan" kutusu (açıkken marka çerçevesi), Fön satırı üstü çizili 190 ₺ → 0 ₺ ve "Hediye" rozeti, alınacak 1.050 ₺, alt not "(hediye kaleminde prim yok) … sadakat kartına 1 damga eklenir". Damga cümlesi yalnız kural okunabildiğinde (settings.manage) yazılır. |
| Randevum | `rezervasyon-sayfasi/Randevum{,Koyu}.png` | Uyumlu: damga ilerlemesi ve "N randevu sonra … hediye". Sapma: hediye hakkı kutusu Randevum tasarımında yok; müşteri uygulaması Paketler'deki kutu deseniyle eklendi (RandevumSadakatHediye). İpucu cümlesi yalnız onay bekleyen veya onaylı randevuda görünür. |
| Paketlerim | `musteri-uygulamasi/Paketler{,Koyu}.png` | Uyumlu: salon başına sadakat kartı, damgalar, hak kutusu. Sapmalar: "N randevu sonra" satırı yalnız hak yokken; aynı hizmetin hakları tek kutuda sayılır; son kullanım günü varsa eklenir. |

## Kabul kriterleri

| # | Kriter | Kapsayan testler |
|---|---|---|
| 1 | Kural kaydı, sınırlar, yetki | `LoyaltyProgramTests`; panel `loyalty-settings.test.tsx` |
| 2–4 | Damga, seçili hizmetler, hak doğumu | `LoyaltyTests` (alan), `LoyaltyCompletionTests` |
| 5–7 | Kasada kullanım, uymayan hak, yalnız hediye | `LoyaltyCompletionTests`; panel `checkout.test.tsx` (`sadakat hediyesi (OdemeAlHediye)`) |
| 8 | Düzeltme | `LoyaltyCardTests`; panel `customer-loyalty.test.tsx` |
| 9 | Kural değişikliği | `LoyaltyCardTests` |
| 10 | Geçerlilik işi | `LoyaltyCardTests` |
| 11 | Birleştirme ve KVKK | `LoyaltyCardTests` |
| 12 | Müşteri yüzleri | `MeAppointmentTests.LoyaltyCard_ShownInPackagesAndAppointmentLink_OnlyWhileProgramEnabled`; rezervasyon `AppointmentManager.test.tsx`, `randevum.e2e.ts`; müşteri `hesap_test.dart` |
| 13 | Panel | panel `loyalty-settings.test.tsx`, `customer-loyalty.test.tsx`, `checkout.test.tsx`; `ekranlar.e2e.ts` |
| 14 | Mesaj yok | `LoyaltyCompletionTests`, `LoyaltyCardTests` (outbox'a satır düşmez) |

## Açık kalanlar
- `web/salon-panel/e2e/sadakat.e2e.ts` ayrı akış testi yazılmadı: panel akışı birim testlerinde (sahte API) ve ekran testlerinde sınanır; Prism örnek verisi kart ve randevuyu birlikte tutarlı vermez.
- Flutter `integration_test` Paketlerim eklenmedi; golden ve widget testi var.
