# web/platform-panel/: Platform paneli ajan kuralları

OMVILA iç ekibinin paneli: markalar, onay kuyrukları (havale bildirimi eşleştirme, SMS gönderen adı, işletmeyi kapatma talebi), abonelikler, denetim kaydı, planlar ve fiyat, uygulama sürümleri. Önce kök [AGENTS.md](../../AGENTS.md)'yi okuyun.

Ekranlar: `design/ekranlar/platform-paneli/`. Yığın, yapı ve stil kuralları salon paneliyle aynıdır ([web/salon-panel/AGENTS.md](../salon-panel/AGENTS.md)). Aynı `@omvila/ui-web` bileşenleri kullanılır.

## Özel kurallar
- API yüzeyi `/api/v1/admin` (jeton `aud=admin`). Uçlar Dilim 6'da sözleşmeye eklenir ([contracts/yol-haritasi.md](../../contracts/yol-haritasi.md)).
- **Roller:** PlatformAdmin, PlatformSupport, PlatformFinance. Matris: [roller-yetkiler.md § Platform rolleri](../../docs/alan/roller-yetkiler.md#platform-rolleri-iç-ekip). Destek rolünde kontör, plan ve durum butonları pasif ve nedeni yazar ("yönetici yetkisi ister").
- **Gizlilik:** müşteri telefonları her zaman maskeli. Marka detayını açmak denetim kaydına yazılır; ekranda bunu belirten not durur ("Bu görüntüleme denetim kaydına yazıldı").
- **Değiştirme sınırı:** platform paneli marka verisini (randevu, müşteri, hizmet) değiştirmez. Yalnız plan, kontör, marka durumu, eşleştirme ve onay işlemleri yapılır.
- **Havale eşleştirme:** bildirim ↔ banka hareketi seçimi, "Seçili hareketle eşleştir" / "Bulunamadı, markaya yaz". Tutar ve açıklama kodu uyuşmazsa uyarı şeridi gösterilir.
- Yer tutucular (`[AYLIK FİYAT]`, `[FİYAT]`, `[PLAN SINIRI]`) veriden gelir; kodda yazılmaz.

## Komutlar
```bash
pnpm --filter @omvila/platform-panel dev    # http://localhost:5174
pnpm --filter @omvila/platform-panel test
pnpm --filter @omvila/platform-panel lint
pnpm --filter @omvila/platform-panel e2e    # Playwright, Prism mock'a karşı (ekran görüntüleri e2e-results/ekranlar)
```

## Yapı notları (T-123)
- Oturum: erişim jetonu bellekte (`src/app/auth.ts`); yenileme jetonu HttpOnly oturum çerezinde (`omvila_admin_rt`), betik görmez. İstekler `credentials: 'include'` ve `X-Requested-With` ile (salon paneliyle aynı desen; A3 bulgu 16).
- İzin kancası: `useSession().can('platform.credits.grant')` (`AdminPermission`). İzinsiz eylem butonu kilitli ve pasif; ipucu "Yönetici yetkisi ister".
- Menü: `src/app/menu.ts`; öğe izinle süzülür, rota aynı izni `shared/RequirePermission` ile denetler (adres elle yazılsa da yetki sayfası).
- Kilitli eylem butonu: `shared/PermissionButton` (ipucu sağa hizalı; Yönetici + Finans izinlerinde `adminOrFinanceHint`).
- Karar uçları (eşleştir, bulunamadı, reddet, SMS adı, kapatma talebi) If-Match ile; 412 ve 409 metinleri `features/approvals/decision-error.ts`. Sonuçlanan kayıt ekrandan kalktığından `mutateAsync` kullanılır.
- Denetim kaydı satır metinleri (işlem adı, ayrıntı, kim) `features/audit/labels.ts`; marka detayı sekmesi de kullanır.
- Testte PP2 uçları `src/test/fake-platform.ts`; e2e tasarım verisi `e2e/approvals-demo.ts` (tarayıcı saati ekran anına sabit).
- e2e: `giris` (giriş, marka detayı), `eslestirme` (KK2), `karar-ve-yetki` (KK3 "Bulunamadı, markaya yaz", KK4 kilitli butonlar ve kontör ekleme), `ekranlar` (görüntüler; ProfilMenu dahil). Eşleme: [dilim-06-tasarim-karsilastirma.md](../../docs/dilimler/dilim-06-tasarim-karsilastirma.md).
- Marka takibi (Dilim 12, T-185): Özet'te Kurulum ve Zaman çizelgesi kartları (`features/brands/BrandProgressCards.tsx`), Etkinlik sekmesi (`BrandActivityTab.tsx`, `adminListBrandSessions`), Kullanım sekmesi (`BrandUsageTab.tsx`, `adminGetBrandUsage`). Dikkat işaretlerinin adı, tonu ve cümlesi `features/brands/attention.ts`'te; şerit bütün sekmelerde, rozetler Markalar'da (`BrandAttention.tsx`). Kural ve eşik sunucudadır. e2e: `marka-takibi`. Eşleme: [dilim-12-tasarim-karsilastirma.md](../../docs/dilimler/dilim-12-tasarim-karsilastirma.md).
- Markayı askıya alma (Dilim 13, T-189): Özet'te "Marka durumu" kartı (`features/brands/BrandStatusCard.tsx`), pencereler `ChangeStatusModal.tsx`, cümleler `suspension.ts`. Durum isteği If-Match ile; 412 ve `invalid_state_transition` "Kayıt çakışması" + Yenile. Şerit bütün sekmelerde. e2e: `marka-askiya-alma`.
- Uygulama sürümleri (T-183, `features/app-versions/`, `/surumler`): görme `platform.app-versions.view` (bütün roller), düzenleme `platform.app-versions.manage` (yalnız Yönetici). En düşük sürüm yükselirken etki uyarısı (`adminGetAppVersionImpact`) ve mağaza onayı; onaysız Kaydet pasif. Test uçları `src/test/fake-app-versions.ts`.
- Giriş bileşenleri (`AuthLayout`, `CodeStep`) ve filtre çipleri salon paneliyle ortak (`@omvila/ui-web/panel`).
