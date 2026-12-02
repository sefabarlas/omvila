# OMVILA İşletme: tasarım ve golden farkları

Kaynak: `design/ekranlar/isletme-uygulamasi/*.png` (açık; şüpheli yerlerde `*Koyu.png`) ve `mobile/isletme/test/goldens/macos/*.png` (açık / koyu / 1.3×). Durum çubuğu, cihaz çerçevesi, demo verisi (ad, tarih, sayılar, sabit saat Çarşamba 25 Kasım) ve golden'ın başlangıç durumu (boş kod, boş form) fark sayılmadı.

**Golden'ı olmayan tasarım ekranı yok.** Tasarım klasöründeki 28 açık ekranın hepsi çiftlerde var; koyu varyantlar (`*Koyu.png`) golden'ın ortadaki koyu panelinde karşılanıyor.

Golden kurgusundan gelen, uygulama farkı olmayan durumlar (tabloya girmedi):
- Sira, SiraBos, BildirimAyar golden'larında geri oku yok: `ScreenTitle(showBack: true)` yalnız `GoRouter.canPop()` iken çizer (`lib/shared/widgets.dart:35`), golden'da gezinme yığını yok.
- GirisKod boş kodla ve pasif "Giriş yap" ile çizilmiş; tasarım 4 hane girilmiş hâl.
- YeniRandevu golden'ı boş formu gösteriyor, tasarım dolu formu. Saat, Tekrar ve "Müşteriye SMS gönder" bölümleri görüntünün dışında kalıyor (kodda var: `new_appointment_screen.dart:482-544`).

Ekranlara yayılan ortak bir fark var: boş durum başlığı (`OmvilaBosDurum`, `OmvilaYazi.baslik2` 20/600) tasarımda belirgin biçimde daha kalın ve büyük (yaklaşık 22/700). Görüldüğü ekranlar: MainBos, TakvimBos, TakvimKapali, SiraBos, MusterilerAramaYok, MusterilerBos, BildirimlerBos. Bu fark aşağıda her ekranda ayrıca yazılmadı, yalnız "Ortak" bölümünde bir kez sayıldı.

### Ortak
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Boş durum başlığı tasarımda yaklaşık 22pt/700 → uygulamada `baslik2` 20pt/600 (daha ince, daha küçük) | hata | `packages/omvila_ui/lib/widgets/bos_durum.dart:73`; yedi boş durum ekranının hepsinde aynı · **Düzeltildi (2 Ara 2026):** `OmvilaBosDurum` başlığı yeni `bos-durum-basligi` 22/28/800/-0.02em (ölçüm 22–23/800) |
| 2 | Avatar baş harfleri tasarımda küçük ve kalın → uygulamada daha büyük ve daire içinde sıkışık (Musteriler, RandevuDetay, MusteriKarti, Profil) | hata (küçük) | Avatar tonu addan türetiliyor (T-115 (3), bilinçli); harf boyutu ise belgelenmemiş · **Düzeltildi (2 Ara 2026):** `OmvilaAvatar` baş harfi çapa göre: 32–36'da 12 (`aciklama`), 40–44'te 14 (`etiket-kucuk`), 56'da 17 (`baslik-3`), hepsi 700 (ölçüm: 32'lik avatarda 12, 56'lıkta 18) |

### Acilis
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Dekor şekillerinin tonu ve biçimi farklı: açık temada alttaki nane şekil tasarımda açık, golden'da koyu (koyu temada tersine açık); mercan şekil daha koyu ve köşeli | **karar: tasarıma dön** | Belgede yok; dilim-05 Acilis'i ✓ sayıyor (yalnız amblem notu var) · **Karar (1 Ara 2026):** açılış dekor şekilleri tasarımdaki ton ve biçim · **Düzeltildi (1 Ara 2026):** şekiller tasarımdaki ton ve biçimde, iki temada aynı (mercan `kapak-mercan` + `vurgu`, nane `blok-marka-hap` saydamı) |

### Giris
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Kahraman alanında mercan şeklin üstüne binen yarı saydam nane şekil yok, yalnız mercan şekil var | hata (küçük) | Tasarımda açık ve koyu temada var; belgelenmemiş (dilim-05: ✓) · **Düzeltildi (1 Ara 2026):** mercan şeklin üstüne binen yarı saydam nane şekil eklendi |
| 2 | "+90" ile numara arasındaki ince ayraç çizgisi yok | hata (küçük) | Tasarımda öneki ayıran dikey çizgi var · **Düzeltildi (1 Ara 2026):** "+90" ile numara arasında ince ayraç (SiraEkle telefon alanında da) |

