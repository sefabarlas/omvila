# Dilim 13: markayı askıya alma tasarım karşılaştırması

Bu kayıt, Dilim 13 ([dilim-13-marka-askiya-alma.md](dilim-13-marka-askiya-alma.md)) ekranlarını tasarımla karşılaştırır ve kabul kriterlerini testlerle eşler. Tasarımlar ürün sahibince 24 Aralık 2026'da onaylandı. Karşılaştırma 25 Aralık 2026'da yapıldı.

- **Komutlar:** `pnpm --filter @omvila/platform-panel e2e`, `pnpm --filter @omvila/salon-panel e2e` (görüntüler `e2e-results/ekranlar/` altında); `cd mobile/isletme && fvm flutter test test/goldens_brand_suspended_test.dart`.
- **Veri:** paneller Prism'e ve `e2e/platform-demo.ts`'e karşı çalışır. Platform panelinin demo markası tasarımda Kuaför Alya, testte Kuaför Defne'dir.

## Ekranlar

| Ekran | Tasarım | Sonuç |
|---|---|---|
| Askıya al penceresi | `platform-paneli/PMarkaDetayAskiyaAl{,Koyu}.png` | **Uyumlu.** Etki cümlesi, bildirim seçimi, iki ayrı metin alanı. |
| Askıdaki marka | `platform-paneli/PMarkaDetayAskida{,Koyu}.png` | **Uyumlu.** Şerit, "süre durdu", "yalnız hatırlatma gider", Marka durumu kartı. 1199 ve 899 px'te de çekildi. |
| Yeniden aç penceresi | `platform-paneli/PMarkaDetayYenidenAc{,Koyu}.png` | **Uyumlu.** Askı süresi, kalan deneme günü, işaretlenecek randevu sayısı. |
| Salon paneli, sahip | `salon-paneli/HesapAskida{,Koyu}.png` | **Uyumlu.** 375 px'te de çekildi. |
| Salon paneli, diğer roller | `salon-paneli/HesapAskidaPersonel{,Koyu}.png` | **Uyumlu.** Not yok, "Yeniden dene". |
| OMVILA İşletme, iki rol | `isletme-uygulamasi/HesapAskida{,Koyu}.png`, `HesapAskidaPersonel{,Koyu}.png` | **Uyumlu.** Açık, koyu ve 1,3× yazıyla. |
| E-postalar | `bildirim-dagitim/EpostaAski.png`, `EpostaAskiKalkti.png` | **Uyumlu;** metin, satırlar ve butonlar aynı. **Sapma:** ortak `EmailBuilder` kullanıldığından yazı tipi sistem yazısıdır, not kutusu sarı ve satırlar zeminsizdir; öbür işletme e-postaları da böyledir. Selamlama işletme adıyladır ("Merhaba, Kuaför Alya için açtığınız…"). |

**Ortak küçük farklar:** platform panelindeki pencereler sayfanın üstüne yakın açılır ve metin alanları birkaç piksel kısadır; ikisi de ortak `Modal` ve `Textarea` bileşenlerinden gelir, bütün pencerelerde aynıdır.

**Ayrı tasarımı olmayanlar** (T-189): uygulamadaki "Verileri dışa aktar" alt sayfası salon panelindeki pencerenin metnini kullanır. Askıda saat değişikliği kapanınca rezervasyon sayfası "Online randevu kapalı. Yeni saat için salonu arayın.", müşteri uygulaması "{salon} şu an online randevu almıyor." yazar; ikisi de var olan desendir (`Durumlar.png`).

## Kabul kriterleri

| # | Kriter | Kapsayan testler |
|---|---|---|
| 1, 2 | Panel kapanır, eksiksiz kapsam | `BrandSuspensionTests` (`Criterion1And2…`, bütün `manage` uçlarını çalışma anında tarar); `hesap-askida.e2e.ts` |
| 3 | Açık uçlar | `BrandSuspensionTests` (`Criterion3…`); panel `suspended.test.tsx`; uygulama `brand_suspended_test.dart` |
| 4 | Kurulumdaki marka | `BrandSuspensionTests` (`Criterion4…`) |
| 5 | Müşteri tarafı | `BrandSuspensionTests` (`Criterion5…`); `AppointmentManager.test.tsx`, `randevum.e2e.ts`; uygulama `randevu_yonetimi_test.dart` |
| 6 | Gelmedi yazılmaz | `BrandSuspensionTests` (`Criterion6…`) |
| 7 | Abonelik durur | `BrandSuspensionTests` (`Criterion7And10…`); `SubscriptionTests` (`PauseAndResume…`) |
| 8 | Yetki ve denetim | `BrandSuspensionTests` (`Criterion8…`); panel `brands.test.tsx`, `marka-askiya-alma.e2e.ts` |
| 9 | İzolasyon | `BrandSuspensionTests` (`Criterion9…`) |
| 10 | Bildirim | `BrandSuspensionTests` (`Criterion7And10…`); `SuspensionEmailTemplatesTests` |
| 11 | Ekranlar | Yukarıdaki tablo; yeni giriş istemeden açılma `hesap-askida.e2e.ts` |

Sistem işleri (seri, bekleme teklifi, personel push'u): `BrandSuspensionTests` (`Jobs_…`).

## Yapılmayanlar
Dilim bu maddeler açıkken ürün sahibince kapatıldı (27 Aralık 2026).

- Ürün sahibi demosu yapılmadı; askıya alma test sunucusunda ve canlıda elle denenmedi, otomatik testlerle doğrulandı.
- OMVILA İşletme'deki "Hesabınız askıda" ekranı telefonlara yeni mağaza sürümüyle gelir.
- E-postalar gerçek bir posta kutusunda (Gmail, Outlook) denenmedi.
- Her istekte marka durumunu okumanın yükü ölçülmedi (dilim belgesi § Riskler; A3 yük testi).
