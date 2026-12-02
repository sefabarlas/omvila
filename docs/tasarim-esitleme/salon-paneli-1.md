# Salon paneli (A): tasarım ↔ uygulama farkları

Kaynak: `design/ekranlar/salon-paneli/<ad>.png` ↔ `web/salon-panel/e2e-results/ekranlar/<ad>.png` (1440×900). Koyu görüntüler açılmadı (açıkta koyuya özgü şüphe yok). Demo verisi farkları (ad, sayı, saat, Prism seçici değerleri) sayılmadı.

## Genel (birçok ekranda ortak; ekran tablolarında yalnız G-numarasıyla anılır, sayımda bir kez)

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| G1 | Üst barda ⌘K genel arama kutusu → yok | bilinçli | T-57 (2) "üst bardaki genel arama ayrı iş"; dilim-02/03/04 karşılaştırma kayıtları |
| G2 | Kenar menüde şube seçici ("Kadıköy") → yok | **karar: tasarıma dön** | `ui-web/panel/Sidebar.tsx` seçiciyi yalnız `branches.length > 1` iken çizer; e2e oturumu tek şubeli. Tek şubede gizlemek hiçbir belgede yazılı değil (T-37 (3) yalnız `select` diyor) · **Karar (1 Ara 2026):** tek şubede de şube adı kenar menüde görünür (seçilemez etiket) · **Düzeltildi (1 Ara 2026):** tek şubede şube adı kenar menüde seçilemez etiket (`ui-web/panel/Sidebar.tsx`) |
| G3 | Menü sayaç rozetleri (Bekleme listesi 4, Değerlendirmeler 2) → yok | bilinçli | T-98 (2), T-99 (1) |
| G4 | Kenar menü kullanıcı satırı → profil menüsü düğmesi (chevrons-up-down) | bilinçli | T-129 |
| G5 | OMVILA logosu: tasarımda ~28 px işaret + 15 px aralıklı yazı → uygulamada 24 px yükseklikte tek görsel; yazı belirgin biçimde küçük | hata | `Sidebar.module.css` `.brand img { height: var(--bosluk-6) }`; tasarım sistemi `.ov-logo-word` 15 px. Kayıt ekranındaki logo da küçük · **Düzeltildi (1 Ara 2026):** logo 28 px amblem ve 15 px aralıklı OMVILA yazısı (`Sidebar.module.css`) |
| G6 | Görüntülerin bir kısmında kenar menü (Bekleme listesi, Kasa, Değerlendirmeler, Paketler) ve ayar alt menüsü (Kapora ve IBAN, Roller ve yetkiler, Abonelik ve fatura, KVKK ve veri) ile izne bağlı üst bar butonları (AyarlarBildirim "Kontör al") eksik | hata (e2e görüntüsü) | Uygulama farkı değil: öğeler izinle gösterilir (`app/menu.ts`, `SettingsLayout.tsx`, `NotificationSettingsPage.tsx` subscription.manage). Ayarlar, AyarlarBildirim, AyarlarIsletme, AyarlarOdeme, AyarlarRezervasyon, AyarlarSube, Hizmetler görüntüleri dar izinli oturumla çekilmiş; aynı sahip oturumuyla yeniden çekilmeli · **Düzeltildi (1 Ara 2026):** Ayarlar, Hizmetler ve Personel görüntüleri tam yetkili sahip oturumuyla çekilir (`e2e/ekranlar.e2e.ts`, `access-demo.ts`) |
| G7 | Boş durum: tasarım ekranlarında 64 px ikon kutusu, ~22 px başlık, ~15 px açıklama (~440 px genişlik) → uygulamada 48 px, 16 px, 13 px (340 px) | hata | `ui-web/panel/EmptyState.module.css` tasarım sistemi bileşenini (`.ov-empty h3` 16 px) izliyor, ekran tasarımları daha büyük. Öncelik ekran tasarımında (kök AGENTS.md §3; T-37 (1) Topbar için aynı ilke). BeklemeListesiBos, DegerlendirmelerBos, KapidaSiraBos, KasaBos · **Düzeltildi (1 Ara 2026):** 64 px ikon kutusu, 22 px başlık, 15 px açıklama, en fazla 440 px (`ui-web/panel/EmptyState.module.css`); panel tasarım sistemi bileşeni henüz 16/13 px |

Notlar (fark sayılmadı):
- Her görüntüde "Deneme süreniz bugün bitiyor." ve "SMS kontörünüz 180'e düştü." şeritleri var: e2e oturumunun durumu; desenler Durumlar.png'de.
- Tam sayfa görüntülerde kenar menü zemini 900 px'te bitiyor (Playwright tam sayfa çekiminde 100vh/sticky davranışı); gerçek kaydırmada sorun olup olmadığı ayrıca denenmeli.
- AyarlarIsletme alanlarında "string", "user@example.com": Prism örnek değeri.