### GirisKod
Fark yok. Golden boş kod hâlinde; düzen, metin ve buton aynı.

### BildirimIzni
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "… 2 saat içinde yanıtlayın." ve gövdedeki "2 saat içinde" → süresiz metin ("süresi içinde") | bilinçli | T-107 (7): onay süresi bir ayar, sabit yazılmaz |
| 2 | Örnek bildirim kartında sağ üstteki "şimdi" zamanı yok | **karar: tasarıma dön** | Belgede yok; örnek kart süresiz yapılmış (T-107 (7)), zaman damgasının kaldırılması ayrıca anılmamış · **Karar (1 Ara 2026):** örnek bildirimde "şimdi" · **Düzeltildi (1 Ara 2026):** örnek bildirimin sağ üstünde "şimdi" |
| 3 | İkinci kartın ikonu tasarımda nane tonlu kutuda → uygulamada beyaz kutu, mavi ikon | hata (küçük) | Belgelenmemiş stil farkı · **Düzeltildi (1 Ara 2026):** ikinci kartın ikonu nane tonlu kutuda, kart tek satır |
| 4 | Kahraman alanı daha kısa, mercan şekil yukarıdan başlıyor (tasarımda sağ altta) | hata (küçük) | Belgelenmemiş · **Düzeltildi (1 Ara 2026):** kahraman alanı uzadı, mercan şekil sağ altta |

### Main (Bugün)
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "50 dk sonra" çipi Sıradaki bloğunun altına sabit değil, açıklamanın hemen altında | bilinçli (açık kalan) | dilim-05 Main satırı; T-115 (11) "Bugün'de çip bloğun altına sabitlenmez" |
| 2 | "Sırada" kartında sağda ok (›) var, tasarımda yok | **karar: uygulama kalır** | Kart Kapıda sıra'ya gidiyor (T-107 (5)); okun eklendiği belgelenmemiş · **Karar (1 Ara 2026):** "Sırada" kartında ok kalır; tasarıma eklenir |
| 3 | Kasım primi çizgisi tasarımda iniş çıkışlı günlük seri → uygulamada ay içi kümülatif (hep artan) çizgi | **karar: uygulama kalır** | `today_format.dart:31` `cumulativeCommission`; belgelerde kümülatif kararı yok · **Karar (1 Ara 2026):** prim grafiği ay içi kümülatif kalır |

### MainBildirimKapali
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Şeritte kapatma düğmesi (×) eklendi | bilinçli | T-107 (7): "kapatılabilir şerit" kuralı için eklendi; mobile/isletme/AGENTS.md |
| 2 | Main'deki 1–3 numaralı farklar burada da var | — | Main bölümüne bakın |

### MainBos
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "ÇALIŞMA 10–20 bugün açık" bloğu yok | bilinçli | T-107 (6): şubenin bugünkü saati `ManageToday`'de yok |
| 2 | Bu yüzden "RANDEVU 0" kartı yarım genişlikte kalıyor, sağı boş | **karar: yeni çözüm** | (1)'in sonucu; tek kartın tam genişliğe yayılması veya sözleşmeye saat eklenmesi ürün kararı · **Karar (1 Ara 2026):** bugünün çalışma saati sözleşmeye eklenir, tasarımdaki blok gelir (önce sözleşme; ayrı iş) |
| 3 | Seçenek kartı başlıkları ("Kapıdan gelen müşteriyi sıraya al") tasarımda daha kalın | hata (küçük) | Belgelenmemiş yazı ağırlığı farkı · **Düzeltildi (2 Ara 2026):** `ActionCard` başlığı `govde-guclu` ölçüsünde 800 ağırlık, -0.02em harf aralığı (`bos-durum-basligi` gibi); iki başlık 1× yazıda tek satırda (`today_empty.dart`) |

