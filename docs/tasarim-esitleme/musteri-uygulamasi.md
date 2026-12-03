# Müşteri uygulaması: tasarım ↔ golden farkları

Karşılaştırma: `design/ekranlar/musteri-uygulamasi/<Ad>.png` (açık; gerektiğinde `<Ad>Koyu.png`) ↔ `mobile/musteri/test/goldens/goldens/macos/<ad>.png` (açık | koyu | 1.3×). Sabit saat `test/helpers/fixtures.dart`: `2026-11-24T17:30:00Z` (Salı 24 Kasım, 20:30 İstanbul). Tasarımdaki "26 Kas Çar" / "3 Ara Çar" gibi gün adları takvimle uyuşmuyor; golden doğru gün adını yazıyor, bu fark sayılmadı.

Fark sayılmayanlar: durum çubuğu ve cihaz çerçevesinin olmaması; demo verisi (salon ve kişi adları, satır sayısı, "Bakım" kategorisi, zil noktası); kök gezgini olmadan çizilen ekranlarda geri okunun olmaması ve alt sayfaların tutamaçsız ve karartmasız, doğrudan çizilmesi (harness); golden'ın 874 px'te kesilmesi; seçili/boş durum farkı (ör. golden'da OTP kutuları boş, Değerlendir'de puan seçilmemiş, İptal'de neden seçilmemiş).

### Ortak (birden çok ekranda)

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| O1 | Detay ve akış ekranlarının başlıkları tasarımda ExtraBold (800), sıkı harf aralıklı ve kimi ekranda yaklaşık 28 px. Uygulamada `baslik1` 24 px/700. Fark belirgin olanlar: BeklemeDoldu, BeklemeTeklif, BeklemeKatil, Degerlendir, HesapSil, HesapSilindi, Iptal, ErteleKapali, YRHavale. `buyukBaslik` kullanan ekranlar (Bildirimler, Geçmiş, Ne zaman?, Kimden olsun?, Hangi salon?) tasarımla aynı. | **karar: tasarıma dön** | Tasarım sistemi (`design/tasarim-sistemleri/mobil/tokens.json`: baslik-1 24/700, baslik-2 20/600; README §47) uygulamayla aynı. Ekran PNG'leri ise daha kalın ve büyük çiziyor. Tasarım içi çelişki olduğu için ürün sahibine sorulmalı. T-115 (10) YRHavale'yi `baslik-1`'e getirmişti. · **Karar (1 Ara 2026):** ekran tasarımı esas: başlık tokenları ekranlara göre büyür (tasarım sistemi değişir; ayrı PR, ürün sahibi onayıyla) · **Düzeltildi (2 Ara 2026):** `baslik-1` 28/34/800/-0.03em (tam sayfa: BeklemeDoldu, BeklemeTeklif, Degerlendir, HesapSil, HesapSilindi, YRHavale); alt sayfalar (Iptal, ErteleKapali, BeklemeKatil) yeni `alt-sayfa-basligi` 24/30/800/-0.02em |
| O2 | Boş durum ve kart başlıkları ("Bildiriminiz yok", "Henüz geçmiş randevunuz yok", "Ödeme kaydı yok", "Henüz paketiniz yok", "Yaklaşan randevunuz yok", MainBos "İlk randevunuzu alın", YRSalonBos "Henüz bir salonunuz yok") tasarımda ExtraBold. Uygulamada 600–700. | **karar: tasarıma dön** | O1 ile aynı token/ekran çelişkisi (README §50: bölüm başlıkları 18px ExtraBold). · **Karar (1 Ara 2026):** ekran tasarımı esas: boş durum ve kart başlıkları ExtraBold (web ve mobil boş durum başlıkları dahil) · **Düzeltildi (2 Ara 2026):** boş durumlar ve Yaklaşan randevunuz yok kartı yeni `bos-durum-basligi` 22/28/800/-0.02em; MainBos ve YRSalonBos kart başlığı `alt-sayfa-basligi` 24/800 |
| O3 | Kapat (X) düğmesi tasarımda köşeleri yuvarlatılmış kare ve `zemin-ikincil` zeminli. Uygulamada Bekleme ekranlarında yuvarlak, Değerlendir'de zeminsiz. | hata | dilim-05-tasarim-karsilastirma.md Değerlendir satırında "Kapat düğmesi zeminsiz" yazıyor ama buna dair bir karar yok. · **Düzeltildi (1 Ara 2026):** Bekleme ekranlarında ve Değerlendir'de `KapatDugmesi` (44 px, `kose-md`, `zemin-ikincil`; `lib/shared/widgets/kapat_dugmesi.dart`). Başlıklı akış ekranlarındaki X tasarımdaki gibi zeminsiz kaldı |

### Acilis
Fark yok.

### BeklemeDoldu
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "15 dakikalık süre geçti" → "ayrılan süre geçti" | bilinçli | T-100 (3), T-112 (8): tutma süresi sözleşmede yok |
| 2 | Kart alt metni "Cuma ve cumartesi öğleden sonra · Masaj" → "Yeni bir saat boşalınca tekrar haber vereceğiz · Masaj" | bilinçli | T-112 (9): teklif, bekleme tercihini taşımıyor |
| 3 | "Bir sonraki boşalmada haber ver" anahtar kartı yok | bilinçli | T-112 (9): sözleşmede uç yok; dilim-05 karşılaştırma |

### BeklemeKatil
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Bilgi kutusundaki "Saat **15 dakika** sizin için tutulur" → "Saat kısa bir süre sizin için tutulur; süreyi mesajda görürsünüz. Gün veya saat seçmezseniz hepsi uyar sayılır." | bilinçli | T-112 (8) |
| 2 | Fazladan "Başka personel de olur" anahtarı | bilinçli | T-112 (8), T-100 (2): tek kişi seçildiğinde görünür |
| 3 | Gün çipleri 4 yerine 7 (bugünden itibaren 7 gün) | bilinçli | T-112 (8) |

### BeklemeTeklif
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Hizmet süresi "Masaj · 60 dk" → "Masaj · 1 sa" | **karar: uygulama kalır** | Ortak `formatDuration` biçimi. Tasarım başka yerlerde "1 sa 15 dk" yazıyor, buradaki "60 dk" tutarsız. Küçük. · **Karar (1 Ara 2026):** "1 sa" ortak biçim kalır; tasarım düzeltilir |
| 2 | İlerleme çubuğu açılışta tam dolu | bilinçli | T-100 (4); dilim-05 karşılaştırma |
| 3 | Özet tablosunda satır ayırıcıları tasarımda içten girintili, uygulamada kart kenarından kenarına | hata | Küçük görsel fark; belgede karar yok · **Düzeltildi (1 Ara 2026):** `GrupKarti(ayirici: GrupAyirici.icten)`: ayırıcılar iki yandan 16 px girintili |

### BildirimIzni
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Örnek bildirimde "Yarın 14:30 Kuaför Defne'de" → "Yarın 14:30'da Kuaför Defne'de" | bilinçli | dilim-05 karşılaştırma: "dilbilgisi düzeltmesiyle" |

### Bildirimler
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "15 dakika içinde onaylarsanız sizin." → "Saat kısa süre sizin için tutuluyor." | bilinçli | T-112 (8); dilim-05 karşılaştırma |

### BildirimlerBos
Fark yok (yalnız O2).

### Degerlendir
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Salon avatarı kum → nane | bilinçli | T-115 (3): ton addan ya da kapak eşlemesinden |

Ayrıca O1 (başlık) ve O3 (kapat düğmesi). Golden yalnız puansız durumu çiziyor; tasarımdaki "4 yıldız · Çok iyi" durumu golden'da yok.

### Durumlar
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Saat az önce doldu" kutu deseni (saat çipleriyle) yok | bilinçli | T-115 (11): YROnay'da satır içi uyarı ve saat çipleri |
| 2 | "Kapora gelmedi" kutu deseni yok | bilinçli | T-115 (11): randevunun İptal durumu olarak gösteriliyor |
| 3 | Bağlantı geçersiz deseni: "Bu randevu bulunamadı / Bağlantının süresi dolmuş ya da randevu iptal edilmiş olabilir." → "Bu bağlantı geçersiz / Bağlantı yanlış yazılmış ya da salon bağlantısını değiştirmiş olabilir…" | **karar: yeni çözüm** | T-106 (6) ve T-108 (7): /r/ 404 için de "Bu bağlantı geçersiz" deniyor. Tasarımdaki randevuya özel metin hiç kullanılmıyor. · **Karar (1 Ara 2026):** salon bağlantısı için uygulamadaki metin, randevu bağlantısı için tasarımdaki metin; tasarıma salon varyantı eklenir · **Düzeltildi (1 Ara 2026):** `BaglantiGecersizKarti`/`BaglantiGecersizEkrani` `BaglantiTuru` alır; `/r/{code}` 404 → "Bu randevu bulunamadı / Bağlantının süresi dolmuş ya da randevu iptal edilmiş olabilir." (`KodluRandevuEkrani`); salon bağlantısı, tanımsız adres ve `/d/` değerlendirme bağlantısı "Bu bağlantı geçersiz" kalır; golden `baglanti_gecersiz_randevu` |
| 4 | Online randevu kapalı kutusundaki "Salonu ara" düğmesi tasarımda nötr dolgulu (ikincil), uygulamada beyaz yüzey zeminli | hata | T-115 (1): ikincil buton `zemin-ikincil` dolu · **Düzeltildi (1 Ara 2026):** "Salonu ara" `zemin-ikincil` dolgulu |

### ErteleKapali
Fark yok.

### Gecmis
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Salon avatarları tasarımda nötr gri, uygulamada addan renkli (nane, mercan) | bilinçli | T-115 (3) |

### GecmisBos
Fark yok (yalnız O2).

### Giris
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "aydınlatma metnini" altı çizili bağlantı değil, düz metin | bilinçli | T-106 (5): `PRIVACY_NOTICE_URL` tanımsızken düz metin; mobil yayında tanımlı (T-154 (6)) |
| 2 | Logodaki "OMVILA" yazısı tasarımda koyu petrol, uygulamada açık marka yeşili | hata | Küçük; yanlış semantik token gibi görünüyor · **Düzeltildi (1 Ara 2026):** kelime markası açık temada `blok-marka`, koyu temada `metin` (GirisKoyu.png) |

### GirisKod
Fark yok.

### HesapSil
Fark yok (yalnız O1). "Salonlara iptal bildirimi gider." var (T-112 (7)).

### HesapSilindi
Fark yok (yalnız O1).

### Iptal
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Hastayım" → "Rahatsızlandım" | bilinçli | T-108 (4), T-101 (4) |
| 2 | Kapora uyarısı tasarımda ikonsuz, uyarı renginde ve kalın yazılı. Uygulamada ⓘ ikonlu, normal ağırlıkta, gövde rengine yakın. | hata | Küçük görsel fark; belgede karar yok · **Düzeltildi (1 Ara 2026):** `BilgiKutusu` ikonsuz (`ikon: null`), `uyari` renginde, 600 ağırlık |

### Izinler
Fark yok.

### Main
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Zil düğmesinin zemini açık temada tasarımda `zemin-ikincil` (gri), uygulamada beyaz yüzey. MainBos, MainYaklasanYok, MainBildirimKapali ve main_yukleniyor'da da aynı. | hata | Küçük; koyu temada tasarımla aynı · **Düzeltildi (1 Ara 2026):** zil açık temada `zemin-ikincil`, koyu temada `zemin-yukseltilmis` (bütün Main hâllerinde) |
| 2 | Açık temada "Yol tarifi" düğmesi tasarımda beyaz, uygulamada kum (krem) zeminli | **karar: tasarıma dön** | dilim-05 karşılaştırmada "≈" diye not edilmiş, karar yok · **Karar (1 Ara 2026):** "Yol tarifi" açık temada beyaz zemin · **Düzeltildi (1 Ara 2026):** açık temada `zemin-yukseltilmis` (beyaz), koyu temada değişmedi |

### MainBildirimKapali
Fark yok (yalnız Main #1).

### MainBos
Fark yok (yalnız O2 ve Main #1).

### MainYaklasanYok
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Fazladan "Geçmiş randevular" bağlantısı | bilinçli | T-108 (5) |

### Odemelerim
Fark yok.

### OdemelerimBos
Fark yok (yalnız O2).

### Paketler
Fark yok.

### PaketlerBos
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "kalan seanslarınızı ve son kullanma tarihini" → "kalan seanslarınızı ve paketin bitiş gününü" | **karar: uygulama kalır** | Tasarım metninden sapma, belgede karar yok (`lib/features/wallet/presentation/paketler_ekrani.dart:42`) · **Karar (1 Ara 2026):** uygulama metni kalır; "son kullanma tarihi" ödeme taramasında (`scripts/check_no_payments.py`) kart formu izi sayılır. Tuval metni buna göre düzeltilir |
| 2 | Bilgi kartındaki ⓘ ikonu tasarımda çıplak, uygulamada kutulu (dolu Paketler ekranındaki desen) | **karar: uygulama kalır** | Küçük; tasarımın iki ekranı birbirini tutmuyor · **Karar (1 Ara 2026):** kutulu ikon kalır (dolu Paketler ile aynı) |

### Profil
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Fazladan "Profil" büyük başlığı | bilinçli | T-112 (2) |
| 2 | Menü alt metni "Ad, e-posta, dil" → "Ad ve e-posta" | bilinçli | T-112 (2), T-101 (2): dil seçimi yok |
| 3 | Menü satırları arasında ayırıcı çizgiler var (tasarımda yok) | hata | Küçük görsel fark · **Düzeltildi (1 Ara 2026):** `GrupKarti(ayirici: GrupAyirici.yok)` |

### ProfilDuzenle
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Dil" (Türkçe/English) segmenti yok | bilinçli | T-101 (2), T-112 (2) |

### RandevuDetay
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Koyu kart üstündeki "Onaylandı" tasarımda nane dolgulu, noktasız hap. Uygulamada beyaz zeminli, noktalı standart durum rozeti. | hata | dilim-05 bu ekranı ✓ saymış ama görsel fark var. T-115 (10)'daki `blok-marka-hap` tokenı bu iş için uygun. · **Düzeltildi (1 Ara 2026):** Onaylandı durumunda `blok-marka-hap` / `blok-marka-hap-metin` noktasız hap; diğer durumlar standart rozetle (rengi durumu anlatır) |
| 2 | Salon avatarı kum → nane | bilinçli | T-115 (3) |

### RandevuErtele
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Saat ızgarasının üstünde tasarımda seçili günün adı ("Cuma 28 Kasım") var. Uygulamada dönem grupları ("Öğleden sonra", "Akşam") var. | **karar: uygulama kalır** | Ortak `SaatSecimi`; YRSaat tasarımı dönem gruplu. İki tasarım ekranı birbirini tutmuyor. · **Karar (1 Ara 2026):** dönem grupları kalır (randevu alma ile tutarlı) |
| 2 | Bilgi kutusunda "**12 saat**" kalın değil | hata | Küçük · **Düzeltildi (1 Ara 2026):** `BilgiKutusu.kalinParca`: süre (`rescheduleDeadlineUtc`'den) kalın |

### YRBasari
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Bir gün ve iki saat önce hatırlatacağız." → "Randevudan önce size hatırlatma göndereceğiz." | bilinçli | T-108 (1): süreler katalogda yok |
| 2 | Kartta tutar ("500 ₺ salonda") ile "İptal et" / "Takvime ekle" tasarımda tek satırda. Uygulamada eylemler 1×'te de alt satırda. | hata | `packages/omvila_ui` `RandevuKarti` eylemleri her zaman ayrı `Wrap` satırına koyuyor. T-115 yalnız ≥ 1.2× yazıda alta almayı kararlaştırmış. · **Düzeltildi (1 Ara 2026):** `RandevuKarti` (omvila_ui) tutar ve eylemleri 1×'te tek satıra koyar, ≥ 1.2× yazıda eylemler alta iner; YRBasari'da eylemler sıkı (14 px), kart kenar boşluğu 16 px (tasarımdaki gibi) |

### YRHavale
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Bilgi kutusundaki "2 saat içinde gelmezse" → "Süre içinde gelmezse" | bilinçli | T-108 (1) |

### YRHizmet
Fark yok ("Bakım" çipinin olmaması test verisinden).

### YROnay
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Kapora metni: "havaleyi **2 saat** içinde" → "belirtilen süre içinde", ayrıca "Kesin tutar randevu oluşunca gösterilir." eklendi | bilinçli | T-108 (1) |
| 2 | Kapora kutusundaki "İptal 24, saat değişikliği 12 saat öncesine kadar." satırı (saat ikonlu) yok | bilinçli | T-108 (1): süreler katalogda yok |
| 3 | Kapora kutusunda tutar ("150 ₺") tasarımda büyük ve ExtraBold, uygulamada normal ağırlık | hata | Küçük · **Düzeltildi (1 Ara 2026):** tutar `baslik-1` 800 ağırlık |
| 4 | "Kuaför Defne'nin IBAN bilgisini" → "Kuaför Defne salonunun IBAN bilgisini" | **karar: tasarıma dön** | Ek uyumundan kaçınmak için olabilir; belgelenmemiş · **Karar (1 Ara 2026):** ada doğrudan iyelik eki ("Kuaför Defne'nin"); özel ad ek yardımcısı yazılır · **Düzeltildi (1 Ara 2026):** önceki bir PR'da yapılmış (`withGenitive`); golden "Kuaför Defne'nin" yazıyor |

### YRPersonel
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Personel alt metnindeki "· son randevunuz onunla" ipucu yok | **karar: tasarıma dön** | Ne kodda ne belgede var. Son personel verisi gerekiyor (`meListBrands` ya da katalog); ürün sahibine sorulmalı. · **Karar (1 Ara 2026):** "· son randevunuz onunla" ipucu; sözleşmeye son personel bilgisi eklenir (önce sözleşme; ayrı iş) · **Düzeltildi (1 Ara 2026):** `MeBrand.lastStaffId` ile "· son randevunuz onunla" ipucu (#203, `personel_ekrani.dart`) |

### YRSaat
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | 17:30 "Öğleden sonra" yerine ayrı "Akşam" grubunda | bilinçli | dilim-05 karşılaştırma: `SaatIzgarasi` dönem eşiği |

### YRSalonBos
Fark yok (yalnız O2).

### YRSalon (tasarım) ↔ salon_secimi (golden)
Görevde "YRSalon için golden yok" deniyor, ama dilim-05-tasarim-karsilastirma.md YRSalon'u `salon_secimi` golden'ıyla eşliyor. Karşılaştırma bu golden'la yapıldı.

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "son ziyaret 12 Kas" → "son ziyaret 12 Kasım" (uzun ay adı) | hata | Küçük; tasarım kısa biçim kullanıyor · **Düzeltildi (1 Ara 2026):** önceki bir PR'da yapılmış (kısa ay adı; `salon_ve_bildirim_test.dart`) |

Not: "Fön paketiniz var" rozeti (T-106 (8)) test verisinde paket olmadığı için golden'da görünmüyor, bu yüzden doğrulanamadı. Avatar tonları kapak eşlemesine göre (T-115 (3)), demo verisi.

### Tasarımda karşılığı olmayan golden'lar

| Golden | Yeni ekran mı, varyant mı | Not |
|---|---|---|
| baglanti_gecersiz | Varyant | Durumlar.png'deki "Bağlantı geçersiz" deseninin tam ekran kullanımı (T-106 (6): bilinmeyen salon bağlantısı ve tanımsız adres). Metin Durumlar #3'teki gibi. |
| main_yukleniyor | Varyant (yükleniyor durumu) | Tasarımda yükleniyor ekranı yok. Başlık ve zil görünüyor, selamlama yok. Ortada yalnız küçük bir yükleniyor noktası var (golden ilk karede durduğu için). Tasarım sisteminde `Skeleton` bileşeni var; iskelet mi döndürücü mü olacağı ürün sahibine sorulabilir (belirsiz, küçük). Zil zemini Main #1'deki gibi. |
| salon_secimi | Tasarımdaki YRSalon'un golden'ı | Yukarıda karşılaştırıldı. |
| yr_basari_onay_bekliyor | Varyant | YRBasari'nın Onay bekliyor hâli: "Talebiniz alındı", kum saati ikonu, "Onay bekliyor" rozeti (T-108 (2): tasarımda yalnız onaylı hâl vardı). YRBasari #2'deki kart düzeni farkı burada da var. |

## Özet

- Karşılaştırılan çift: 37 (YRSalon ↔ salon_secimi dahil 38 tasarım ekranı); ayrıca 3 eşsiz golden incelendi.
- Ekran özgü farkı olmayan ekran: 15 (Acilis, BildirimlerBos, ErteleKapali, GecmisBos, GirisKod, HesapSil, HesapSilindi, Izinler, MainBildirimKapali, MainBos, Odemelerim, OdemelerimBos, Paketler, YRHizmet, YRSalonBos). Bunların bir kısmında yalnız ortak O1, O2 ya da Main #1 farkı var.
- Toplam fark: 48 (3 ortak ve 45 ekrana özgü).
  - **bilinçli: 25.** T-100, T-101, T-106, T-108, T-112 ve T-115 ile dilim-05 karşılaştırma belgesine dayanıyor.
  - **hata: 13.** Hepsi küçük görsel ya da metin farkı. Önemlileri: YRBasari kartında eylem satırı, RandevuDetay durum hapı, kapat düğmesi şekli (O3), PaketlerBos metni, Main zil zemini, Durumlar'da "Salonu ara" zemini.
  - **belirsiz: 10.** En geniş etkili olanı O1/O2: ekran PNG'lerindeki başlık ağırlığı ve boyutu tasarım sistemi tokenlarıyla çelişiyor. Diğerleri: "son randevunuz onunla" ipucu, Ertele'de gün başlığı ile dönem grupları, randevuya özel "Bu randevu bulunamadı" metni, "Yol tarifi" zemini, "60 dk"/"1 sa", YROnay iyelik eki, PaketlerBos ikon kutusu.
- Kural ihlali (AGENTS.md: hex, ödeme, ünlem, "lütfen" vb.) görülmedi.