### Ayarlar (Randevu kuralları)
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Bağlam "Kadıköy · işletme sahibi" → "Bütün şubeler için ortak" | bilinçli | T-41 (4) |
| 2 | Havale süresi açılır listesi → "2 saat · Değiştir" bağlantısı | bilinçli | T-79 (4); dilim-04 karşılaştırma |
| — | Menü ve alt menü eksikleri | — | G6 |

### AyarlarAbonelik
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Üst bar "Ödeme yöntemini kaydet" → yok | bilinçli | T-125 (1), T-06 |
| 2 | "Kartla öde" kartı → yok; havale kutusu tam genişlik | bilinçli | T-125 (1) |
| 3 | Havale satırlarına "Kopyala" butonları | bilinçli | T-125 (3) |
| 4 | PERSONEL kartında "[PLAN SINIRI] dahil" alt satırı → yok | bilinçli | T-125 (2) |
| 5 | Deneme şeridi ("Kart ekleyin ya da…") ve havale kutusu altı metni değişti | bilinçli | T-125 (4), T-06 |
| 6 | Faturalar tablosuna "PDF" sütun başlığı eklendi | **karar: tasarıma dön** | Küçük; "Eylem" başlığı deseniyle (T-98 (6)) uyumlu ama kayıt yok · **Karar (1 Ara 2026):** görünen başlık boş, yalnız ekran okuyucu metni · **Düzeltildi (1 Ara 2026):** PDF sütun başlığı görünmez, yalnız ekran okuyucu okur (`DataTable` `hideLabel`, `SubscriptionPage.tsx`) |

### AyarlarBildirim
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Kampanya" şablon satırı → yok | bilinçli | T-70 (2) |
| 2 | Gönderen adı kartında "Adı değiştir" bağlantısı | bilinçli | T-70 (3) |
| 3 | Alt uyarıda kampanya cümlesi yok; "200 kontörün altına" | bilinçli | T-70 (2) |
| 4 | Şablon önizleme metinleri farklı (`{link}` → `{bağlantı}`, cümleler) | bilinçli | Şablonlar GET yanıtından çizilir (T-70 (2)) |
| 5 | Bağlam "Kadıköy · işletme sahibi" → "Bildirimler ve SMS" | **karar: tasarıma dön** | T-41 (4) yalnız Randevu kuralları için; diğer bölümlerde bölüm adı kullanılmış, kayıt yok · **Karar (1 Ara 2026):** bağlam satırı "Şube · rol" biçimi · **Düzeltildi (1 Ara 2026):** bağlam "Kadıköy · işletme sahibi" biçiminde (`NotificationSettingsPage.tsx`) |
| — | Üst bar "Kontör al" görünmüyor | — | Uygulamada var (subscription.manage); G6 |

### AyarlarIsletme
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Marka bölümündeki logo kutusu + "Logo yükle" → yok | bilinçli | T-12 (kullanıcı onayı), T-41 (2) |
| 2 | "Vergi dairesi ve no" tek alan → "Vergi dairesi" + "Vergi numarası"; Unvan tam genişlik | bilinçli | T-41 (3) |

### AyarlarKvkk
Fark yok. (Alt menüde Roller yok: G6.)

### AyarlarOdeme
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | IBAN alanı tam değer → maskeli (`TR29 •••• 6789 01`), alt metin "Kayıtlı IBAN maskeli görünür…" | bilinçli | T-79 (1); dilim-04 karşılaştırma |

### AyarlarRezervasyon
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "QR kod indir" butonu → yok | bilinçli | T-41 (8) (sonraya, T-40) |
| 2 | Açıklamada "WhatsApp durumunuza" → çıkarıldı | bilinçli | T-41 (8); ürün kuralı 3 |
| 3 | "Sayfayı aç" birincil → ikincil + dış bağlantı ikonu | bilinçli | T-41 (8) (ekranda tek birincil eylem) |

### AyarlarRoller
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Üst bar "Değişiklikleri kaydet" → yok | bilinçli | T-127 (1) |
| 2 | Oturum sahibinde "(siz)"; eylem kolonu başlığı "Eylem" | bilinçli | dilim-06 karşılaştırma |