### MainSaltOkunur
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Pasif "+ Randevu" tasarımda koyu gri zemin, beyaz yazı → uygulamada açık gri zemin, gri yazı | **karar: tasarıma dön** | T-115 (4) pasif butonu tanımlıyor ama rengini belirtmiyor; ortak pasif buton stiliyle uyumlu olabilir · **Karar (1 Ara 2026):** pasif "+ Randevu" koyu gri zemin + beyaz yazı · **Düzeltildi (1 Ara 2026):** pasif "+ Randevu" koyu gri zemin (`cizgi-guclu`), açık yazı (`zemin`); iki temada metin kontrastı 4.5:1 üstü |
| 2 | Main'deki 2 ve 3 numaralı farklar burada da var | — | Main bölümüne bakın |

### Takvim
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Bekleme · müsait" kutusu tasarımda kesik çizgili → uygulamada düz çerçeveli | hata (küçük) | dilim-05 Takvim satırı bunu "küçük" diye not ediyor ama karar olarak yazmıyor · **Düzeltildi (1 Ara 2026):** "Bekleme · müsait" kutusu kesik çizgili |
| 2 | 45 dakikalık blokta (13:00 Derya) tasarım saati ve tam adı iki satırda gösteriyor → uygulama tek satırda "13:00 Derya" (yalnız ilk ad); 10:30 Selin bloğunda hizmet satırı da yok | hata (küçük) | Belgelenmemiş; tasarımda 30–45 dakikalık bloklar iki satır · **Düzeltildi (1 Ara 2026):** iki satır sığan blokta (45 dk) saat ve tam ad iki satır; servis satırı üç satır sığınca; eşik yazı ölçeğine göre |

### TakvimBos
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Başlıkta süzgeç düğmesi var, tasarımda yalnız "+" var | **karar: uygulama kalır** | Takvim tasarımında süzgeç var, TakvimBos'ta yok; tutarlılık için bırakılmış olabilir · **Karar (1 Ara 2026):** süzgeç her durumda; tasarım tutarlı hâle gelir |

### TakvimKapali
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Seçili kapalı gün tasarımda gri pasif hücre → uygulamada marka zemininde seçili, altında "Kapalı" | hata (küçük) | dilim-05 TakvimKapali satırı "küçük" diye not ediyor, karar yok · **Düzeltildi (1 Ara 2026):** seçili kapalı gün de gri pasif hücre (seçim ekran okuyucuya `selected` ile) |
| 2 | Başlıkta süzgeç düğmesi var, tasarımda yok | **karar: uygulama kalır** | TakvimBos 1 ile aynı · **Karar (1 Ara 2026):** süzgeç her durumda; tasarım tutarlı hâle gelir |
| 3 | Boş durum ikon kutusu tasarımda beyaz → uygulamada nane tonlu | hata (küçük) | Taralı zemin üstünde tasarım beyaz kutu kullanıyor · **Düzeltildi (1 Ara 2026):** ikon kutusu beyaz (`OmvilaBosDurum.ikonTonu: yuzey`) |

### RandevuDetay
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Telefon gizleme açıksa personel arama ve SMS butonlarını görmez." notu yok | bilinçli | T-109 (4): KK10 ile çelişiyor, butonlar herkese görünür |
| 2 | Süre "90 dk" → "1 sa 30 dk" | bilinçli | `docs/alan/sozluk.md:143` süre biçimi `1 sa 30 dk` |
| 3 | Başlık özeti "Boya ve fön" → "Boya ve Fön" (ikinci hizmet büyük harfle) | **karar: yeni çözüm** | Hizmet adları olduğu gibi birleştiriliyor; MusteriKarti'nda aynı randevu "Boya, Fön" yazıyor (tutarsız) · **Karar (1 Ara 2026):** her yerde "Boya ve Fön" (adlar olduğu gibi, "ve" ile; tek yardımcı); müşteri kartı da düzelir · **Düzeltildi (1 Ara 2026):** tek yardımcı `joinServiceNames`: "Boya ve Fön", üç ve üstü "Boya, Fön ve Keratin"; müşteri kartında da |
| 4 | Alt eylem çubuğu tasarımda yuvarlak köşeli, gölgeli yükseltilmiş yüzey → uygulamada düz şerit | hata (küçük) | Belgelenmemiş · **Düzeltildi (1 Ara 2026):** alt eylem çubuğu üst köşeleri yuvarlak, `golge-lg` gölgeli yüzey |

