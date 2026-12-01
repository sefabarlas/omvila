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
| G7 | Bildirim zili beyaz çerçeveli kare buton → çerçevesiz düz ikon | hata | Hiçbir belgede kayıtlı değil; tasarımda her ekranda çerçeveli |
| G8 | Kenar menü logosu (amblem + OMVILA yazısı) tasarımdan belirgin küçük | **karar: tasarıma dön** | Belgede yok; bilinçli küçültme mi doğrulanmalı · **Karar (1 Ara 2026):** logo tasarım boyutuna büyür (ortak Sidebar) |
| G9 | Tam sayfa görüntülerde kenar menü ve modal örtüsü 900 px'te (tablette 768/1024 px) kesiliyor; altı açık zemin (OdemeAl, RandevuOnayli, YeniRandevu, TabletTakvim, TabletDikeyTakvim, TakvimSaltOkunur, TakvimSurukle) | **karar: yeni çözüm** | Büyük olasılıkla `100vh` sabit öğenin tam sayfa çekimdeki görüntüsü; gerçek kaydırmada sorun olmadığı doğrulanmalı · **Karar (1 Ara 2026):** gerçek tarayıcıda kaydırılıp doğrulanır; sorun gerçekse kod, değilse görüntü yöntemi düzeltilir |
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
| 5 | Etiketlerde "Paketli" ve "Ürün tercihi var" yok (müşterinin etkin Fön paketi varken) | **karar: tasarıma dön** | T-46 (4) sistem etiketleri yalnız Yeni/Düzenli/gelmedi; "Paketi olan" süzgeci T-99 (2) ile açıldı ama etiket eklenmedi · **Karar (1 Ara 2026):** "Paketli" ve "Ürün tercihi var" sistem etiketleri eklenir |
| 6 | Sekme sayı rozetleri (12, 2, 3) yok | bilinçli | T-99 (2) |
| 7 | Notlar: "Not ekle" ve yazar · tarih satırı yok | bilinçli | T-57 (6), T-111 (3) |
| 8 | Paketten düşülen seans "Fön (paket) · 0 ₺" yerine "Fön · 350 ₺" | **karar: tasarıma dön** | Demo verisi mi, paket kullanımının satırda gösterilmemesi mi doğrulanmalı · **Karar (1 Ara 2026):** paketten düşülen seans "(paket) · 0 ₺" |
| 9 | Personel sütununda tam ad ("Defne Kaya"; tasarımda yalnız ad) | **karar: uygulama kalır** | Belgede yok · **Karar (1 Ara 2026):** personel sütununda ad soyad |
| 10 | Tarih "21 Ekim 14:00" (tasarım "21 Eki") | bilinçli | T-57 (4) (ui-web'de kısa ay biçimi yok) |

### MusteriSil

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Uyarı ikonu üçgen → daire içinde çarpı (ortak Banner hata varyantı) | **karar: tasarıma dön** | Belgede yok; Durumlar.png deseniyle karar verilmeli · **Karar (1 Ara 2026):** şerit ikonu duruma göre (silme üçgen) |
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
| 6 | Satır sonundaki ">" oku yok | hata | Belgede yok; satırın açılabilir olduğunu gösteren tasarım öğesi |
| 7 | "Paketli" etiketi hiçbir satırda yok | **karar: tasarıma dön** | MusteriKarti #5 ile aynı · **Karar (1 Ara 2026):** listede "Paketli" etiketi |
| 8 | Son ziyarette "Bugün (gelmedi)" eki yok, yalnız "Bugün" | **karar: tasarıma dön** | Belgede yok · **Karar (1 Ara 2026):** "Bugün (gelmedi)" eki |
| 9 | Tarih biçimi "21 Ekim", "12 Aralık 11:00", "06.01.2027 10:00" (tasarım "21 Eki", "12 Ara", "6 Oca") | bilinçli | T-57 (4) |

### MusterilerAramaYok

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Dolu arama kutusunda temizle (×) butonu ve marka renkli çerçeve yok | hata | Belgede yok |
| 2 | Açıklamada seçili filtre adı kalın değil ("Seçili filtre: **Paketi olan**") | hata | Belgede yok (küçük) |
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
| 4 | Tabloda "İşlemler" sütun başlığı (tasarımda boş) | **karar: tasarıma dön** | Belgede yok (erişilebilirlik için olabilir) · **Karar (1 Ara 2026):** görünen başlık boş, yalnız ekran okuyucu metni |

### PaketlerBos

Fark yok (yalnız Genel farklar).

### Personel

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Görüntü tek kişilik (PersonelBos) hâlde ve kısıtlı menüyle (Bekleme listesi, Kasa, Değerlendirmeler, Paketler yok) alınmış; dört kişilik tasarımla karşılaştırılamıyor | hata | e2e görüntüsü yanlış durum/oturumla (`web/salon-panel/e2e/ekranlar.e2e.ts:81`); dolu hâl yalnız PersonelGoogle.png'de |
| 2 | (PersonelGoogle.png) Kart istatistiklerinde "—" değeri etiketin yanına kaymış, "Bu ay prim" değeri alt satırda; tasarımdaki etiket-üstte/değer-altta hizası bozuk | hata | Düzen hatası |
| 3 | (PersonelGoogle.png) "Bu hafta", "Doluluk", prim değerleri "—" | **karar: tasarıma dön** | T-44 (1) "D2+ ile dolar" demişti; Dilim 6'da rapor/prim verisi var (T-120) · **Karar (1 Ara 2026):** Bu hafta, Doluluk, prim gerçek veriye bağlanır |
| 4 | (PersonelGoogle.png) Başlık "string · çalışma saatleri" | hata | Prism örnek değeri ekranda; test verisi veya ad okunan alan yanlış |
| 5 | (PersonelGoogle.png) "Verdiği hizmetler" kartı boş ve boş hâli yok | hata | AGENTS.md: "her listenin boş hâli vardır" |
| 6 | (PersonelGoogle.png) Sayfa altında başıboş "Çalışma: Saat girilmedi" metni | hata | Tasarımda yok |
| 7 | (PersonelGoogle.png) "Takvim rengi" göstergesi yok | **karar: tasarıma dön** | Belgede yok · **Karar (1 Ara 2026):** takvim rengi göstergesi eklenir |
| 8 | Satır başı "Düzenle" yerine düzenlenebilir gün satırları + "Saatleri kaydet" + çoklu aralık açıklaması | bilinçli | T-44 (3) |
| 9 | "Kasım primi" → "Bu ay prim" | bilinçli | T-44 (1) |
| 10 | Google Takvim kartında e-posta maskeli ("el***@gmail.com") | **karar: tasarıma dön** | Belgede yok (gizlilik kararı olabilir; T-127 (3) yalnız kartın yerini anlatıyor) · **Karar (1 Ara 2026):** Google Takvim kartında tam e-posta (maske sunucudaysa sözleşme/uç da değişir) |

### PersonelRolu

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Üst barda "Randevu ekle" yok | hata | T-45 (2) "Randevu ekle eylemi D2'de"; roller-yetkiler.md `appointment.create` personelde "K (kendine)" |
| 2 | "Bu rolde"de "Müşteri telefonları maskelidir" satırı yok | bilinçli | T-45 (3) |
| 3 | Bento 0/— ve "Bugün randevunuz yok" (tasarımda dolu liste) | bilinçli | T-54 (1) (kişisel özet takvim verisine bağlanmadı), T-45 (2) |
| 4 | Tarih "Pazartesi, 30 Kasım" (diğer görüntüler 25 Kasım): bu görüntüde saat sabitlenmemiş | hata | Test kurulumu; görüntü günden güne değişir |

### RandevuOnayli

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Panel daha geniş | bilinçli | dilim-03 karşılaştırma (RandevuPanel ile aynı bileşen) |
| 2 | Panel başlığı büyük ve kalın (tasarımda küçük bağlam satırı) | **karar: tasarıma dön** | Belgede yok · **Karar (1 Ara 2026):** yan panelde küçük bağlam satırı |
| 3 | "4 HAFTADA BİR" → "TEKRARLAYAN" | bilinçli | T-54 (6) |
| 4 | "Hizmet ekle" ve "Müşteriye SMS gönder" yok | bilinçli | T-54 (6) |
| 5 | Alt butonlarda "Tamamla ve ödeme al" yok; "Geldi" tek, dar, sağda | bilinçli | T-97 (1) (Tamamla yalnız Geldi durumunda) |
| 6 | Henüz gelmemiş onaylı randevuda "Ödemeler · Kapora · Nakit · 17:15 · 450 ₺ iade edildi" kartı | hata | Tutarsız test verisi (kapora nakit, iade, gelecek saat); tasarımda yok |

### RandevuPanel

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Süre "1 sa", başlıkta "· Online", panel geniş | bilinçli | dilim-03 karşılaştırma |
| 2 | Panel başlığı büyük ve kalın | **karar: tasarıma dön** | RandevuOnayli #2 ile aynı · **Karar (1 Ara 2026):** yan panelde küçük bağlam satırı |
| 3 | Müşteri notu test verisinde "Hassas cildim var, kokusuz ürün tercih ederim." | hata | Ürün kuralı 4 (sağlık verisi yok); tasarım "Parfümsüz ürün tercih ediyorum." |
| 4 | Geçmişte "İşletmeye bildirim gönderildi" satırı yok | **karar: tasarıma dön** | Demo verisi mi, olay listede mi gösterilmiyor doğrulanmalı · **Karar (1 Ara 2026):** "İşletmeye bildirim gönderildi" geçmişte gösterilir; yoksa eklenir |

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
| 2 | Şerit nötr gri + takvim-kapalı ikonu yerine mavi bilgi şeridi; "Pazar haftalık kapalı gün." gerekçe cümlesi yok | hata | Belgede yok; tasarımda ton ve metin farklı |
| 3 | "Randevu ekle" etkin (tasarımda pasif) | **karar: yeni çözüm** | Belgede yok; çalışma saati dışı onay akışıyla (panel kuralı) etkin bırakılmış olabilir · **Karar (1 Ara 2026):** kapalı günde "Randevu ekle" pasif |
| 4 | Tarih gezinme satırı (Bugün, oklar, Kapıda sıra, Gün/Hafta) görünüyor (tasarımda yok) | **karar: uygulama kalır** | Belgede yok; başka güne geçmek için gerekli olabilir · **Karar (1 Ara 2026):** kapalı günde tarih gezinme satırı kalır; tasarıma eklenir |

### TakvimSaltOkunur

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Şerit metnine "elle SMS" ve "Var olan randevuların hatırlatmaları gider." eklendi; pasif butonun yanında neden yazıyor | bilinçli | T-125 (7), T-58 (1); dilim-06 kaydı |
| 2 | Şerit ikonu kilit yerine daire içinde çarpı | **karar: tasarıma dön** | MusteriSil #1 ile aynı (ortak Banner hata varyantı) · **Karar (1 Ara 2026):** salt okunur şeridinde kilit ikonu |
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
| 2 | Darlık yüzünden hizmet çipleri iki satıra kayıyor, içerik kaydırılıyor ve "Müşteriye SMS gönder" ilk görünümde kesik | **karar: tasarıma dön** | Genişlik bilinçli, sonucu (900 px yükseklikte kaydırma) değerlendirilmeli · **Karar (1 Ara 2026):** Yeni randevu penceresi tasarım genişliğinde, kaydırmasız |
| 2b | Başlığın yanında tarih alanı | bilinçli | T-58 (4) |
| 3 | "Akşam" saat grubu ve "Listede olmayan saat" | bilinçli | T-58 (4) |
| 4 | Not yer tutucusu "Yalnız ekip görür" + "Sağlık bilgisi yazmayın." | bilinçli | T-58 (6) |
| 5 | Seçili saat koyu (siyaha yakın) zeminde; tasarımda marka petrol | **karar: tasarıma dön** | Belgede yok; panel radyo grubu T-58 (4) · **Karar (1 Ara 2026):** seçili saat marka petrol |
| 6 | Süre "1 sa 30 dk" (tasarım "90 dk") | bilinçli | dilim-03 karşılaştırma (uygulamanın ortak süre biçimi) |

## Özet

- Ekran: 25; farksız (yalnız Genel farklar): 1 (PaketlerBos).
- Genel bölüm: 10 fark (bilinçli 7, hata 1, belirsiz 2).
- Ekran tabloları: 93 fark (bilinçli 60, hata 13, belirsiz 20).
- Toplam: 103 fark (bilinçli 67, hata 14, belirsiz 22).
- Öne çıkan hatalar: zil butonu çerçevesiz (G7); Personel görüntüsü yanlış durumda ve dolu hâlde "string" başlığı, bozuk istatistik hizası, boş hâlsiz "Verdiği hizmetler", başıboş "Çalışma: Saat girilmedi"; PersonelRolu'da "Randevu ekle" yok ve saat sabit değil; RandevuPanel test notunda sağlık ifadesi; RandevuOnayli'de tutarsız "Ödemeler" kartı; Musteriler satır oku; arama kutusunda temizle butonu; TakvimKapali şerit tonu ve gerekçe cümlesi.