### AyarlarSube
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Saatler düz metin → saat alanları, "Aralık ekle", aralık kaldırma | bilinçli | T-42 (2) |
| 2 | Özel günler alt metni "Resmi tatiller otomatik eklenir…" → "Bayram, tatil veya kısa gün için…" | bilinçli | T-42 (4), S-25 |
| 3 | Özel gün satırında "· Tek gün" ve silme ikonu | bilinçli | T-42 (3) |
| 4 | "Şubeler arası geçiş süresi" satırı → yok | bilinçli | T-42 (6) (yalnız 2+ şubede), T-13 |
| 5 | Randevu saat aralığına "Marka ayarı" seçeneği | bilinçli | T-42 (5) |
| 6 | Tek aralıklı günlerde (Çarşamba–Cumartesi) × yok | hata | Tasarımda her aralıkta × · **Düzeltildi (2 Ara 2026):** her aralıkta ×; tek aralığı kaldırmak günü kapatır (`settings/hours.ts` `removeInterval`, `WeeklyHoursCard.tsx`) |

### BeklemeListesi
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Tercih metni ("Hafta içi, 15:00 sonrası") → sözleşme alanlarından ("… · öğleden sonra veya akşam") | bilinçli | T-98 (5) |
| 2 | Eylem kolonuna "Eylem" başlığı | bilinçli | T-98 (6) |
| — | Menü rozeti yok | — | G3 |

### BeklemeListesiBos
Yalnız genel fark: G7 (boş durum ölçüsü).

### BildirimPaneli
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Panel Genel bakış yerine Takvim sayfasında açık | bilinçli | dilim-03 karşılaştırma ("Takvim sayfasında açılır") |
| — | "Yeni değerlendirme" satırı yok | — | Fark değil: Prism örneği üç kayıt; `staff.review_received` ikonu `NotificationPanel.tsx`'te var |

### Degerlendirmeler
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Yanıtlanmış kart ("Yanıtınız · …" bloğu) varsayılan filtrede görünmüyor | bilinçli | T-99 (1); dilim-05 karşılaştırma |
| 2 | Boş yanıt alanında "Yanıtla" pasif (tasarımda etkin birincil) | **karar: uygulama kalır** | Küçük; boş gönderimi engelliyor, kayıt yok · **Karar (1 Ara 2026):** boş yanıtta "Yanıtla" pasif |

### DegerlendirmelerBos
Yalnız genel fark: G7 (başlık küçük, ipucu kutularıyla arası daha açık).

### GenelBakis
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Üst bar "Randevu ekle" → yok (sayfada birincil eylem yok) | hata | Belgelenmiş eksik, gerekçe yalnız kapsam: dilim-03 kaydı, T-125 (9) "henüz yok, eklenmedi". Panel kuralı "her sayfada üst barda tek primary eylem" · **Düzeltildi (1 Ara 2026):** üst barda "Randevu ekle" birincil eylemi (`OverviewPage.tsx`) |
| 2 | Ciro bentosunda "hedefin %72'si" → yok | bilinçli | T-122 (4), T-116 |
| 3 | "Dikkat isteyenler"de "… gelmedi olarak işaretlendi · Geldiyse geri al" satırı → yok | hata | Tasarımda var, uç (`manageUndoNoShow`) hazır; `overview/AttentionCard.tsx` yorumu "Gelmedi satırı kendi diliminde eklenir" ama hiçbir dilimde yapılmamış · **Düzeltildi (1 Ara 2026):** bugün gelmeyenler satırı ve "Geldiyse geri al" (`manageGetOverview` `noShows`, `overview/AttentionCard.tsx`) |
| 4 | Gün akışı günün bütün randevularını listeler (tasarımda şimdiden sonrası) | bilinçli | dilim-03 karşılaştırma |
| 5 | Selamlama "Günaydın" → saate göre "İyi günler" | bilinçli | dilim-06 karşılaştırma (GenelBakisGecikti) |
| 6 | Tarih "Salı, 25 Kasım" → "Çarşamba, 25 Kasım" | bilinçli | dilim-03 karşılaştırma (uygulama doğru) |

### GenelBakisGecikti
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Şerit butonu "Kartı güncelle" → "Havale ile öde"; metin "Kartınızdan… çekilemedi" → "5 gün içinde havale ile ödemezseniz…" | bilinçli | T-125 (7), T-06 |
| — | "Randevu ekle" yok, gelmedi satırı yok, "hedefin %72'si" yok, gün akışı tam gün | — | GenelBakis #1–#4 ile aynı |

### HaftaTakvim
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Araç çubuğunda "Kapıda sıra" geçişi | bilinçli | T-98 (1) |
| 2 | "Bu hafta" yanında önceki/sonraki okları (hafta tasarımında yok) | **karar: uygulama kalır** | Gün görünümü tasarımında oklar var; tutarlılık için eklenmiş olabilir, kayıt yok · **Karar (1 Ara 2026):** hafta okları kalır; tasarıma eklenir |

