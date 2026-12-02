# Platform paneli: tasarım ↔ uygulama görsel farkları

Kaynak: `design/ekranlar/platform-paneli/*.png` ↔ `web/platform-panel/e2e-results/ekranlar/*.png` (1440×900). Demo verisi farkları (marka adları, tarih, sayılar, saatler) fark sayılmadı. Koyu görüntüler açılmadı: açık temadaki farkların hepsi bileşen/metin düzeyinde, temaya özgü şüphe yok.

### Ortak (bütün ekranlarda; aşağıda yinelenmez)

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| O1 | Üst bar araması "Marka, telefon veya kayıt ara" → "Marka, telefon veya bağlantı ara" | bilinçli | dilim-06-tasarim-karsilastirma.md § Platform paneli "Ortak farklar" (T-123 (4)) |
| O2 | Sayfa üstündeki "Dışa aktar" (Markalar, Abonelikler) yok | bilinçli | T-123 (4), T-126 (6): sözleşmede uç yok |
| O3 | Tablolarda son sütuna "Aç" başlığı eklendi (tasarımda boş) | bilinçli | dilim-06-tasarim-karsilastirma.md "Ortak farklar" (T-xx yok; erişilebilirlik) |
| O4 | Kullanıcı satırında profil menüsü oku (chevrons-up-down); avatar zemini ada göre renkli | bilinçli | T-129; dilim-06 "Ortak farklar" |
| O5 | Zil: tasarımda beyaz, çerçeveli kare buton → uygulamada çerçevesiz ikon | **karar: tasarıma dön** | Ortak `@omvila/ui-web` Topbar; salon paneli tasarımında da çerçeveli (ör. salon-paneli/AyarlarAbonelik). Belgede kayıt yok · **Karar (1 Ara 2026):** zil çerçeveli kare buton (ortak Topbar) · **Düzeltildi (1 Ara 2026):** zil çerçeveli ikincil buton (ortak `Topbar`, #199) |
| O6 | Kenar menü: OMVILA logosu ve yazısı belirgin küçük; menü öğe yazısı ve satır aralığı daha küçük, öğeler daha yukarıda | **karar: tasarıma dön** | Ortak Sidebar bileşeni; T-37'de ölçü kararı yok. Tasarım sistemine karşı ölçülmeli · **Karar (1 Ara 2026):** logo tasarım boyutuna büyür (ortak Sidebar) · **Düzeltildi (1 Ara 2026):** logo 28 px amblem (ortak `Sidebar`, #199) |
| O7 | Üst bar ve içerik daha sıkı: başlık bloğu ~10 px yukarıda, içerik ile bento arası daha dar; içerik sağ/sol kenara daha yakın (276 → 272 px, sağda 1412 → 1416) | **karar: tasarıma dön** | Küçük ölçü farkı; T-37 (1) Topbar ekranları izler diyor · **Karar (1 Ara 2026):** kabuk boşlukları tasarım ölçüsüne · **Düzeltildi (1 Ara 2026):** 28 px yan boşluk ve başlık bloğu (`shared/Page.module.css`, #201) |
| O8 | Süzgeç çipleri: tasarımda kalın (semibold) yazı → uygulamada normal ağırlık | **karar: tasarıma dön** | Ortak `FilterChips` (`@omvila/ui-web/panel`, T-123 (2)); salon paneli tasarımıyla kıyaslanmalı · **Karar (1 Ara 2026):** süzgeç çipi semibold · **Düzeltildi (1 Ara 2026):** süzgeç çipleri 700 (`ui-web/panel/FilterChips.module.css`) |
| O9 | "Aktif", "Bankada eşleşen hareket var", "Kod tutuyor" rozetleri: tasarımda petrol/teal metin → uygulamada yeşil (`basari` tonu) | **karar: tasarıma dön** | `brands/labels.ts` `Active: 'basari'`; tasarım bu rozetlerde marka tonunu kullanıyor gibi. Tasarım sistemindeki rozet tonu ile karar verilmeli · **Karar (1 Ara 2026):** rozetler petrol/marka tonu · **Düzeltildi (1 Ara 2026):** Aktif, Kod tutuyor, Bankada eşleşen rozetleri `tone="marka"` (#201) |
| O10 | Tablo/liste marka adları: tasarımda kalın (semibold) → uygulamada orta ağırlık (Abonelikler, Markalar, Genel bakış) | **karar: tasarıma dön** | Görsel ağırlık farkı; belgede kayıt yok · **Karar (1 Ara 2026):** tablo marka adları semibold · **Düzeltildi (1 Ara 2026):** marka adları 700 (`BrandCell`, #201) |

### Main (Genel bakış)

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Dikkat isteyen markalar"da ilk marka adı altı çizili bağlantı (hover durumu) → düz | bilinçli | Tasarım hover anını çizmiş; dilim-06 PMarkalar notu "marka adı bağlantı altı çizgisiz" |
| 2 | Bento başlık satırı ve iki kart arası boşluklar daha sıkı | **karar: tasarıma dön** | O7 ile aynı kök · **Karar (1 Ara 2026):** bento boşlukları tasarım ölçüsüne · **Düzeltildi (1 Ara 2026):** başlık bloğu altı 20 px, bento ile kartlar arası 16 px (`shared/Page.module.css`) |
| 3 | "Dikkat isteyen markalar" satırlarında avatar kart kenarından 16 px (tasarımda 12 px, tablo hücreleri gibi) | hata | Görüntüden ölçüldü · **Düzeltildi (2 Ara 2026):** satır sol iç boşluğu 12 px, sağ 16 px (`Overview.module.css` `.row`) |

### PAbonelikler

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Dışa aktar" butonu yok | bilinçli | T-126 (6) |
| 2 | Ödeme gecikti kartı "7 günlük hatırlatma süresinde" → "hatırlatma süresinde"; dipnotta "Ödeme gecikti (7 gün)" → "Ödeme gecikti" | bilinçli | T-126 (6); kök AGENTS "sabit değer yok" |
| 3 | Salt okunur satırı "Kart eklenince açılır" → "Ödeme gelince açılır" | bilinçli | T-06 (kart çekimi yok); dilim-06 PAbonelikler notu |
| 4 | Son sütun "Aç" başlığı | bilinçli | O3 |

### PDenetim

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | İlk çip "Son 24 saat" → "Tümü"; zaman aralığı ayrı açılır seçim ("Son 24 saat") olarak aramanın soluna eklendi | bilinçli | T-126 (5) |
| 2 | "Dışa aktar" Destek rolünde kilitli (kilit ikonlu, pasif) | bilinçli | T-126 (5); platform-panel AGENTS "Destek rolünde … pasif" |
| 3 | Dipnot "Kayıtlar 2 yıl saklanır" → "Kayıtlar saklama süresi boyunca tutulur" | bilinçli | T-126 (5) |
| 4 | Ayrıntı metinleri daha kısa: "Ödeme gecikmesi 7 günü aştı" → "Ödeme gecikti → Salt okunur"; "1 müşteri kaydı anonimleştirildi" → "1 kayıt" | **karar: yeni çözüm** | `features/audit/labels.ts` üretiyor; ilki sabit gün yazmamak için anlaşılır (sureler-ve-ayarlar), ikincisi tasarımdan daha az bilgi veriyor. KVKK satırı için "1 müşteri kaydı anonimleştirildi" kalıbı ürün sahibine sorulmalı · **Karar (1 Ara 2026):** "Ödeme gecikti → Salt okunur" kalır (sabit gün yok); KVKK satırı tasarımdaki gibi "1 müşteri kaydı anonimleştirildi" olur (kod) |
| 5 | Tasarımda dünkü satırlar "Dün 23:40" biçiminde; görüntüde hepsi bugün | bilinçli (veri) | Demo verisi aynı gün; görünür fark değil. "Dün" biçimi ayrıca e2e verisiyle doğrulanabilir |

### PMarkaDetay

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Bento "%61'i online" → "Online oranı %61" | bilinçli | T-123 (7) |
| 2 | Abonelik ödemesi alt satırı "Kasım bildirildi" → "18 Kasım bildirildi" | **karar: uygulama kalır** | Belgede kayıt yok; daha bilgili ama tasarım metninden farklı · **Karar (1 Ara 2026):** "18 Kasım bildirildi" kalır |
| 3 | Kontör hareketleri: "Hatırlatma SMS'leri (günlük)", "Onay ve hatırlatma" → ikisi de "SMS gönderimi (günlük)" | bilinçli | T-123 (7) (sözleşme ayrım vermiyor) |
| 4 | SMS gönderen adı "OMVILA (varsayılan) · KUAFORDEFNE başvurusu yok" → "OMVILA (varsayılan) · başvuru yok" | bilinçli | dilim-06 PMarkaDetay notu ("sözleşmedeki alanlardan") |
| 5 | Denetim notu "Destek rolü görüntüler; …" → "Rolünüz görüntüler; …" | bilinçli | dilim-06 PMarkalar notu (rol adından bağımsız); T-123 (5) |
| 6 | Marka bilgileri satırları daha yüksek (kart ~40 px uzun); Kontör hareketleri başlık satırı ile tablo arasında ayrı zemin bandı | **karar: tasarıma dön** | Ölçü farkı; ortak liste/tablo bileşeni · **Karar (1 Ara 2026):** marka bilgileri satır yüksekliği tasarıma · **Düzeltildi (1 Ara 2026):** bilgi satırı 41 px (`Brands.module.css` `.fact`); kenarsız kartta tablo ayrı bant olmadan (`Card.module.css` `.flush`) |
| 7 | Kontör hareketleri tablosunun alt köşeleri köşeli (tasarımda kartın yuvarlak köşesi) | hata | `.flush` altındaki tablo köşesi sıfırlanıyordu · **Düzeltildi (2 Ara 2026):** kenarsız kartın son öğesi alt köşelerde `--kose-xl` (`Card.module.css`); PPlanlar "Kontör paketleri" de |

### PMarkalar

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Dışa aktar" yok | bilinçli | T-123 (4) |
| 2 | Dipnot "Destek rolü markaları görüntüler… Her açılış denetim kaydına yazılır." → "Rolünüz markaları görüntüler… Her marka açılışı denetim kaydına yazılır." | bilinçli | dilim-06 PMarkalar notu |
| 3 | Ödeme gecikti markasında "Bu ay randevu" tasarımda "—", uygulamada "0" (Genel bakış'ta aynı marka "—") | **karar: yeni çözüm** | Veri olabilir; ama iki ekranda aynı marka için biri "—" biri "0". Boş/sıfır gösterim kuralı netleşmeli · **Karar (1 Ara 2026):** gerçek sıfır "0", veri yoksa "—"; iki ekran tutarlı; tasarım buna göre |
| 4 | Marka adı altı çizili bağlantı (hover) → düz | bilinçli | dilim-06 PMarkalar notu |

### POnay

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Havale sekmesinde SMS gönderen adı satırı (Nail Studio Moda) yok; SMS sekmesine taşındı | bilinçli | T-126 (1) |
| 2 | Kart genişliği: tasarımda kartlar ve sekme çizgisi ~1044 px'te biter (sağda boşluk) → uygulamada tam genişlik | **karar: tasarıma dön** | Belgede kayıt yok; tasarım okunabilir satır genişliği istemiş olabilir · **Karar (1 Ara 2026):** onay kartı genişliği ~1044 px ile sınırlı · **Düzeltildi (1 Ara 2026):** sekmeler, kartlar ve not en fazla 1044 px (`Approvals.module.css` `.queue`) |
| 3 | 1. satır (kod tutan): tasarımda yalnız birincil "İncele" → uygulamada ikincil "İncele" + birincil "Eşleştir" | bilinçli | T-126 (2) |
| 4 | 2. satır (Spa Moda): "Banka hareketlerinde ara" + "Eşleştir" → "İncele" + "Eşleştir"; ayrıca "Bankada eşleşen hareket var" rozeti eklendi | bilinçli | T-126 (2) |
| 5 | 3. satır (Kontrol edin): "Banka hareketlerinde ara" + "Eşleştir" → "Banka hareketlerinde ara" + birincil "İncele" (listeden eşleştirme yok) | bilinçli | T-126 (2) |
| 6 | 3. satır metni "Açıklama kodu yazılmamış · gönderen …" → "Açıklama ABN-BK-1125 · 1.000 ₺ · gönderen …"; altındaki şerit yine "açıklama kodu yok" diyor (satır kodu gösterirken şerit "kod yok" diyor) | **karar: yeni çözüm** | Satır bildirimin kodunu, şerit banka hareketini anlatıyor; yan yana çelişkili okunuyor. Metin ürün sahibine sorulmalı · **Karar (1 Ara 2026):** şerit metni kimi anlattığını söyler ("Banka hareketinde açıklama kodu yok"); tasarım ve kod birlikte güncellenir · **Düzeltildi (1 Ara 2026):** `checkReason` öznesini yazar: kuyrukta "banka hareketinde açıklama kodu yok; …" (POnay), detayda "seçili harekette açıklama kodu yok; tutar ve gönderen adını karşılaştırın." (POnayDetayKontrol) |
| 7 | 1. satırda tutar ("[AYLIK FİYAT]") yok, yerine "tutar ve açıklama tutuyor" | bilinçli | Yer tutucu veriden (platform-panel AGENTS; S-14 fiyat yok) |
| 8 | Satır sonlarına "N gündür bekliyor" eklendi | bilinçli | T-126 (3); dilim-06 POnay notu |
| 9 | Üst bağlam "4 bekleyen" iken menü ve zil rozeti 7 | bilinçli (görüntü) | dilim-06 POnayBos notu: sayaç Prism oturum örneğinden |

### POnayBos

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Bekleyen onay yok" başlığı ve ikon kutusu daha küçük; açıklama metni daha dar sütunda üç satıra kırılıyor | bilinçli | T-131 (12): `EmptyState` ölçüsü tasarım sistemi bileşenindeki gibi bırakıldı |
| 2 | Menüde ve zilde 7 rozeti (tasarımda yok) | bilinçli (görüntü) | dilim-06 POnayBos notu (Prism oturum örneği) |
| 3 | Boş kartta ikon ve buton kart kenarından 48 px (tasarımda 56 px) | hata | `.emptyCard` tanımsız `--bosluk-10` kullanıyordu (dolgu düşüyordu) · **Düzeltildi (2 Ara 2026):** `padding: var(--bosluk-2) var(--bosluk-5)` (EmptyState'in 48 px'iyle 56 px; `Approvals.module.css`) |

### POnayDetay

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Karar kartına ikincil "Reddet" eklendi | bilinçli | T-126 (2) |
| 2 | Uyuşmayan adaylarda "Kontrol edin" rozeti | bilinçli | KK3; dilim-06 POnayDetay notu |
| 3 | Sütun oranı: tasarımda sol ~%45 / sağ ~%55 → uygulamada eşit iki sütun | **karar: tasarıma dön** | Belgede kayıt yok; sağ sütundaki aday satırları tasarımda daha geniş · **Karar (1 Ara 2026):** onay detayında sağ sütun geniş (~%45/%55) · **Düzeltildi (1 Ara 2026):** sütunlar 5fr/6fr (`Approvals.module.css` `.detail`) |
| 4 | Karar kartının altında fazladan boşluk (kart ~50 px uzun) | **karar: tasarıma dön** | Küçük ölçü farkı · **Karar (1 Ara 2026):** karar kartı boşluğu tasarıma · **Düzeltildi (2 Ara 2026):** aday satırı 68 → 62 px (10 px iç boşluk, ad 20 ve açıklama 18 px satır; `Approvals.module.css` `.candidate`); Dekont, havaleler ve Karar kartlarının alt boşluğu 24 → 18 px (`.snug`, `PaymentNoticePage.tsx`) |
| 5 | Yer tutucular ("[AYLIK FİYAT]", "[FİYAT]") yerine tutar | bilinçli | dilim-06 POnayDetay notu; platform-panel AGENTS |

### PPlanlar

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "[AYLIK FİYAT]" → "Fiyat belirlenmedi" (küçük yazı); "[FİYAT]", "[DENEME KONTÖRÜ]" → "Belirlenmedi"; "[PLAN SINIRI]" → "Sınırsız" | bilinçli | T-126 (7); S-14 |
| 2 | Kontör paketleri kartına kilitli "Paketleri düzenle" eklendi | bilinçli | T-126 (7) |
| 3 | Plan adı (Tekil/Salon/Salon Plus) daha küçük yazı; özellik satırları daha sık | **karar: tasarıma dön** | Ölçü farkı; belgede kayıt yok · **Karar (1 Ara 2026):** plan kartı yazı ölçüleri tasarıma · **Düzeltildi (1 Ara 2026):** plan adı `yazi-bolum-basligi` (18/800), özellik satırları 38 px aralık (`Plans.module.css`) |
| 4 | Salon planı "1 şube dahil, ek şube ücretli" → "1 şube"; Salon Plus'ta alt planın özellikleri de listeleniyor (6 satır) | bilinçli (veri) | `plans/labels.ts` veriden üretir (ek şube ücreti yoksa yazmaz); T-126 (7) |

## Tasarımda olmayan ekranlar

| Görüntü | Ne | Not / öneri |
|---|---|---|
| Main1199 | Genel bakış, 1199 px: kenar menü ikonlara daralır | **Varyant** (Main'in kırılımı); tasarıma ayrı ekran gerekmez. **Hata:** üst bar arama kutusunun yer tutucusu kesiliyor ("Marka, telefon veya b…"); kutu daralınca metin kısaltılmalı veya kutu genişliği korunmalı |
| Main899 | Genel bakış, 899 px: bento 2×2, huni ve liste alt alta, arama gizli | **Varyant**; ayrı ekran gerekmez. Arama kutusunun gizlenmesi belgede yok (belirsiz) |
| PBankaHareketleri | Onay kuyruklarının alt sayfası: arama, "Yalnız eşleşmemiş" anahtarı, kilitli "CSV içe aktar" / "Hareket ekle", tablo (Tarih, Gönderen, Açıklama, Referans, Tutar, Durum, Kaynak) | **Yeni ekran olarak tasarıma eklenmeli** (T-126 (4): tasarımda yok, PMarkalar deseniyle yapıldı). CSV önizleme ve "Hareket ekle" penceresi de çizilmeli |
| PMarkaDetayKontor | Marka detayı "Kontör" sekmesi: tablo + "Daha fazla göster" | **Yeni ekran (sekme) olarak eklenmeli**: PMarkaDetay'ın diğer sekmeleri (Abonelik ve fatura, Ödemeler, Denetim kaydı) de tasarımsız (T-123 (6)). Görüntüde tek satır varken "Daha fazla göster" görünüyor (Prism `hasMore`); boş/son sayfa hâli tasarlanırken netleşmeli |
| PMarkaDetayKontorEkle | "Kontör ekle" penceresi (Kontör, Neden, Vazgeç / Kontörü ekle) | **Yeni ekran (pencere) olarak eklenmeli**; panel pencere deseni (T-123 (6)) |
| PMarkaDetayYonetici | PMarkaDetay, Yönetici rolü: "Kontör ekle", "Planı değiştir" açık; denetim notunda rol cümlesi yok | **Varyant** (PMarkaDetay'ın rol durumu); ayrı ekran gerekmez |
| POnayDetayKontrol | POnayDetay, uyuşmayan aday seçili: Karar kartında "Kontrol edin:" şeridi | **Varyant** (POnayDetay durumu, KK3); ayrı ekran gerekmez, şerit tasarımda POnay'da var |
| POnaySms | Onay kuyrukları, "SMS başlığı" sekmesi | **Varyant** (POnay'ın sekmesi; T-126 (1)). Not: satır metni tasarımdaki "operatör başvurusu için hazır" yerine "şu an OMVILA adıyla gidiyor · bugün geldi" (belirsiz); tasarımda "Reddet" kırmızı (tehlike) çerçeveli, uygulamada nötr ikincil buton (**hata** gibi duruyor, tasarımla eşitlenmeli); havale dipnotu ("Eşleşen havale aboneliği …") SMS sekmesinde de görünüyor (belirsiz, sekmeye göre değişmeli mi?) |
| ProfilMenu | Kenar menü kullanıcı satırından açılan menü: kimlik, Tema (Açık · Koyu · Sistem), "Oturumu kapat" | **Yeni ekran olarak eklenmeli** (bileşen durumu): ürün sahibinin 23 Kasım tasarımı var ama `design/ekranlar/` altında görüntüsü yok (T-129, T-131 (12)); salon paneliyle ortak bileşen |

## Özet

- Karşılaştırılan ekran: 9 çift + 9 tasarımsız görüntü.
- Ekran farkları (ortak bölüm dahil): 51 madde → bilinçli 35, belirsiz 16, hata 0 (çiftlerde).
  - Ortak: 10 (bilinçli 4, belirsiz 6).
- Tasarımsız görüntüler: tasarıma yeni ekran olarak eklenmeli 4 (PBankaHareketleri, PMarkaDetayKontor, PMarkaDetayKontorEkle, ProfilMenu); varyant 5 (Main1199, Main899, PMarkaDetayYonetici, POnayDetayKontrol, POnaySms).
- Hata adayı 2: Main1199 arama yer tutucusunun kesilmesi; POnaySms'te "Reddet" butonunun tehlike rengi yerine nötr olması.
- En çok sorulacak konular: ortak kabuk ölçüleri (zil butonu, logo/menü boyutu, çip ağırlığı, rozet tonu), POnay kart genişliği, POnayDetay sütun oranı, Berber Kaan satırındaki "kod var/kod yok" çelişkisi, "—" ile "0" gösterimi.