### RandevuIslem
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Hizmet ekle" ve "Müşteriye SMS gönder (1 kontör)" yok | bilinçli | T-109 (5): sözleşmede uç yok |
| 2 | "Gelmedi işaretini geri al" seçeneği "Geldi" durumundaki randevuda görünüyor | hata (golden) | T-109 (5): yalnız NoShow'da. Golden `actions: AppointmentAction.values` ile bütün seçenekleri zorluyor (`test/goldens_test.dart:218`); golden'a NoShow randevusu veya gerçek eylem listesi verilmeli · **Düzeltildi (1 Ara 2026):** golden tasarımdaki seçeneklerle (Saati değiştir, İptal); "geri al" yalnız NoShow birim testiyle |

### OdemeAl
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Kapora (online)" → "Kapora (havale)" | bilinçli | Ürün kuralı 1; dilim-05 OdemeAl satırı |
| 2 | Varsayılan yöntem Kart → Nakit | bilinçli | T-109 (7) |
| 3 | Bilgi metni "… primin hak edilir, müşteriye değerlendirme daveti gider." → "… personelin primi hak edilir. Uygulama ödeme almaz, yalnız salonda alınan ödemeyi kaydeder." | bilinçli | T-109 (7) (değerlendirme daveti anılmaz); ürün kuralı 1 |
| 4 | Dört yöntem çipi tasarımda tek satırda → uygulamada 1× yazıda bile "Paketten" ikinci satıra iniyor | hata (küçük) | Çip iç boşluğu veya boyutu tasarımdan büyük · **Düzeltildi (1 Ara 2026):** çip yazısı `etiket-kucuk`, iç boşluk 12: dört yöntem 1× yazıda tek satırda |
| 5 | "Alınacak" satırı ve sayfa başlığı tasarımdan küçük | hata (küçük) | Belgelenmemiş yazı boyutu farkı · **Düzeltildi (2 Ara 2026):** sayfa başlığı `alt-sayfa-basligi` (24/800, #237); "Alınacak" satırının etiketi ve tutarı `baslik-3` ölçüsünde 800 ağırlık (`LabelValue.strong`, `shared/ui.dart`; yalnız `checkout_sheet.dart` kullanır) |

### KaporaOnay
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "“Havaleyi yaptım” · 11:52" tasarımda tek satırda → uygulamada 1× yazıda iki satıra kırılıyor | hata (küçük) | Değer sütunu dar; tasarımda sığıyor · **Düzeltildi (1 Ara 2026):** bilgi kutusu küçük yazıyla (`LabelValueRows.dense`), bildirim saati tek satırda |
| 2 | "Kapora bekleniyor" rozetinde nokta var, tasarımda yok | **karar: uygulama kalır** | Diğer durum rozetlerinde (Main "Onay bekliyor") nokta var; rozet bileşeninin tutarlılığı mı tasarım mı esas, karar yok · **Karar (1 Ara 2026):** tüm durum rozetleri noktalı |

### YeniRandevu
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Müşteri seçilmemiş hâlde arama alanı ve "Yeni müşteri ekle" bağlantısı var (tasarım yalnız seçili müşteriyi çiziyor) | bilinçli | T-111 (3): mobil tasarımda yeni müşteri formu yok, alt sayfa eklendi |
| 2 | Seçili olmayan personel avatarları tasarımda kum tonlu → uygulamada nötr gri | hata (küçük) | T-115 (3) avatar tonunu addan türetiyor; bu seçicide uygulanmamış görünüyor · **Düzeltildi (1 Ara 2026):** seçili olmayan personel kum (`avatar2`), seçili nane (`avatar1`), "Fark etmez" nötr |
| 3 | Hizmet tek seçim | bilinçli | T-109 (8) (golden'da görsel fark yok, bilgi için) |

### Sira
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "YENİ GELEN İÇİN" kartı tasarımda büyük "~35" + küçük "dk" + "tahmini bekleme" alt satırı → uygulamada küçük "~35 dk", alt satır yok | hata | `walk_in_screen.dart:172` `StatTile` yalnız etiket ve değer; tasarımdaki bento düzeni yok · **Düzeltildi (1 Ara 2026):** büyük "~35", küçük "dk", "tahmini bekleme" alt satırı; süre sunucunun tahmini |
| 2 | İlk satırda "…" menüsü var, tasarımda yalnız "Başlat" var | bilinçli | T-111 (1): ilk satırda "Sıradan çıkar" menüde |

### SiraBos
Fark yok (yalnız Ortak 1).

### SiraEkle
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "No 11" rozeti yok | bilinçli | T-111 (1) |
| 2 | Ad alanının yardım metni ("Telefon isteğe bağlı; …") tasarımda alan kenarıyla hizalı → uygulamada içeri girintili | hata (küçük) | Müşteri uygulamasında aynı fark T-115'te düzeltildi (dilim-05 ProfilDuzenle: "yardım metni alan kenarıyla hizalı") · **Düzeltildi (1 Ara 2026):** yardım metni alanın kenarıyla hizalı |

### Musteriler
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Süzgeçler "Bugün gelecek / Son ziyaret / Paketli" → "Düzenli / Yeni / Paketli", hiçbiri seçili değil | bilinçli | T-111 (2): sözleşmede süzgeç yok |
| 2 | "1.284 müşteri · Kadıköy" → yalnız "Kadıköy" | bilinçli | T-111 (2): toplam sözleşmede yok |
| 3 | "Bugün gelecek 7" bölüm başlığı yok | bilinçli | (1)'in sonucu (T-111 (2)) |

### MusterilerAramaYok
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | İkon kutusu tasarımda nötr gri, koyu ikon → uygulamada nane tonlu, marka ikon | hata (küçük) | Tasarım "sonuç yok"u nötr tonla ayırıyor; `OmvilaBosDurum` hep nane kullanıyor · **Düzeltildi (1 Ara 2026):** ikon kutusu nötr (`OmvilaBosDurum.ikonTonu: notr`) |
| 2 | "Filtreyi temizle" ve "Yeni müşteri olarak ekle" tasarımda içeriden (≈300 pt) → uygulamada tam genişlik | hata (küçük) | Belgelenmemiş · **Düzeltildi (1 Ara 2026):** butonlar boş durum metniyle aynı içeriden |
| 3 | Süzgeç adları | bilinçli | T-111 (2) |

### MusterilerBos
Fark yok (yalnız Ortak 1).

### MusteriKarti
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Adın altında maskeli numara var | bilinçli | T-115 (7) |
| 2 | Paket kartında "Az kaldı" rozeti yok | bilinçli | T-111 (3): eşik ayarı yok |
| 3 | Not "Düzenle" bağlantısı yok; notun altına sağlık bilgisi uyarısı eklendi | bilinçli | T-111 (3) |
| 4 | "İzinler (KVKK)" bölümü yok | bilinçli | T-111 (3); dilim-05 "Açık kalanlar" |
| 5 | Geçmiş satırı "Boya ve fön" → "Boya, Fön"; aynı randevu RandevuDetay'da "Boya ve Fön" | hata (küçük) | İki ekranda farklı birleştirme; tasarım her yerde "Boya ve fön" · **Düzeltildi (1 Ara 2026):** "Boya ve Fön" (RandevuDetay 3 ile aynı yardımcı) |
| 6 | Ad başlığı ve "Fön paketi" başlığı tasarımdan küçük ve ince; paket ilerleme çubuğunda kullanılan seanslar tasarımda açık kum tonunda, uygulamada orta gri | hata (küçük) | Belgelenmemiş · **Düzeltildi (1 Ara 2026):** yalnız ilerleme çubuğu: kullanılan seanslar açık kum tonu; başlık ölçüleri ayrı tokenlar işinde |

### MusteriKartiYeni
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Bölüm sırası tasarımda Geçmiş → Notlar, uygulamada Not → Geçmiş | hata | Belgelenmemiş sıra değişikliği · **Düzeltildi (1 Ara 2026):** sıra Geçmiş → Notlar (kodda vardı; testle doğrulandı) |
| 2 | Başlık "Notlar" → "Not" | hata (küçük) | Tasarım metni (MusteriKarti'nda "Not", yenisinde "Notlar"; birini seçmek gerekiyorsa belirsiz) · **Düzeltildi (1 Ara 2026):** yeni müşteri kartında "Notlar", düzenli kartta "Not" (tasarımdaki iki metin) |
| 3 | "Not ekle" yok | bilinçli | T-111 (3) |
| 4 | "Randevu ver" + Ara + SMS eylem satırı eklendi; tasarımda yeni müşteri kartında yok | **karar: uygulama kalır** | T-111 (3) "Randevu ver"i anlatıyor ama yeni kartta gösterilmesini ayrıca belirtmiyor · **Karar (1 Ara 2026):** yeni müşteri kartında da eylem satırı |
| 5 | "İlk ziyareti bugün 12:00" → "İlk ziyareti Bugün 12:00" (cümle ortasında büyük harf) | hata | Web'de aynı hata `inlineDayLabel` ile düzeltildi (dilim-05 "Bu PR'da düzeltilenler") · **Düzeltildi (1 Ara 2026):** "İlk ziyareti bugün 12:00" (kodda vardı; testle doğrulandı) |
| 6 | Alt satır "Saç kesimi · sizinle" → "Saç kesimi · Can" | **karar: tasarıma dön** | Tasarım, personel oturumdaki kullanıcıysa "sizinle" yazıyor; uygulamada bu kural yok · **Karar (1 Ara 2026):** oturumdaki personelin randevusunda "sizinle" · **Düzeltildi (1 Ara 2026):** sözleşmede `CustomerAppointmentRow.staffIds`; kartta oturumdaki personelin randevusu "sizinle" (T-141) |
| 7 | Yıldız ikonu tasarımda tonlu kare kutuda → uygulamada çıplak ikon | hata (küçük) | Belgelenmemiş · **Düzeltildi (1 Ara 2026):** yıldız ikonu tonlu kare kutuda |

### Bildirimler
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Segmentte "Onay bekleyen" etiketi 1× yazıda bile diğerlerinden küçük; tasarımda üçü aynı boyda | hata (küçük) | T-115 (9) küçülmeyi yalnız 1.3× için tanımlıyor · **Düzeltildi (1 Ara 2026):** `OmvilaSegment` yazısı bundle.css gibi 14/700: üç etiket 1× yazıda aynı boyda |

### BildirimlerBos
Fark yok (yalnız Ortak 1).

### Profil
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "· ödeme ayın 1'inde" yok | bilinçli | T-111 (5), T-101 |
| 2 | "Bu hafta" Pazartesi–Pazar yedi sütun, gelecek günler boş | bilinçli | T-115 (10) |
| 3 | Vurgusuz çubuklar tasarımda belirgin nane tonu → uygulamada neredeyse beyaz, zor seçiliyor | hata (küçük) | Belgelenmemiş ton farkı · **Düzeltildi (1 Ara 2026):** vurgusuz çubuklar belirgin nane (`blok-marka-hap` saydamı) |
| 4 | Altta "Çıkış yap" butonu var, tasarımda yok | bilinçli | T-107 (4): "Profil'de 'Çıkış yap' çalışır" |

### BildirimAyar
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | En alta "SMS kontörünün azalması, abonelik ödemesi ve müşterinin havale bildirimi kapatılamaz." notu eklendi | bilinçli | T-111 (6): kapatılamaz olaylar notu |
| 2 | Kapalı anahtar tasarımda gri iz + büyük beyaz başparmak → uygulamada Material 3 kapalı stili (küçük koyu başparmak) | hata (küçük) | Belgelenmemiş; tasarım iOS benzeri anahtar · **Düzeltildi (1 Ara 2026):** kapalı anahtarda da büyük başparmak (`switchThumbIcon`; uygulamadaki bütün anahtarlarda) |
| 3 | Sessiz saat salt okunur | bilinçli | T-111 (6) (görselde fark yok) |

## Özet

- Karşılaştırılan çift: 28. Golden'ı eksik tasarım ekranı: 0.
- Fark yok: 4 ekran (GirisKod, SiraBos, MusterilerBos, BildirimlerBos; son üçünde yalnız ortak başlık farkı var).
- Toplam fark satırı (başka bölüme yönlendiren iki satır hariç): 70.
  - **bilinçli: 28**
  - **hata: 30.** Çoğu küçük stil farkı. Önemli olanlar:
    - Ortak boş durum başlık ağırlığı
    - Sira "Yeni gelen için" kartı
    - MusteriKartiYeni bölüm sırası ve "Bugün" büyük harfi
    - RandevuIslem golden'ının NoShow dışı randevuda "Gelmedi işaretini geri al" göstermesi
  - **belirsiz: 12.** Örnekler:
    - Kümülatif prim çizgisi
    - Sırada kartındaki ok
    - MainBos'ta yarım kart
    - Takvimde süzgeç düğmesi
    - Yeni müşteri kartında eylem satırı
    - "sizinle" metni
    - Hizmet adı birleştirme biçimi
