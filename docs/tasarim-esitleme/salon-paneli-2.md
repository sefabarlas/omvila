# Salon paneli tasarım farkları (bölüm B)

Karşılaştırma: `design/ekranlar/salon-paneli/<ad>.png` ↔ `web/salon-panel/e2e-results/ekranlar/<ad>.png` (1440×900, saat sabit). Koyu görüntülerden yalnız MusteriKartiKoyu açıldı; koyuya özgü yeni fark yok.

Notlar: Tasarımdaki "Salı, 25 Kasım 2026" yanlış (2026'da Çarşamba; T-58 (10)); uygulamadaki "Çarşamba" fark sayılmadı. Demo verisindeki ad/sayı/saat farkları yazılmadı.

### Genel (bütün ekranlarda ortak)

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| G1 | Üst barda genel arama kutusu (⌘K) yok | bilinçli | T-57 (2) "ayrı iş"; dilim-06-tasarim-karsilastirma.md ortak farklar |
| G2 | Kenar menüde şube seçici yok (tek şube) | bilinçli | dilim-05/06 karşılaştırma ortak farklar |
| G3 | Kenar menüde sayı rozetleri (Bekleme listesi 4, Değerlendirmeler 2) yok | bilinçli | T-98 (2), T-99 (1), S-20 |
| G4 | Kullanıcı satırında profil menüsü oku | bilinçli | T-129 |
| G5 | Avatar zemini ada göre renk alıyor | bilinçli | T-115 (3); dilim-06 ortak farklar |
| G6 | "Deneme süreniz bugün bitiyor" ve "SMS kontörünüz 180'e düştü" şeritleri | bilinçli | Prism oturum örneği; dilim-06 ortak farklar |
| G7 | Bildirim zili beyaz çerçeveli kare buton → çerçevesiz düz ikon | hata | Hiçbir belgede kayıtlı değil; tasarımda her ekranda çerçeveli · **Düzeltildi (1 Ara 2026):** zil yüzey zeminli, çerçeveli ikincil buton (`ui-web/panel/Topbar.tsx`) |
| G8 | Kenar menü logosu (amblem + OMVILA yazısı) tasarımdan belirgin küçük | **karar: tasarıma dön** | Belgede yok; bilinçli küçültme mi doğrulanmalı · **Karar (1 Ara 2026):** logo tasarım boyutuna büyür (ortak Sidebar) · **Düzeltildi (1 Ara 2026):** logo 28 px amblem, 15 px yazı (`Sidebar.module.css`) |
| G9 | Tam sayfa görüntülerde kenar menü ve modal örtüsü 900 px'te (tablette 768/1024 px) kesiliyor; altı açık zemin (OdemeAl, RandevuOnayli, YeniRandevu, TabletTakvim, TabletDikeyTakvim, TakvimSaltOkunur, TakvimSurukle) | **karar: yeni çözüm** | Büyük olasılıkla `100vh` sabit öğenin tam sayfa çekimdeki görüntüsü; gerçek kaydırmada sorun olmadığı doğrulanmalı · **Karar (1 Ara 2026):** gerçek tarayıcıda kaydırılıp doğrulanır; sorun gerçekse kod, değilse görüntü yöntemi düzeltilir · **Düzeltildi (1 Ara 2026): görüntü yöntemi.** Prism'e karşı Playwright ile OdemeAl, RandevuOnayli, YeniRandevu, TabletTakvim, TabletDikeyTakvim ve TakvimSaltOkunur açılıp sayfa sonuna kaydırıldı: kenar menü (`position: sticky; height: 100vh`) her kaydırmada görünür alanı tam kaplıyor (üst 0, alt = pencere yüksekliği), pencere örtüsü (`position: fixed; inset: 0`) de öyle; kodda sorun yok. Kesik, `fullPage` çekimin pencereyi büyütmemesinden. e2e `fullPageShot` (`e2e/support.ts`) pencereyi önce belge yüksekliğine uzatıp öyle çekiyor (ekranlar, takvim, personel). TakvimSurukle sürükleme sırasında pencere görüntüsü olduğundan değişmedi |
| G10 | Boş durum başlığı tasarımdan küçük (MusterilerBos, MusterilerAramaYok, PaketlerBos, RaporlarBos, TakvimKapali) | bilinçli | dilim-06 RaporlarBos: "ortak `EmptyState` ölçüsünde… bütün boş ekranlarda aynı" |

### MusteriEkle

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Doğum yılı (isteğe bağlı)" alanı eklendi | bilinçli | T-57 (5) (sözleşmede var, ürün kuralı 4) |
| 2 | Not altında "Sağlık bilgisi yazmayın." | bilinçli | T-57 (5) |
| 3 | Uyarıda "son Nişantaşı" şube adı yok | bilinçli | T-57 (5) (şube adı sözleşmede yok) |
| 4 | Pencere daha dar (~480 px), kampanya metni iki satır | bilinçli | Ortak `Modal` md; T-97 (7) |
| — | Arka plandaki liste farkları | — | Musteriler'e bakın |

### MusteriIceAktar

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Randevu bilgilendirme SMS'i" onay kutusu varsayılan kapalı (tasarımda işaretli) | bilinçli | T-99 (5) |

### MusteriKarti

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Üst barda "SMS gönder" yerine "Paket sat" | bilinçli | T-102 (7), T-57 (6) |
| 2 | Bağlamdaki "Müşteriler" bağlantı (marka rengi) değil, düz metin | bilinçli | T-57 (6) |
| 3 | Profil satırları "Müşteri (…'ten beri)", "İlk kanal", "Tercih ettiği" yok | bilinçli | T-57 (6) (CustomerSummary'de yok) |
| 4 | "İzinler (KVKK)" kartı yok | bilinçli | dilim-05 karşılaştırma (manage ucu yok; T-57, T-111) |
| 5 | Etiketlerde "Paketli" ve "Ürün tercihi var" yok (müşterinin etkin Fön paketi varken) | **karar: tasarıma dön** | T-46 (4) sistem etiketleri yalnız Yeni/Düzenli/gelmedi; "Paketi olan" süzgeci T-99 (2) ile açıldı ama etiket eklenmedi · **Karar (1 Ara 2026):** "Paketli" ve "Ürün tercihi var" sistem etiketleri eklenir · **Düzeltildi (1 Ara 2026):** "Paketli" sunucu etiketi (#202) · **Karar (2 Ara 2026):** "Ürün tercihi var" sistem etiketi değil, salonun elle eklediği etiket olarak kalır (T-137); ek iş yok |
| 6 | Sekme sayı rozetleri (12, 2, 3) yok | bilinçli | T-99 (2) |
| 7 | Notlar: "Not ekle" ve yazar · tarih satırı yok | bilinçli | T-57 (6), T-111 (3) |
| 8 | Paketten düşülen seans "Fön (paket) · 0 ₺" yerine "Fön · 350 ₺" | **karar: tasarıma dön** | Demo verisi mi, paket kullanımının satırda gösterilmemesi mi doğrulanmalı · **Karar (1 Ara 2026):** paketten düşülen seans "(paket) · 0 ₺" · **Düzeltildi (1 Ara 2026):** paketten düşülen kalem "Fön (paket) · 0 ₺" (`items[].fromPackage`, `customers/labels.ts`) |
| 9 | Personel sütununda tam ad ("Defne Kaya"; tasarımda yalnız ad) | **karar: uygulama kalır** | Belgede yok · **Karar (1 Ara 2026):** personel sütununda ad soyad |
| 10 | Tarih "21 Ekim 14:00" (tasarım "21 Eki") | bilinçli | T-57 (4) (ui-web'de kısa ay biçimi yok) |

### MusteriSil

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Uyarı ikonu üçgen → daire içinde çarpı (ortak Banner hata varyantı) | **karar: tasarıma dön** | Belgede yok; Durumlar.png deseniyle karar verilmeli · **Karar (1 Ara 2026):** şerit ikonu duruma göre (silme üçgen) · **Düzeltildi (1 Ara 2026):** KVKK silme şeridinde üçgen uyarı ikonu (`Banner` `icon="uyari"`, `DeleteCustomerModal.tsx`) |
| 2 | Pencere daha dar (~480 px) | bilinçli | Ortak `Modal` md; T-97 (7) |
| — | Arka plandaki kart farkları | — | MusteriKarti'ye bakın |

### Musteriler

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Dört özet bento (Bu ay gelen, Bu ay yeni, Gelmeme riski, Ortalama aralık) yok | bilinçli | T-57 (3) (sözleşmede yok); dilim-02 kaydı |
| 2 | Bağlamda "1.284 müşteri" yok, yalnız şube | bilinçli | T-57 (3) |
| 3 | "Son ziyarete göre" sıralama seçimi yerine "Ad veya telefon" arama kutusu | bilinçli | T-57 (2), (3) |
| 4 | "1–10 / 1.284" ve Önceki/Sonraki yerine "10 müşteri gösteriliyor" | bilinçli | T-57 (3) (imleçli sayfalama) |
| 5 | Alttaki personel maskeleme dipnotu yok | bilinçli | T-57 (3) |
| 6 | Satır sonundaki ">" oku yok | hata | Belgede yok; satırın açılabilir olduğunu gösteren tasarım öğesi · **Düzeltildi (1 Ara 2026):** satır sonunda ok (`CustomersPage.tsx`) |
| 7 | "Paketli" etiketi hiçbir satırda yok | **karar: tasarıma dön** | MusteriKarti #5 ile aynı · **Karar (1 Ara 2026):** listede "Paketli" etiketi · **Düzeltildi (1 Ara 2026):** listede "Paketli" sistem etiketi (sunucu, #202) |
| 8 | Son ziyarette "Bugün (gelmedi)" eki yok, yalnız "Bugün" | **karar: tasarıma dön** | Belgede yok · **Karar (1 Ara 2026):** "Bugün (gelmedi)" eki · **Düzeltildi (1 Ara 2026):** son ziyarette "Bugün (gelmedi)" eki (`lastVisitNoShowOn`, `customers/labels.ts`) |
| 9 | Tarih biçimi "21 Ekim", "12 Aralık 11:00", "06.01.2027 10:00" (tasarım "21 Eki", "12 Ara", "6 Oca") | bilinçli | T-57 (4) |

### MusterilerAramaYok

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Dolu arama kutusunda temizle (×) butonu ve marka renkli çerçeve yok | hata | Belgede yok · **Düzeltildi (1 Ara 2026):** dolu arama kutusunda marka çerçeve ve temizle butonu (`CustomersPage.tsx`) |
| 2 | Açıklamada seçili filtre adı kalın değil ("Seçili filtre: **Paketi olan**") | hata | Belgede yok (küçük) · **Düzeltildi (1 Ara 2026):** açıklamada seçili filtre adı kalın (#210, `CustomersPage.tsx`) |
| 3 | Boş durum ikon kutusu nane zeminli (tasarımda gri) | bilinçli | Ortak `EmptyState` (G10) |
| 4 | Üst barda "Dışa aktar" ve çiplerde "60+ gündür gelmeyen" var (bu tasarım görüntüsünde yok, Musteriler'de var) | bilinçli | Tasarımlar arası tutarsızlık; T-57 (2), T-99 (5) |

### MusterilerBos

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Excel / CSV içe aktar" → "CSV içe aktar"; metne "CSV olarak" eklendi | bilinçli | T-99 (5) (sözleşme yalnız CSV alır) |

### OdemeAl

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Ödeme yönteminde "Paketten" yok | bilinçli | T-97 (3) (yalnız uygun paket kaleminde görünür) |
| 2 | Pencere daha dar (480 px) | bilinçli | T-97 (7) |
| 3 | Tutar alanında "₺" sağda sabit ek (tasarımda değerle birlikte "1.240 ₺") | **karar: uygulama kalır** | Belgede yok; PaketOlustur'daki para alanıyla aynı desen · **Karar (1 Ara 2026):** ₺ sabit ek olarak kalır |
| 4 | Arka takvimde "Kapıda sıra" butonu | bilinçli | Dilim 5 (kapıda sıra) |

### PaketOlustur

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Seans sayısı satırda düzenlenebilir alan; geçerlilik açılır seçim | bilinçli | T-102 (5) |
| 2 | Satış primi altında "Boş bırakırsanız satan personelin oranı kullanılır." | bilinçli | T-102 (5) |
| 3 | Arka sayfada "Hepsine SMS" yok, dipnot metni farklı | bilinçli | T-102 (2), (8) |

### PaketSat

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Müşteri, "Müşteri" etiketli seçicide (ziyaret, son ziyaret ile) | bilinçli | T-102 (6) |

### Paketler

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Süresi yaklaşanlar"da "Hepsine SMS" yok | bilinçli | T-102 (2) |
| 2 | Süresi yaklaşanlar son güne göre sıralı | bilinçli | dilim-05 karşılaştırma |
| 3 | Dipnot "seans otomatik düşer… uygulamasında" yerine gerçek akış metni | bilinçli | T-102 (8) |
| 4 | Tabloda "İşlemler" sütun başlığı (tasarımda boş) | **karar: tasarıma dön** | Belgede yok (erişilebilirlik için olabilir) · **Karar (1 Ara 2026):** görünen başlık boş, yalnız ekran okuyucu metni · **Düzeltildi (1 Ara 2026):** "İşlemler" başlığı görünmez, yalnız ekran okuyucu okur (`DataTable` `hideLabel`, `PackagesPage.tsx`) |

### PaketlerBos

Fark yok (yalnız Genel farklar).

### Personel

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Görüntü tek kişilik (PersonelBos) hâlde ve kısıtlı menüyle (Bekleme listesi, Kasa, Değerlendirmeler, Paketler yok) alınmış; dört kişilik tasarımla karşılaştırılamıyor | hata | e2e görüntüsü yanlış durum/oturumla (`web/salon-panel/e2e/ekranlar.e2e.ts:81`); dolu hâl yalnız PersonelGoogle.png'de · **Düzeltildi (1 Ara 2026):** görüntü dört kişilik, sahip oturumuyla (`e2e/ekranlar.e2e.ts`) |
| 2 | (PersonelGoogle.png) Kart istatistiklerinde "—" değeri etiketin yanına kaymış, "Bu ay prim" değeri alt satırda; tasarımdaki etiket-üstte/değer-altta hizası bozuk | hata | Düzen hatası · **Düzeltildi (1 Ara 2026):** kart istatistiklerinde etiket üstte, değer altta (`StaffCard.tsx`) |
| 3 | (PersonelGoogle.png) "Bu hafta", "Doluluk", prim değerleri "—" | **karar: tasarıma dön** | T-44 (1) "D2+ ile dolar" demişti; Dilim 6'da rapor/prim verisi var (T-120) · **Karar (1 Ara 2026):** Bu hafta, Doluluk, prim gerçek veriye bağlanır · **Düzeltildi (1 Ara 2026):** Bu hafta ve prim `manageGetCommissionReport`'tan, Doluluk `manageGetOverview`'dan (`StaffPage.tsx`); e2e bu veriyi vermediği için görüntüde "—" |
| 4 | (PersonelGoogle.png) Başlık "string · çalışma saatleri" | hata | Prism örnek değeri ekranda; test verisi veya ad okunan alan yanlış · **Düzeltildi (2 Ara 2026):** e2e `staffDemo` artık `GET /manage/staff/{staffId}` yanıtını veriyor: kişi listedeki kayıttan (Defne Kaya), çalışma saatleri tasarımdaki gibi (Pzt ve Paz kapalı, Sal–Per 10:00–13:00 + 13:45–19:00, Cum 10:00–14:00 + 14:45–20:00, Cmt 09:00–18:00); `web/salon-panel/e2e/access-demo.ts` |
| 5 | (PersonelGoogle.png) "Verdiği hizmetler" kartı boş ve boş hâli yok | hata | AGENTS.md: "her listenin boş hâli vardır" · **Düzeltildi (1 Ara 2026):** "Verdiği hizmetler" boş hâli ve "Hizmet seç" (`StaffPage.tsx`) |
| 6 | (PersonelGoogle.png) Sayfa altında başıboş "Çalışma: Saat girilmedi" metni | hata | Tasarımda yok · **Düzeltildi (1 Ara 2026):** başıboş "Çalışma: …" özeti kaldırıldı (`StaffPage.tsx`) |
| 7 | (PersonelGoogle.png) "Takvim rengi" göstergesi yok | **karar: tasarıma dön** | Belgede yok · **Karar (1 Ara 2026):** takvim rengi göstergesi eklenir · **Düzeltildi (1 Ara 2026):** saatler kartında takvim rengi göstergesi (`StaffHoursCard.tsx`) |
| 8 | Satır başı "Düzenle" yerine düzenlenebilir gün satırları + "Saatleri kaydet" + çoklu aralık açıklaması | bilinçli | T-44 (3) |
| 9 | "Kasım primi" → "Bu ay prim" | bilinçli | T-44 (1) |
| 10 | Google Takvim kartında e-posta maskeli ("el***@gmail.com") | **karar: tasarıma dön** | Belgede yok (gizlilik kararı olabilir; T-127 (3) yalnız kartın yerini anlatıyor) · **Karar (1 Ara 2026):** Google Takvim kartında tam e-posta (maske sunucudaysa sözleşme/uç da değişir) · **Düzeltildi (1 Ara 2026):** Google Takvim kartında tam e-posta (`accountEmail`, #203, `GoogleCalendarCard.tsx`) |
| 11 | "Verdiği hizmetler"de "Hizmet / Süre / Ek ücret" başlık satırı yok; süre ek ücretin yanında sağa hizalı | hata | Tasarımda kenarsız kartta üç sütunlu tablo · **Düzeltildi (2 Ara 2026):** kenarsız kartta `DataTable` ("Hizmet / Süre / Ek ücret"); süre solda kendi sütununda, ek ücret sağda; başlık 16 px, hücreler 12 px içeride (`StaffPage.tsx` `StaffServicesPanel`, `Staff.module.css` `.flush`, `.servicesTable`) |
| 12 | Keratin özel süresi "75 dk (özel)" → "1 sa 15 dk (özel)" | bilinçli | Ortak süre biçimi `docs/alan/sozluk.md` § Biçimler ("1 sa 30 dk"); rezervasyon-ve-tanitim.md BeklemeTeklif #3 kararı (1 Ara 2026: "1 sa" ortak biçim kalır; tasarım düzeltilir). Hizmetler tasarımındaki "60 dk" de aynı karara bağlı |
| 13 | Tek aralıklı günde (Cumartesi 09:00–18:00) × yok; yalnız birden çok aralıkta | hata | Personel ve AyarlarSube tasarımlarında her aralıkta × · **Düzeltildi (2 Ara 2026):** her aralıkta ×; tek aralığı kaldırmak günü kapatır, yeniden açılınca önerilen saatler gelir (`settings/hours.ts` `removeInterval`, `WeeklyHoursCard.tsx`) |

### PersonelRolu

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Üst barda "Randevu ekle" yok | hata | T-45 (2) "Randevu ekle eylemi D2'de"; roller-yetkiler.md `appointment.create` personelde "K (kendine)" · **Düzeltildi (1 Ara 2026):** personel görünümünde üst barda "Randevu ekle" (`StaffOverview.tsx`) |
| 2 | "Bu rolde"de "Müşteri telefonları maskelidir" satırı yok | bilinçli | T-45 (3) |
| 3 | Bento 0/— ve "Bugün randevunuz yok" (tasarımda dolu liste) | bilinçli | T-54 (1) (kişisel özet takvim verisine bağlanmadı), T-45 (2) |
| 4 | Tarih "Pazartesi, 30 Kasım" (diğer görüntüler 25 Kasım): bu görüntüde saat sabitlenmemiş | hata | Test kurulumu; görüntü günden güne değişir · **Düzeltildi (1 Ara 2026):** görüntü saati 25 Kasım'a sabit (`e2e/personel.e2e.ts`) |

### RandevuOnayli

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Panel daha geniş | bilinçli | dilim-03 karşılaştırma (RandevuPanel ile aynı bileşen) |
| 2 | Panel başlığı büyük ve kalın (tasarımda küçük bağlam satırı) | **karar: tasarıma dön** | Belgede yok · **Karar (1 Ara 2026):** yan panelde küçük bağlam satırı · **Düzeltildi (1 Ara 2026):** yan panel başlığı küçük bağlam satırı (`Drawer` `titleStyle="context"`) |
| 3 | "4 HAFTADA BİR" → "TEKRARLAYAN" | bilinçli | T-54 (6) |
| 4 | "Hizmet ekle" ve "Müşteriye SMS gönder" yok | bilinçli | T-54 (6) |
| 5 | Alt butonlarda "Tamamla ve ödeme al" yok; "Geldi" tek, dar, sağda | bilinçli | T-97 (1) (Tamamla yalnız Geldi durumunda) |
| 6 | Henüz gelmemiş onaylı randevuda "Ödemeler · Kapora · Nakit · 17:15 · 450 ₺ iade edildi" kartı | hata | Tutarsız test verisi (kapora nakit, iade, gelecek saat); tasarımda yok · **Düzeltildi (1 Ara 2026):** henüz gelmemiş onaylı randevu tahsilatsız çekilir (`e2e/calendar-demo.ts`) |

### RandevuPanel

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Süre "1 sa", başlıkta "· Online", panel geniş | bilinçli | dilim-03 karşılaştırma |
| 2 | Panel başlığı büyük ve kalın | **karar: tasarıma dön** | RandevuOnayli #2 ile aynı · **Karar (1 Ara 2026):** yan panelde küçük bağlam satırı · **Düzeltildi (1 Ara 2026):** yan panel başlığı küçük bağlam satırı (`Drawer` `titleStyle="context"`) |
| 3 | Müşteri notu test verisinde "Hassas cildim var, kokusuz ürün tercih ederim." | hata | Ürün kuralı 4 (sağlık verisi yok); tasarım "Parfümsüz ürün tercih ediyorum." · **Düzeltildi (1 Ara 2026):** test notunda sağlık bilgisi yok (#192, `e2e/onay.e2e.ts`) |
| 4 | Geçmişte "İşletmeye bildirim gönderildi" satırı yok | **karar: tasarıma dön** | Demo verisi mi, olay listede mi gösterilmiyor doğrulanmalı · **Karar (1 Ara 2026):** "İşletmeye bildirim gönderildi" geçmişte gösterilir; yoksa eklenir · **Düzeltildi (1 Ara 2026):** "İşletmeye bildirim gönderildi" geçmişte gösterilir (#204, `PendingApprovalDetails.tsx`); e2e verisinde olay olmadığı için görüntüde yok |

### Raporlar

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Dışa aktar" yok | bilinçli | T-122 (4) |
| 2 | Personel avatarında takvim rengi halkası yok | bilinçli | T-122 (4) |
| 3 | "Pazartesi ve Pazar kapalı" (tasarım "Pazartesi kapalı") | bilinçli | T-122 (1), (3) |

### RaporlarBos

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Kart başlıkları Gelmedi / Online pay (tasarım Doluluk / Prim); metinde "gelmeyenler" | bilinçli | T-122 (2) |
| 2 | "Dışa aktar" yok, Gün/Hafta/Ay seçici var | bilinçli | T-122 (4), T-122 (1) |

### TabletDikeyMusteriler

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Özet bentolar ve sıralama seçimi yok, arama kutusu var | bilinçli | T-57 (3); dilim-02 kaydı |
| 2 | Musteriler #6–#9 burada da geçerli | — | Musteriler'e bakın |

### TabletDikeyTakvim

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Tarih satırında "Kapıda sıra" butonu | bilinçli | Dilim 5 (kapıda sıra) |
| 2 | Dar kolonda personel adı kesiliyor ("Zeynep Aks…") | bilinçli | dilim-02 karşılaştırmada kayıtlı |

### TabletTakvim

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Tarih satırında "Kapıda sıra" butonu | bilinçli | Dilim 5 |
| 2 | Sayfa kenar boşluğu 24 px (tasarım 28 px) | bilinçli | dilim-02 karşılaştırmada kayıtlı |

### TakvimKapali

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Sağdaki "Kapalı günler" kartı yok; kapalı gün kartı tam genişlik | bilinçli | T-54 (5) |
| 2 | Şerit nötr gri + takvim-kapalı ikonu yerine mavi bilgi şeridi; "Pazar haftalık kapalı gün." gerekçe cümlesi yok | hata | Belgede yok; tasarımda ton ve metin farklı · **Düzeltildi (1 Ara 2026):** nötr şerit ve gerekçe cümlesi (`ui-web/calendar/CalendarDayNotice.tsx`, `calendar-view.ts`) |
| 3 | "Randevu ekle" etkin (tasarımda pasif) | **karar: yeni çözüm** | Belgede yok; çalışma saati dışı onay akışıyla (panel kuralı) etkin bırakılmış olabilir · **Karar (1 Ara 2026):** kapalı günde "Randevu ekle" pasif |
| 4 | Tarih gezinme satırı (Bugün, oklar, Kapıda sıra, Gün/Hafta) görünüyor (tasarımda yok) | **karar: uygulama kalır** | Belgede yok; başka güne geçmek için gerekli olabilir · **Karar (1 Ara 2026):** kapalı günde tarih gezinme satırı kalır; tasarıma eklenir |

### TakvimSaltOkunur

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Şerit metnine "elle SMS" ve "Var olan randevuların hatırlatmaları gider." eklendi; pasif butonun yanında neden yazıyor | bilinçli | T-125 (7), T-58 (1); dilim-06 kaydı |
| 2 | Şerit ikonu kilit yerine daire içinde çarpı | **karar: tasarıma dön** | MusteriSil #1 ile aynı (ortak Banner hata varyantı) · **Karar (1 Ara 2026):** salt okunur şeridinde kilit ikonu · **Düzeltildi (1 Ara 2026):** salt okunur şeridinde kilit ikonu (`SubscriptionBanner.tsx`) |
| 3 | "Kapıda sıra" butonu | bilinçli | Dilim 5 |

### TakvimSurukle

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Hedef kolon gri zeminle vurgulanıyor | bilinçli | dilim-02 karşılaştırmada kayıtlı |
| 2 | Taşıma ipucu baloncuğu koyu petrol (tasarımda siyaha yakın) ve kaynak blok soluk | **karar: uygulama kalır** | Belgede yok (küçük) · **Karar (1 Ara 2026):** petrol ipucu balonu ve soluk kaynak blok kalır |

### YeniRandevu

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Pencere 640 px (tasarım ~720 px) | bilinçli | T-58 (9) |
| 2 | Darlık yüzünden hizmet çipleri iki satıra kayıyor, içerik kaydırılıyor ve "Müşteriye SMS gönder" ilk görünümde kesik | **karar: tasarıma dön** | Genişlik bilinçli, sonucu (900 px yükseklikte kaydırma) değerlendirilmeli · **Karar (1 Ara 2026):** Yeni randevu penceresi tasarım genişliğinde, kaydırmasız · **Düzeltildi (1 Ara 2026):** pencere 720 px; 1440×900'de hizmet çipleri tek satır (`Modal` `xl`) |
| 2b | Başlığın yanında tarih alanı | bilinçli | T-58 (4) |
| 3 | "Akşam" saat grubu ve "Listede olmayan saat" | bilinçli | T-58 (4) |
| 4 | Not yer tutucusu "Yalnız ekip görür" + "Sağlık bilgisi yazmayın." | bilinçli | T-58 (6) |
| 5 | Seçili saat koyu (siyaha yakın) zeminde; tasarımda marka petrol | **karar: tasarıma dön** | Belgede yok; panel radyo grubu T-58 (4) · **Karar (1 Ara 2026):** seçili saat marka petrol · **Düzeltildi (1 Ara 2026):** seçili saat marka petrol zeminde (`NewAppointment.module.css`) |
| 6 | Süre "1 sa 30 dk" (tasarım "90 dk") | bilinçli | dilim-03 karşılaştırma (uygulamanın ortak süre biçimi) |

## Sonradan eklenen görüntüler (Aralık 2026)

"Görüntüsü olmayan tasarım ekranları" listesindeki 14 ekran `ekranlar.e2e.ts`'e tasarımdaki adla eklendi (verisi `e2e/setup-demo.ts`, `services-demo.ts`, `access-demo.ts`). Pencereli ekranlar tasarım görüntüsünün yüksekliğinde çekildi (HizmetEkle 1180, PersonelEkle 1160, SubeEkle ve TekrarIptal 1040 px). Koyu görüntülerden GirisKoyu, GenelBakisBosKoyu ve HizmetEkleKoyu açıldı; koyuya özgü fark yalnız Giris'te. Durumlar çekilmedi: tasarım sistemi katalog sayfası, uygulamada tek ekran karşılığı yok; desenler kendi ekranlarında görünür (GenelBakisGecikti, TakvimSaltOkunur, AyarlarKaporaYok, PersonelGoogle, PersonelRolu'daki 403, kontör şeridi). Demo verisi (Alya/Defne, hizmet adları, alan adı) ve G-farkları (G6 şeritler, G7 zil, G8 logo, G9 tam sayfada kesilen örtü) yazılmadı.

### Giris

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Sol paneldeki dekor şekilleri farklı yer ve tonda (kum kare sol kenara yapışık ve kesik, mercan kare daha açık ve yukarıda); slogan alt metni daha geniş satırda | **karar: tasarıma dön** | Kayit #2 ile aynı ortak düzen (`SalonAuthLayout`); karar orada verildi · **Düzeltildi (2 Ara 2026):** Kayit #2 ile birlikte (`AuthLayout`) |
| 2 | (GirisKoyu) Koyuda mercan şekil soluk somon, kum kare koyu kahve; tasarımda iki şekil de açıktaki tonunda | hata | Tasarımda sol panel iki temada aynı; dekor tokenları koyuda yeniden tanımlanıyor · **Düzeltildi (1 Ara 2026)** |

### GirisKod

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| — | Sol panel | — | Giris #1, #2 ile aynı |
| 1 | "Geri" butonu metin hizasından içeride (ghost buton dolgusu); başlık hizasıyla aynı sütunda değil | hata | Küçük hiza farkı; tasarımda ok başlığın sol kenarında · **Düzeltildi (1 Ara 2026)** |

### GenelBakisBos

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Bağlantı kutusunun altındaki "QR masa kartı" ve "Hikâye görseli" butonları yok | bilinçli | T-40 (2) |
| 2 | Tarih "Salı, 25 Kasım" → "Çarşamba, 25 Kasım" | bilinçli | GenelBakis #6 |

### HizmetEkle

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Süre "3 sa" → dakika alanı ("120 dk"), aşama varken salt okunur ve "Aşamaların toplamı" | bilinçli | T-43 (3) |
| 2 | "Oda veya cihaz" alanı yok; "Onay gereksin mi?" yarım genişlikte yalnız | bilinçli | T-43 (6) |
| 3 | Onay seçeneği "Genel ayara uy (onaysız)" → "Genel ayara uy" (genel ayarın değeri yazmıyor) | **karar: tasarıma dön** | Belgede yok; genel ayar okunup parantezde gösterilebilir · **Karar (1 Ara 2026):** markanın onay ayarı parantezde ("Genel ayara uy (onaysız)") · **Düzeltildi (1 Ara 2026)** |
| 4 | Aşama çiplerinde kaldırma (×) ikonu ve bekleme çipinde "(bekleme)" yazısı; tasarımda bekleme çipi taralı zeminli, ikonsuz; "+ Aşama" ayrı satıra kayıyor | **karar: uygulama kalır** | T-43'te yok; kaldırma ikonu düzenleme için gerekli olabilir, tarama yok · **Karar (1 Ara 2026):** kaldırma (×) ikonu ve "(bekleme)" kalır; tuval uygulamadaki gibi |
| 5 | Kapora alanının etiketi "Kapora" → "Kapora tutarı"; yüzde işareti başta ("%30") → sonda son ek ("30 %") | **karar: tasarıma dön** | Ortak `TextField` son ek deseni; Türkçede yüzde işareti başta yazılır (tasarım) · **Karar (1 Ara 2026):** yüzde işareti başta ("%30"); PersonelEkle #4 ile aynı · **Düzeltildi (1 Ara 2026)** |
| 6 | Pencere ~720 px → 640 px; pencere üstten 72 px yerine dikey ortalı | **karar: tasarıma dön** | Ortak `Modal` (MusteriEkle #4'te md genişlik bilinçli); dikey konum hiçbir pencerede kayıtlı değil · **Karar (1 Ara 2026):** pencereler üstten 72 px; Hizmet ekle 720 px · **Düzeltildi (1 Ara 2026)** |
| 7 | Tek şubede fiyat altında "Kadıköy şubesi" ipucu yok | bilinçli | T-43 (2) |

### HizmetlerBos

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Hazır liste ipucu "Kesim, fön, boya, röfle… 18 hizmet; fiyatları siz girersiniz." → "18 hizmet; fiyatları siz girersiniz." (örnek hizmet adları yok) | **karar: tasarıma dön** | `ServicesEmpty.tsx` yalnız sayıyı yazar; ilk şablon adları listeden alınabilir · **Karar (1 Ara 2026):** ilk şablonların adları listeden ("Kesim, fön, boya, röfle… 18 hizmet") · **Düzeltildi (1 Ara 2026)** |
| — | Boş durum ölçüsü | — | G10 |

### IzinEkle

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Uyarı kaydetmeden önce ve buton "İzni kaydet ve randevulara bak" → buton "İzni kaydet"; uyarı kayıttan sonra çıkar ve tek buton "Kapat", randevulara giden bağlantı yok | hata | T-44 (8) takvim bağlantısını D2'ye bırakmıştı, D2 bitti; sözleşme açıklaması da "İzni kaydet ve randevulara bak" diyor · **Düzeltildi (1 Ara 2026)**; varsayımlar T-151 |
| 2 | Uyarı başlığı "Bu tarihlerde Alya'nın 5 randevusu var." → "Bu tarihlerde Defne Kaya 5 randevusu var." (iyelik eki yok) | hata | `TimeOffModal.tsx` ad + "randevusu"; Türkçe dil bilgisi · **Düzeltildi (1 Ara 2026)** |
| 3 | Uyarı metni "İzin her iki şubede de geçerlidir." cümlesi yok | **karar: tasarıma dön** | Tek şubeli oturum; çok şubede de yazılmıyor (izin bütün şubelerde geçerli, `TimeOffModal` yorumu) · **Karar (1 Ara 2026):** çok şubeli markada "İzin her iki şubede de geçerlidir." (üç ve üstünde "bütün şubelerde"); tek şubede yazılmaz · **Düzeltildi (1 Ara 2026)** |
| 4 | "Not (isteğe bağlı)" alanı ve Bitiş altında "Tek günse boş bırakın." eklendi | **karar: uygulama kalır** | Sözleşmede `note` var; tasarımda yok · **Karar (1 Ara 2026):** not alanı ve "Tek günse boş bırakın." kalır; tuvale eklenir |
| 5 | Tarih "2 Aralık 2026" → tarayıcının tarih alanı ("02.12.2026" ve takvim ikonu) | **karar: uygulama kalır** | Yerel `input type="date"`; tasarım biçimi için özel tarih seçici gerekir · **Karar (1 Ara 2026):** tarayıcının tarih alanı kalır; tuval düzeltilir |
| — | Pencere dikey ortalı | — | HizmetEkle #6 · **Düzeltildi (1 Ara 2026)** |

### KategoriEkle

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | İpucunda "Sırayı Hizmetler sayfasında sürükleyerek değiştirebilirsiniz." cümlesi yok | bilinçli | T-43 (7) (kategori sırası sürükleme sonra) |
| — | Pencere dikey ortalı | — | HizmetEkle #6 · **Düzeltildi (1 Ara 2026)** |

### KayitKurulum

Fark yok (G6 kontör şeridi ve G8 logo dışında).

### PersonelBos

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Tablo kolonları Kişi, Çalışma, Hizmetler ve satır oku → Kişi, Online; satır ayrıntıya gitmiyor | bilinçli | T-44 (2) |
| 2 | Boş kartta ikinci buton "Tek başıma çalışıyorum" | bilinçli | T-44 (2) (kurulumun ekip adımı tamam değilken) |

### PersonelEkle

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Verdiği hizmetler" Süre ve Ek ücret kolonlu tablo → süresi altında yazan onay kutusu listesi; ipucu "Özel süre ve ek ücreti ekledikten sonra girersiniz." | bilinçli | T-44 (4) |
| 2 | "Çalıştığı şubeler"de şube adının altında çalışma günleri ("Sal–Cmt") yok | **karar: tasarıma dön** | Belgede yok; şube günleri oturum özetinde yok · **Karar (1 Ara 2026):** şube adının altında çalışma günleri ("Sal–Cmt"), şube saatlerinden · **Düzeltildi (1 Ara 2026)** |
| 3 | Çok şubede saat seçiminin etiketi "Kadıköy çalışma saatleri" → "Çalışma saatleri"; alt bilgideki "Nişantaşı saatleri kaydettikten sonra" notu yok | **karar: tasarıma dön** | `AddStaffDrawer.tsx` çok şubede genel etiket kullanır; ikinci şubenin saatleri için not tasarımda · **Karar (1 Ara 2026):** etikette ilk şubenin adı ve diğer şubelerin saatleri için not · **Düzeltildi (1 Ara 2026)** |
| 4 | Hizmet primi "%22" → "22 %" | **karar: tasarıma dön** | HizmetEkle #5 ile aynı · **Karar (1 Ara 2026):** yüzde işareti başta ("%22") · **Düzeltildi (1 Ara 2026)** |
| 5 | Yan panel 600 px → 560 px | **karar: tasarıma dön** | Ortak `Drawer` genişliği; kayıt yok · **Karar (1 Ara 2026):** Personel ekle yan paneli 600 px · **Düzeltildi (1 Ara 2026)** |

### SubeEkle

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Tek "Adres" alanı → Adres, İlçe, İl | bilinçli | T-42 (7) |
| 2 | "Aboneliğinize 1 ek şube eklenir." bilgi şeridi yok | bilinçli | T-42 (7); ek şube ücreti S-14'e bağlı |
| 3 | Fiyat seçeneği "Kadıköy'den kopyala" → "Kadıköy fiyatlarını kopyala"; seçim kutusunda metin kesiliyor ("kopyala" yarım) | hata | Kesik metin; tasarımdaki kısa metin sığar · **Düzeltildi (1 Ara 2026)** |
| — | Pencere dikey ortalı | — | HizmetEkle #6 · **Düzeltildi (1 Ara 2026)** |

### TabletGenel

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| — | "Hedefin %72'si" yok, gün akışı tam gün | — | GenelBakis #2, #4 ile aynı |

### TakvimBos

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Başlık "Pazartesi kapalısınız", metin "Bu gün çalışma saati yok…" → "Pazartesi çalışma saati yok", "Bu gün için şube veya personel saati girilmemiş…" | **karar: uygulama kalır** | Gün kapalı değil, yalnız saat girilmemiş (`CalendarPage.tsx`); tasarım metni kapalı günle karışıyor (TakvimKapali ayrı) · **Karar (1 Ara 2026):** "Pazartesi çalışma saati yok" kalır (gün kapalı değil); tuval düzeltilir |
| 2 | Tarih gezinme satırı (Bugün, oklar, Kapıda sıra, Gün/Hafta) görünüyor | bilinçli | TakvimKapali #4 kararı (gezinme satırı kalır) |
| 3 | Tarih "Pazartesi, 24 Kasım" → "Pazartesi, 23 Kasım 2026" | bilinçli | 24 Kasım 2026 salı; görüntü pazartesi 23 Kasım ile çekildi (T-58 (10) ile aynı tarih hatası) |

### TekrarIptal

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Özet satırında tekrar sıklığı "her 4 haftada bir" yok | bilinçli | T-54 (6) (sıklık sözleşmede yok) |
| 2 | "Bu ve sonraki" ipucu "25 Kasım'dan itibaren 3 randevu" → "Bu tarihten itibaren" | bilinçli | T-54 (7) (sayı sözleşmede yok) |
| 3 | Ayrı "Boşalan saat bekleme listesine teklif edilsin" anahtarı; "Müşteriye bildir" açıklaması "İptal mesajı müşteriye SMS ile gönderilir." | bilinçli | T-98 (6) |
| 4 | Pencere ~560 px → 480 px; dikey ortalı | **karar: tasarıma dön** | HizmetEkle #6 · **Karar (1 Ara 2026):** üstten 72 px, 560 px · **Düzeltildi (1 Ara 2026)** |

### Ek özet

- Eklenen ekran: 14 (Durumlar çekilmedi); farksız: KayitKurulum.
- Fark: 36 (bilinçli 16, hata 5, belirsiz 14, kararı verilmiş 1: Giris #1 = Kayit #2).
- Hatalar: Giris koyu dekor tonları, GirisKod "Geri" hizası, IzinEkle'de randevulara bağlantı yok ve iyelik eki eksik, SubeEkle'de kesik seçenek metni.
- Belirsizlerin ortak olanı: pencerelerin dikey ortalanması ve genişliği (HizmetEkle #6), yüzde işaretinin yeri (HizmetEkle #5).

## Özet

- Ekran: 25; farksız (yalnız Genel farklar): 1 (PaketlerBos).
- Genel bölüm: 10 fark (bilinçli 7, hata 1, belirsiz 2).
- Ekran tabloları: 93 fark (bilinçli 60, hata 13, belirsiz 20).
- Toplam: 103 fark (bilinçli 67, hata 14, belirsiz 22).
- Öne çıkan hatalar: zil butonu çerçevesiz (G7); Personel görüntüsü yanlış durumda ve dolu hâlde "string" başlığı, bozuk istatistik hizası, boş hâlsiz "Verdiği hizmetler", başıboş "Çalışma: Saat girilmedi"; PersonelRolu'da "Randevu ekle" yok ve saat sabit değil; RandevuPanel test notunda sağlık ifadesi; RandevuOnayli'de tutarsız "Ödemeler" kartı; Musteriler satır oku; arama kutusunda temizle butonu; TakvimKapali şerit tonu ve gerekçe cümlesi.