### Hizmetler
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Görüntü dolu hâli göstermiyor: bağlam "1 hizmet · 1 kategori" derken kategori "Saç 0" ve "Bu kategoride hizmet yok"; tablo, "Fiyatlar Kadıköy şubesi için" şeridi ve alt not karşılaştırılamadı | hata (e2e görüntüsü) | Prism örneğinde hizmetin kategorisi listedeki kategoriyle eşleşmiyor; dolu veriyle yeniden çekilmeli. Ayrıca G6 · **Düzeltildi (1 Ara 2026):** görüntü tasarımdaki kategori ve hizmetlerle dolu çekilir (`e2e/services-demo.ts`) |

### KapidaSira
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Eylem kolonuna "Eylem" başlığı | bilinçli | T-98 (6) ile aynı desen |

### KapidaSiraBos
Yalnız genel fark: G7.

### Kasa
Fark yok.

### KasaBos
Yalnız genel fark: G7.

### Kayit
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | İlk alan "Adınız soyadınız" eklendi | bilinçli | T-130; web/salon-panel/AGENTS.md "Kayıt formu" |
| 2 | Sol paneldeki dekoratif şekillerin tonu farklı (mercan daha koyu, bej daha açık, nane yerine koyu petrol); logo küçük | **karar: tasarıma dön** | Küçük görsel fark; token seçimi kayıtlı değil. Logo: G5 · **Karar (1 Ara 2026):** kayıt ekranı dekor şekilleri tasarımdaki ton · **Düzeltildi (2 Ara 2026):** kum kare `left: 8.6%` (panel kenarından ~54 px, kesik değil), mercan kare tasarımdaki yer ve boyda, slogan başlığı 52 px, alt metni 16/24 px ve `max-width: 380px` ("Salonunuzun"dan sonra kırılır); `dekor-vurgu` → `mercan-500`, `dekor-nane` → `petrol-300` (yarı saydam; mercanla kesişimi tasarımdaki bej); logo 36 px amblem (görünen kare 32 px) + 16 px "OMVILA" kelime markası (`packages/ui-web/src/panel/AuthLayout.tsx`, `AuthLayout.module.css`, `packages/design-tokens/src/tokens.panel.json`) |

### Main (Takvim gün)
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Araç çubuğunda "Kapıda sıra" geçişi | bilinçli | T-98 (1) |
| 2 | Bağlamda yıl yok ("Salı, 25 Kasım 2026" → "Çarşamba, 25 Kasım") | **karar: tasarıma dön** | Küçük; diğer ekran tasarımlarında yıl yok · **Karar (1 Ara 2026):** takvim bağlamında yıl yazılır · **Düzeltildi (1 Ara 2026):** gün görünümü bağlamı yıllı ("Çarşamba, 25 Kasım 2026"; `calendar-view.ts`) |
| 3 | "Bugün" bentosu "16 randevu · 6'sı tamamlandı" → "15 randevu · 4 tamamlandı" | **karar: uygulama kalır** | Sayıya ek getirmeme yaklaşımı (T-70 (2)'deki gibi) olabilir; bu metin için kayıt yok · **Karar (1 Ara 2026):** "4 tamamlandı" kalır |

### MusteriBirlestir
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Birleşecek kayıt" başlığında "Değiştir" (kayıt pencerede aranır) | bilinçli | T-99 (3); dilim-05 karşılaştırma |
| 2 | Arkadaki müşteri kartı üst barında "SMS gönder" → "Paket sat" | **karar: yeni çözüm** | MusteriKarti karşılaştırmasında ele alınmalı · **Karar (1 Ara 2026):** müşteri kartında "Paket sat" + "SMS gönder" ikisi; elle SMS ucu yok, önce sözleşme (ayrı iş) |

## Özet
- Ekran: 25. Farksız: 2 (AyarlarKvkk, Kasa). Yalnız genel farkı olan: 4 (BeklemeListesiBos, DegerlendirmelerBos, KapidaSiraBos, KasaBos; G7).
- Toplam (genel maddeler bir kez sayıldı): **bilinçli 41**, **hata 6**, **belirsiz 9**.
- Hatalar: G5 logo küçük; G6 e2e görüntüleri dar izinli oturumla çekilmiş (menü ve alt menü eksik görünüyor); G7 boş durum bileşeni ekran tasarımından küçük; GenelBakis "Randevu ekle" yok; GenelBakis gelmedi satırı ("Geldiyse geri al") yok; Hizmetler görüntüsü dolu hâli göstermiyor (Prism verisi).
- Belirsizler: tek şubede şube seçicinin gizlenmesi (G2); Abonelik "PDF" sütun başlığı; Bildirimler bağlam metni; pasif "Yanıtla"; hafta görünümü okları; Kayıt şekil tonları; Main bağlamında yıl; "4 tamamlandı" biçimi; müşteri kartı "Paket sat".
