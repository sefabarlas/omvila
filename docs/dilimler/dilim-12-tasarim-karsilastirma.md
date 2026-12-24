# Dilim 12: marka takibi tasarım karşılaştırması

Bu kayıt, Dilim 12 ([dilim-12-marka-takibi.md](dilim-12-marka-takibi.md)) ekranlarını tasarımla karşılaştırır ve kabul kriterlerini testlerle eşler. Tasarım ürün sahibince 24 Aralık 2026'da onaylandı. Yöntem önceki dilimlerdeki gibidir ([dilim-11-tasarim-karsilastirma.md](dilim-11-tasarim-karsilastirma.md)): görüntüler Playwright ile alınır ve `design/ekranlar/platform-paneli/` altındaki görüntüyle yan yana gözle karşılaştırılır. Otomatik piksel karşılaştırması yok.

- **Komut:** `pnpm --filter @omvila/platform-panel e2e` görüntüleri `web/platform-panel/e2e-results/ekranlar/` altına yazar.
- **Ekran listesi** (`e2e/ekranlar.e2e.ts`): PMarkaDetayKurulum, PMarkaDetayEtkinlik, PMarkaDetayEtkinlikBos, PMarkaDetayKullanim, PMarkaDetayKullanimBos, PMarkalar, PMarkalarDikkat; açık ve koyu. Boş hâller ve PMarkalar dışındakiler 1199 ve 899 px genişlikte de çekilir.
- **Veri:** `e2e/platform-demo.ts`; kullanım sayıları sözleşme örneğindendir.

## Ekranlar

| Ekran | Tasarım | Sonuç |
|---|---|---|
| Özet, kurulumu bitmemiş marka | `PMarkaDetayKurulum{,Koyu}.png` | **Uyumlu.** "Kurulum takıldı" şeridi, Kurulum kartı (1/5 tamam), Zaman çizelgesi, Marka bilgileri'nde Son giriş. |
| Etkinlik | `PMarkaDetayEtkinlik{,Koyu}.png` | **Uyumlu.** Girişler ve cihazlar. **Sapma:** toplam giriş sayısı, bütün sayfalar yüklenince yazar (sözleşmede toplam yok). |
| Etkinlik, boş | `PMarkaDetayEtkinlikBos{,Koyu}.png` | **Uyumlu.** İki satırlı şerit, "Son 30 günde giriş yok". Demo markası tasarımda Berber Kaan, testte Kuaför Defne'dir. |
| Kullanım | `PMarkaDetayKullanim{,Koyu}.png` | **Uyumlu.** Şerit, sekiz hafta, iletilemeyen mesajlar, yedi özellik, denetim notu. |
| Kullanım, boş | `PMarkaDetayKullanimBos{,Koyu}.png` | **Uyumlu.** "Henüz randevu yok" yalnız hiç randevu almamış markada görünür; daha önce randevu almış marka sıfırlı haftaları görür. |
| Markalar | `PMarkalar{,Koyu}.png` | **Uyumlu.** "Dikkat" sütunu; işareti olmayan markada "—". |
| Markalar, Dikkat isteyen | `PMarkalarDikkat{,Koyu}.png` | **Uyumlu.** Dört marka, ada göre. |

**Ortak küçük farklar:**
- Boş hâl ikonu ve başlığı tasarımdan büyüktür: ortak `EmptyState` bileşeninin ölçüsüdür, bütün panellerde aynıdır.
- Süzgeç çipleri, kenar menü ve not kutusunda birkaç piksel boşluk farkı var; bunlar da ortak bileşenlerden gelir.
- Nail Studio Moda listede "Tırnak" yazar (demo verisindeki işletme türü), tasarımda "Güzellik".

**Tasarımda örneği olmayan metinler:** "Mesaj iletilemiyor" rozeti ve cümlesi, "Deneme bitiyor" cümlesi, 30 günden kısa "Giriş yok" cümlesi, kapora ve sadakat kartı açık ama kullanılmıyorken "Kapora kaydı yok" ve "Damga yok" (T-185, varsayım 14).

## Kabul kriterleri

| # | Kriter | Kapsayan testler |
|---|---|---|
| 1 | Kurulum | `AdminPlatformTests` (`D12Criterion1…`); panel `brands.test.tsx` |
| 2 | Oturumlar | `AdminPlatformTests` (`D12Criterion2…`); panel `brands.test.tsx` (Etkinlik) |
| 3 | Zaman çizelgesi | `AdminPlatformTests` (`D12Criterion3…`); panel `brands.test.tsx` |
| 4 | Haftalık kullanım | `AdminPlatformTests` (`D12Criterion4…`); panel `brands.test.tsx` (Kullanım) |
| 5 | Özellikler | `AdminPlatformTests` (`D12Criterion5…`); panel `brands.test.tsx` (Kullanım) |
| 6 | İletilemeyen mesajlar | `AdminPlatformTests` (`D12Criterion6…`), `UndeliveredReasonTests`; panel `brands.test.tsx` (Kullanım) |
| 7 | Dikkat işaretleri | `AdminBrandAttentionRulesTests`, `AdminPlatformTests` (`D12Criterion7…`); panel `attention.test.ts`, `brands.test.tsx` |
| 8 | Süzgeç | `AdminPlatformTests` (`D12Criterion8…`); panel `brands.test.tsx`, `overview.test.tsx`; `marka-takibi.e2e.ts` |
| 9 | Yetki, izolasyon, denetim | `AdminPlatformTests` (`D12Criterion9…`). 403 hâli sınanamadı: bütün platform rolleri `platform.brands.view` taşır. Salon jetonu 401, olmayan marka 404 alır. |
| 10 | Panel | `ekranlar.e2e.ts`, `marka-takibi.e2e.ts` ve yukarıdaki karşılaştırma |
