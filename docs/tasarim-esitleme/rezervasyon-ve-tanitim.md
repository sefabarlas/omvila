# Tasarım ↔ uygulama farkları: rezervasyon sayfası ve tanıtım sitesi

Kaynak: `design/ekranlar/rezervasyon-sayfasi/*.png` ↔ `web/rezervasyon/e2e-results/ekranlar/*.png`, `design/ekranlar/tanitim-sitesi/*.png` ↔ `web/tanitim/e2e-results/ekranlar/*.png`. Açık tema karşılaştırıldı. Koyu temaya bakılmadı: açıktaki farklar tema dışı (metin, düzen, eksik öğe). Demo verisi farkları (salon ve kişi adları, tarih, fiyat, saat listesi) sayılmadı. Yalnız bir duruma bağlı öğeler (kapora satırı, paket kutusu, kapora uyarısı) kendi varyant görüntüsünde varsa fark sayılmadı.

Not: tasarım görüntülerinin kendisinde yasaklı ad (T-133) hâlâ geçiyor ("Kuaför E…", "E… Kaya"). T-133'e göre bunu ürün sahibi Claude Design'da güncelleyecek. Uygulamadaki bir fark değil.

## Rezervasyon sayfası

### Basari
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Açık renkli kart (logo, ad, "Onaylandı" rozeti, Tarih/Saat/Süre kutusu, tutar) → koyu `AppointmentTicket` kartı (Randevum başlığıyla aynı, adres satırı, "RANDEVUNUZ · ONAYLANDI") | **karar: tasarıma dön** | T-56 (10) yalnız "Kart ui-web `AppointmentTicket`" diyor, gerekçe yazmıyor. Talep ekranı tasarımdaki açık kartı uyguluyor; Basari'nin de aynı kartı kullanması tasarıma daha yakın olur · **Karar (1 Ara 2026):** açık kart (Talep deseni) · **Düzeltildi (1 Ara 2026):** açık kart Talep ile ortak `AppointmentCard`; alt satır "750 ₺ salonda" (fiyat gösterilmiyorsa yok) |
| 2 | Alt başlıktaki "Bir gün önce hatırlatacağız." yok | bilinçli | T-56 (10): hatırlatma süresi ayardan gelir, sabit metin olmasın |
| 3 | Karttaki "İptal et" kısayolu ve "Takvime ekle" düğmesi yok | bilinçli | T-56 (10), T-59 (4): .ics dosyası indirme ayrı karar |
| 4 | "Randevularınız bir arada" uygulama kartı yok | bilinçli | T-56 (10) "uygulama tanıtımı yok"; T-59 (4) uygulama kartı D5'e bırakılmıştı. Müşteri uygulaması D5'te geldiği hâlde kart eklenmedi: açmak ürün sahibine sorulabilir |
| 5 | "SMS'teki linkten" → "SMS'teki bağlantıdan veya **randevu sayfanızdan**" (bağlantı) | bilinçli | T-56 (10): bağlantı `/r/{accessCode}` |

### BeklemeDoldu
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "15 dakikalık süre" → "ayrılan süre" | bilinçli | T-100 (3) |
| 2 | Üst salon logosu nötr zeminli yuvarlatılmış kare → mercan zeminli daire | **karar: tasarıma dön** | Kaynak yok; aynı fark BeklemeTeklif ve Havale'de de var. Tasarım sistemindeki logo bileşeni kontrol edilmeli · **Karar (1 Ara 2026):** nötr zeminli yuvarlatılmış kare · **Düzeltildi (1 Ara 2026):** `BookingAvatar shape="square"` (ui-web): yuvarlatılmış kare, nötr kum zemin (`--avatar-2-*`). **Belirsiz:** tasarımda Spa Moda (BeklemeTeklif, BeklemeDoldu) gri, Kuaför Defne (Havale, Ertele) bej görünüyor; tek nötr ton (kum) seçildi |

### BeklemeTeklif
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | İlerleme çubuğu kısmen dolu → açılışta tam dolu | bilinçli | T-100 (4): toplam tutma süresi bilinmiyor |
| 2 | Geri sayım rakamları ("09:05") tasarımda belirgin biçimde daha büyük | hata | Karttaki en baskın öğe küçülmüş. Belgelenmiş bir karar yok · **Düzeltildi (1 Ara 2026):** metrik ölçeğin 16/9 katı (≈ 64 px), tasarımdaki büyüklük |
| 3 | Hizmet süresi "60 dk" → "1 sa" | **karar: uygulama kalır** | Ortak süre biçimlendiricisinin çıktısı. Tasarım bu ekranda dakika yazıyor · **Karar (1 Ara 2026):** "1 sa" ortak biçim kalır; tasarım düzeltilir |
| 4 | Salon logosu daire, mercan zemin (BeklemeDoldu #2) | **karar: tasarıma dön** | Aynı · **Karar (1 Ara 2026):** nötr zeminli yuvarlatılmış kare · **Düzeltildi (1 Ara 2026):** BeklemeDoldu #2 ile aynı bileşen |

### DoluGun
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | İlerleme çubuğu ve "Kasım 2026 / 60 gün ileriye kadar" satırı fazladan | bilinçli | dilim-02-tasarim-karsilastirma.md (DoluGun ≈) |
| 2 | "Defne Kaya'nın 27 Kasım'da boş saati yok" → "26 Kasım için boş saat yok" | bilinçli | T-56 (4), dilim-02 karşılaştırması |
| 3 | "Linkten 15 dakika içinde" → "Bağlantıdaki süre içinde" | bilinçli | T-100 (3) |
| 4 | Saat dilimi çipleri başta seçili → seçili değil | bilinçli | T-100 (1), dilim-05 karşılaştırması |

### Ertele
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "150 ₺ kaporanız yeni saate aktarılır." bilgi kutusu görüntüde yok | bilinçli | Yalnız kaporalı randevuda çıkıyor (T-80 (5)). Test randevusu kaporasız; kaporalı Ertele görüntüsü yok, istenirse eklenebilir |
| 2 | Gün şeridinde dolu gün ayrımı yok (bütün günler noktalı) | bilinçli | T-59 (5): saat değişikliği için gün uygunluğu ucu yok |
| 3 | Salon logosu nötr bej kare → turkuaz zeminli kare | **karar: tasarıma dön** | BeklemeDoldu #2 ile aynı konu · **Karar (1 Ara 2026):** nötr zeminli yuvarlatılmış kare · **Düzeltildi (1 Ara 2026):** BeklemeDoldu #2 ile aynı bileşen |

### Havale
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "2 saat içinde gelmezse" → "Kapora 11:58'e kadar gelmezse" | bilinçli | T-80 (2), dilim-04 karşılaştırması |
| 2 | Tam sayfa görüntüde sabit alt çubuk bilgi kutusunun üstüne biniyor | bilinçli | dilim-04 karşılaştırması: görüntü alma kipi, ürün farkı değil |
| 3 | Salon logosu daire (BeklemeDoldu #2) | **karar: tasarıma dön** | Aynı · **Karar (1 Ara 2026):** nötr zeminli yuvarlatılmış kare · **Düzeltildi (1 Ara 2026):** BeklemeDoldu #2 ile aynı bileşen |

### Iptal
Fark yok. Kapora uyarısı kaporasız randevuda çıkmıyor; IptalKapora görüntüsünde var (T-80 (5)).

### Kod
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Kod eksikken "Doğrula" etkin birincil buton → devre dışı (gri) | **karar: uygulama kalır** | Kaynak yok. Kod tamamlanınca kendiliğinden doğrulandığı için devre dışı hâl mantıklı ama tasarımdan ayrılıyor · **Karar (1 Ara 2026):** kod eksikken "Doğrula" pasif |
| 2 | Bilgi kutusundaki kalkan ikonu tasarıma göre çok küçük | hata | Görsel ölçü farkı; ikon boyutu metin satırıyla orantısız · **Düzeltildi (1 Ara 2026):** ikon esneyip küçülmüyor (`flex: none`), 20 px |

### Main
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Puan satırı ("4,9 (312 değerlendirme)") yok; "Şu an açık" rozeti ayrı satıra iniyor | bilinçli | dilim-02 karşılaştırması: test verisinde puan yok (rating null) |
| 2 | Alt satır "Kuaför · Saç, bakım, makyaj" → "Saç, bakım, makyaj · <açıklama>" (işletme türü yok, açıklama eklenmiş) | **karar: tasarıma dön** | Kaynak bulunamadı. Tasarım işletme türü + kategoriler gösteriyor, uygulama kategoriler + serbest açıklama gösteriyor · **Karar (1 Ara 2026):** işletme türü + kategoriler ("Kuaför · Saç, bakım, makyaj") · **Düzeltildi (1 Ara 2026):** kod zaten "işletme türü · açıklama" yazıyordu; fark e2e taslağından (`industryLabel` sözleşme örneğindeki gibi "Saç, bakım, makyaj"; API sektör adını yazar, `PublicBrandEndpoints`). Taslak "Kuaför" oldu. Not: sözleşmedeki `industryLabel` örneği ("Saç, bakım, makyaj") yanıltıcı, değiştirilmedi |

### Masaustu
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Üst şeritte salon logosu ve OMVILA işareti yok | bilinçli | dilim-02 karşılaştırması (Masaustu ≈) |
| 2 | Hizmetler başlıksız ızgara → kategori başlıklarıyla gruplu | bilinçli | dilim-02 karşılaştırması |
| 3 | Alt çubukta yalnız "Devam et" → toplam ve süre de yazıyor | bilinçli | dilim-02 karşılaştırması |
| 4 | Puan satırı yok | bilinçli | Test verisi (rating null) |
| 5 | Üst şerit içeriği tasarımda iki kolonun kabıyla hizalı (sol 80 px) → sayfa kenarına yaslı; içerik kabıyla hizasız | hata | Belgelenmemiş düzen farkı. Tasarımda başlık ve kolonlar aynı genişlikte kapta · **Düzeltildi (1 Ara 2026):** üst şerit içeriği iki kolonun kabında (380 + 32 + 680). **Belirsiz:** tasarımda kap 1120 px ve kolonlar sola yaslı (sol 80 px); uygulamada kolonlar ortalı olduğu için 1280 px'te kenar 94 px |
| 6 | Sayfa zemini tasarımda gri (beyaz üst şerit ile ayrışıyor) → açık krem, şeritle kontrast az | **karar: tasarıma dön** | Token seçimi olabilir; koyu temada da bakılmalı · **Karar (1 Ara 2026):** masaüstü zemini tasarımdaki nötr ton · **Düzeltildi (1 Ara 2026):** masaüstünde sayfa zemini `--zemin-ikincil`, üst şerit `--zemin-yukseltilmis` (koyu temada da tasarımdaki gibi) |

### Onay
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Tekrar hoş geldiniz, Ayşe." yok | bilinçli | T-56 (9): yalnız `knownCustomerFirstName` varken; test müşterisi yeni |
| 2 | Kapora ve paket kutuları bu görüntüde yok; özette "Salonda ödenecek" yerine "Toplam" | bilinçli | Görüntü kaporasız/paketsiz akışın. Kutular OnayKapora ve OnayPaket'te var (T-80, T-100 (6)) |
| 3 | Alt not "havaleyi kendi bankanızdan yaparsınız" → "ücreti salonda ödersiniz" | bilinçli | T-56 (9): havale notu yalnız kaporada; OnayKapora'da tasarımdaki metin var |
| 4 | Kapora kutusunda "İptal ve değişiklik randevudan 24 saat öncesine kadar yapılabilir." satırı yok (OnayKapora/OnayPaket) | bilinçli | T-80 (2) |
| 5 | Kapora kutusunda "Kuaför Defne'nin IBAN" → "salonun IBAN", "2 saat" → "belirtilen süre" (OnayKapora) | bilinçli | T-80 (2), dilim-04 karşılaştırması |

### Personel
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Tasarım görüntüsünde liste boş (dışa aktarma hatası); uygulamada "Fark etmez" + personel kartları | bilinçli | dilim-02 karşılaştırması |
| 2 | Alt nottaki "Fiyat farkı personelin kıdemine göredir." cümlesi yok | **karar: yeni çözüm** | Kaynak yok. Ek ücret ("+50 ₺") gösterildiği hâlde açıklaması yok. Cümle her salon için doğru olmayabilir (fark kıdemden başka bir sebepten olabilir) · **Karar (1 Ara 2026):** genel not: "Fiyat personele göre değişebilir."; tasarım ve kod · **Düzeltildi (1 Ara 2026):** `StaffStep` alt notuna eklendi; markada fiyat gösterimi kapalıysa (`showPrices`) cümle gösterilmez |

### Randevum
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Takvime ekle" düğmesi yok; "Yol tarifi" tam genişlik | bilinçli | T-59 (4) |
| 2 | "Randevularınız bir arada" uygulama kartı yok | bilinçli | T-59 (4) (D5'e bırakılmıştı; dilim-04 karşılaştırmasında "Dilim 2 kaydı"). D5'te müşteri uygulaması geldi, kart hâlâ yok: açmak ürün sahibine sorulabilir |
| 3 | "24 saat öncesine kadar ücretsiz iptal" → "iptal" ("ücretsiz" yok) | bilinçli | T-59 (4) |
| 4 | Kapora satırı bu görüntüde yok | bilinçli | Kaporasız randevu; RandevumKaporaAlindi'de var (satır metni T-80 (5)) |

### Saat
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Izgaranın altındaki "Uygun saat bulamadınız mı? **Bekleme listesine katılın**" bağlantısı yok | hata | T-56 (4) "Bekleme listesi (D5) gizli" demişti. D5'te bekleme listesi yalnız DoluGun'dan açıldı, Saat'teki giriş eklenmedi (`src/` içinde metin yok). T-100'de bu girişin bırakıldığı yazmıyor · **Düzeltildi (1 Ara 2026):** bağlantı ızgaranın altında; seçili gün için DoluGun formunu açar (T-100 (9)) |
| 2 | "Defne Kaya'nın uygun saatleri" → "Defne Kaya için uygun saatler" | bilinçli | T-56 (4): özel adlar için ek yardımcısı yok |
| 3 | Alt çubuk "Salı 25 Kas" → "Sal 24 Kas" (kısa gün adı) | **karar: tasarıma dön** | Ufak biçim farkı; ortak tarih biçimlendiricisi · **Karar (1 Ara 2026):** alt çubukta uzun gün adı ("Salı 25 Kas") · **Düzeltildi (1 Ara 2026):** alt çubuk "Salı 24 Kas · 14:30–15:45" |

### Sube
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Kısa koyu kahraman kartı (logo, ad, açıklama) → Main'deki kapaklı salon kartı | bilinçli | T-56 (11), dilim-02 karşılaştırması |
| 2 | Açıklamadaki "Randevunuzu birkaç adımda alın." yok; yerine "2 şube" satırı var | **karar: tasarıma dön** | Salon kartı değişikliğinin sonucu; ayrı karar yazılmamış · **Karar (1 Ara 2026):** "Randevunuzu birkaç adımda alın." açıklaması geri gelir · **Düzeltildi (1 Ara 2026):** şube adımında salon kartı alt satırının sonuna eklenir |
| 3 | Sayfa altındaki "OMVILA ile randevu" imzası yok | **karar: tasarıma dön** | Kaynak yok. Masaüstünde üst şeritte var, mobilde hiç yok · **Karar (1 Ara 2026):** "OMVILA ile randevu" imzası mobilde de · **Düzeltildi (1 Ara 2026):** şube adımında mobilde sayfa altında; masaüstünde üst şeritte |
| 4 | Kapalı şube etiketi "Bugün kapalı · Yarın 10:00'da açılır" → "Şu an kapalı" | bilinçli | T-61 (3): testte açılış saati boş (hidrasyon) |
| 5 | Şube görsel kutusunun rengi (Kadıköy) daha soluk | **karar: tasarıma dön** | Küçük renk farkı; koyu temada da bakılmalı (dilim-02'de koyu tema farkı kayıtlı) · **Karar (1 Ara 2026):** şube görsel kutusu tasarımdaki ton · **Düzeltildi (1 Ara 2026):** Kadıköy kutusu `--avatar-1-zemin` (açıkta tasarımdaki ton). **Belirsiz:** koyu tasarımda kutular açık renkli (açık petrol, açık kum) kalıyor; bunu veren semantik token yok, koyuda token'ın koyu tonu kullanılıyor |

### Talep
Fark yok.

### Telefon
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Aydınlatma metnini" bağlantı (altı çizili) → düz metin | bilinçli | T-56 (7): `NEXT_PUBLIC_PRIVACY_NOTICE_URL` yoksa düz metin; hukuk metni bekleniyor (H-01…H-05). Canlıya çıkmadan bağlanmalı |
| 2 | "Kuaför Defne'nin kampanyalarından SMS ve e-posta ile haberdar olmak istiyorum." → "Kuaför Defne kampanyaları için SMS ve e-posta almak istiyorum." | bilinçli | T-56 (7): ad sonrası iyelik eki yok |
| 3 | "(İsteğe bağlı)" tasarımda soluk renk → metinle aynı renk | hata | Küçük stil farkı; belgelenmemiş · **Düzeltildi (1 Ara 2026):** `--metin-ikincil` |
| 4 | Özet kartında "14:30" → "14:30–15:45", "Kadıköy" → tam adres | **karar: uygulama kalır** | Onay ekranıyla tutarlı; tasarım burada kısa biçim kullanıyor · **Karar (1 Ara 2026):** özet kartı uzun biçim (Onay ile tutarlı) |

### Durumlar (tasarım: Durumlar.png ↔ güncel Durum* görüntüleri)

Tasarımda tek ekran olan Durumlar, uygulamada desenlerin yerleştiği ekranlarda parça parça çekilir (açık + koyu): DurumSaatDoldu, DurumKodSiniri, DurumOnlineKapali, DurumBaglantiYok (`e2e/ekranlar.e2e.ts`), DurumKaporaGelmedi, DurumBulunamadi (`e2e/randevum.e2e.ts`). Desenleri alt alta gösteren bir sayfa uygulamada yok; yalnız test için sayfa eklenmedi, bu yüzden ayrıca `Durumlar` görüntüsü üretilmez.

| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Saat az önce doldu (DurumSaatDoldu): metin, çipler, renkler aynı. Desen Onay ekranında satır içi | Fark yok | dilim-02 karşılaştırması ✓ |
| 2 | SMS kodu deneme sınırı (DurumKodSiniri): metin aynı; ikon saat/uyarı → kalkan | hata | Küçük ikon farkı; belgelenmemiş · **Düzeltildi (1 Ara 2026):** ikon saat/uyarı (`ClockAlert`), kod adımı ve bilgiler adımında |
| 3 | Kapora gelmedi (DurumKaporaGelmedi): "Kapora 2 saat içinde gelmedi…" → "Kapora süresinde gelmedi…"; "salon randevuyu yeniden açabilir" yok; "Salonu ara" düğmesi ve Randevum iptal kartı içinde; ikon farklı | bilinçli | T-80 (2), V9, dilim-04 karşılaştırması |
| 4 | Online randevu kapalı (DurumOnlineKapali): aynı | Fark yok | dilim-02/06 karşılaştırması ✓ |
| 5 | Bağlantı geçersiz (DurumBulunamadi): "Salon sayfasına dön" düğmesi yok | bilinçli | `src/appointment/AppointmentMissing.tsx` yorumu: 404'te koddan salon bilinmiyor. Kararı acik-sorular.md'ye de yazmak iyi olur |
| 6 | "Bağlantı yok" (DurumBaglantiYok): uygulamada ayrı bir çevrimdışı deseni yok. Tarayıcı çevrimdışıyken akış isteği düşünce genel yükleme hatası görünür: bilgi (mavi) tonu → hata (kırmızı) tonu; yenile ikonu → kesik Wi-Fi ikonu; "İnternet bağlantısı yok…" → "Bilgiler yüklenemedi. Bağlantınızı kontrol edip tekrar deneyin." + "Tekrar dene"; `navigator.onLine` / `offline` olayı dinlenmiyor, bağlantı gelince kendiliğinden yenilenmiyor. Tasarım görüntüsünde desen yarım kaldığı için metnin tamamı ve düğme karşılaştırılamadı | **karar: tasarıma dön** | dilim-02 belgesi deseni kapsamda sayıyor; müşteri uygulamasında var (T-115). e2e: `ekranlar.e2e.ts` DurumBaglantiYok (`context.setOffline(true)` + API isteklerini `internetdisconnected` ile düşürme, Saat adımı; kaynak `src/booking/BookingFlow.tsx` `loadError`). **Karar (1 Ara 2026):** "Bağlantı yok" deseni uygulanır; ayrı `fix` PR'ında (bu görüntü o PR'da tasarıma yaklaşır) · **Düzeltildi (1 Ara 2026):** çevrimdışıyken bilgi tonu, yenile ikonu, "İnternet bağlantısı yok."; açıklama müşteri uygulamasının aynı deseninden ("İnternet bağlantınızı kontrol edip tekrar deneyin."), "Tekrar dene" düğmesi korunur; `online` olayında okuma kendiliğinden yenilenir (akış, Randevum, bekleme teklifi, değerlendirme; `LoadError`). **Belirsiz:** tasarım görüntüsü yarım; açıklama satırı ve düğme tasarımla karşılaştırılamadı |

## Tanıtım sitesi

### Main
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "SALONLAR İÇİN ONLİNE RANDEVU" → "RANDEVUYLA ÇALIŞAN İŞLETMELER İÇİN ONLİNE RANDEVU"; alt bilgi metni de sektörden bağımsız | bilinçli | T-117 (1), web/tanitim/AGENTS.md |
| 2 | "omvila.com/salonunuz adresinden" → "Size özel bağlantıdan" | bilinçli | T-117 (1) (alan adı S-14) |
| 3 | Kırık görsel yer tutucuları → gerçek ürün ekran görüntüleri (hero'da panel + telefon, "Uygulama zorunlu değil" bölümünde telefon) | bilinçli | T-117 (4) |
| 4 | **Ekran görüntülerinde yasaklı ad geçiyor:** hero'daki panel takviminde personel sütunu ve kullanıcı satırı, iki telefon görüntüsünde "… Kaya için uygun saatler" (T-133'te yasaklanan ad) | hata | T-133 / kök AGENTS.md "Yasaklı ad". `web/tanitim/public/ekranlar/*.webp` T-133'ten önce (#134) üretildi; görsel olduğu için `check_forbidden_names.py` yakalamıyor. Salon paneli ve rezervasyon e2e görüntülerinden yeniden üretilmeli (koyu sürümler dahil) · **Düzeltildi (1 Ara 2026):** altı ürün görseli (açık/koyu) güncel demo verisiyle yeniden üretildi, yasaklı ad yok (#192, `web/tanitim/public/ekranlar/*.webp`) |
| 5 | Üst barda tema düğmesi, alt bilgide Açık/Koyu/Sistem seçici fazladan | bilinçli | T-129 |
| 6 | Kelime markası kalın, sıkışık "OMVILA" → geniş harf aralıklı kelime markası | bilinçli | design/tasarim-sistemleri/marka/README.md: kelime markası %12 harf aralıklı; tasarım ekranı eski logoyu gösteriyor |
| 7 | Görüntü genişliği 1440 px (tasarım daha dar çizilmiş) | bilinçli | dilim-06 karşılaştırması |

### MainMobil
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Main #1, #2, #4, #6 aynen geçerli (sektör metni, bağlantı metni, yasaklı adlı görüntüler, logo) | Main'deki gibi | Main |
| 2 | Hero'da kırık görsel → panel ekran görüntüsü; telefon görüntüsü gizli | bilinçli | T-117 (4) |
| 3 | Deneme şeridindeki iki düğme yan yana → alt alta | **karar: tasarıma dön** | Dar ekranda kırılma; tasarımda 390 px'te yan yana sığıyor · **Karar (1 Ara 2026):** deneme şeridi düğmeleri 390 px'te yan yana · **Düzeltildi (1 Ara 2026):** düğmeler 900 px altında eşit genişlikte yan yana, daha dar ekranda alt alta iner (`src/app/page.module.css`); e2e `duzen.e2e.ts` |
| 4 | Alt bilgide tema seçici fazladan | bilinçli | T-129 |

### Fiyatlar
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | "Salonunuza göre plan" → "İşletmenize göre plan"; "Küçük ve orta salonlar" → "işletmeler" | bilinçli | T-117 (1) |
| 2 | "[AYLIK FİYAT]", "[KDV NOTU]", "[PLAN SINIRI]", "[FİYAT]" yer tutucuları → "Fiyat yakında açıklanacak", "Personel sınırı / Dahil şube sayısı yakında açıklanacak" | bilinçli | S-14, T-117 (2); köşeli parantezli yer tutucu yasağı (kök AGENTS.md) |
| 3 | SSS'de beş soru → yalnız "Deneme bitince ne olur?"; cevapta "kartla ya da" yok | bilinçli | T-117 (3), T-06 |
| 4 | "Önerilen" rozeti koyu mercan zemin + beyaz yazı → açık mercan zemin + koyu yazı | **karar: tasarıma dön** | Kaynak yok; token/kontrast seçimi olabilir · **Karar (1 Ara 2026):** "Önerilen" rozeti koyu mercan + beyaz · **Düzeltildi (1 Ara 2026):** marka ölçeğine `blok-vurgu` / `blok-vurgu-metin` semantik tokenları eklendi (panel ve mobildeki aynı çift, mercan-600 + beyaz, iki temada); rozet bunları kullanır; e2e `duzen.e2e.ts` |
| 5 | Logo, tema düğmesi, alt bilgi metni ve tema seçici (Main #1, #5, #6) | bilinçli | T-117 (1), T-129, marka README |

### FiyatlarMobil
| # | Fark (tasarım → uygulama) | Öneri | Kanıt/gerekçe |
|---|---|---|---|
| 1 | Fiyatlar #1–#5 aynen | bilinçli/belirsiz (Fiyatlar'daki gibi) | Fiyatlar |
| 2 | Kontör satırlarında "Fiyat yakında açıklanacak" uzun metni iki satıra kırılıyor ("20.000 / SMS" de kırılıyor) | **karar: tasarıma dön** | dilim-06 karşılaştırmasında kayıtlı; fiyat gelince kendiliğinden düzelir. "20.000 SMS"in bölünmemesi (nowrap) yine de iyi olur · **Karar (1 Ara 2026):** "20.000 SMS" bölünmez (nowrap) · **Düzeltildi (1 Ara 2026):** paket adı `nowrap`; 900 px altında kontör satırı küçük gövde yazısıyla, "Fiyat yakında açıklanacak" 390 px'te tek satır; e2e `duzen.e2e.ts` |

## Tasarımda olmayan ekranlar

### Rezervasyon sayfası
| Görüntü | Ne | Not |
|---|---|---|
| BeklemeKatildi | Bekleme listesine katılım sonucu (Talep deseni + tercih özeti + "Salon sayfasına dön") | Yeni ekran olarak tasarıma eklenmeli (T-100 (1): sonuç ekranının tasarımı yok) |
| Degerlendir | `/d/` değerlendirme formu | Yeni ekran olarak tasarıma eklenmeli (T-100 (5): web tasarımı yok, müşteri uygulamasındaki Degerlendir uyarlandı) |
| DegerlendirZaten | `/d/` daha önce değerlendirilmiş | Degerlendir'in varyantı. Düzene bakılmalı: salon baş harfi dairesi ile onay ikonu dairesi alt alta, sola yaslı duruyor; iki daire üst üste garip görünüyor (tasarımla birlikte netleşmeli) |
| DurumBaglantiYok | Bağlantı yok (Saat adımında, çevrimdışıyken yükleme hatası) | Durumlar ekranının parçası; Durumlar #6 |
| DurumBulunamadi | Bağlantı geçersiz | Durumlar ekranının parçası |
| DurumKaporaGelmedi | Kapora gelmedi, Randevum iptal kartında | Durumlar ekranının parçası (Randevum iptal varyantına yerleşmiş hâli) |
| DurumKodSiniri | SMS kodu deneme sınırı (Bilgiler adımında) | Durumlar ekranının parçası |
| DurumOnlineKapali | Online randevu kapalı (salon kartı altında) | Durumlar ekranının parçası |
| DurumSaatDoldu | Saat az önce doldu (Onay adımında) | Durumlar ekranının parçası |
| HavaleBildirildi | "Havaleyi yaptım"dan sonra "Salon onayı bekleniyor" kutusu, buton yok | Havale'nin varyantı (S-03 tasarımda düzeltilmeli diyor; tasarıma varyant olarak eklenmeli) |
| IptalKapora | İptal alt sayfası, kapora uyarısıyla | Var olan ekranın varyantı (Iptal.png zaten kapora uyarılı çizilmiş; ayrı tasarım gerekmez) |
| MasaustuOnay | Masaüstü, Son kontrol adımı | Masaustu'nun varyantı |
| MasaustuSaat | Masaüstü, Gün ve saat adımı | Masaustu'nun varyantı |
| OnayKapora | Onay, kapora kutusu, paketsiz | Onay'ın varyantı (Onay.png kapora + paket birlikte çiziyor) |
| OnayPaket | Onay, paket + kapora | Onay'ın varyantı (Onay.png'ye en yakın hâl) |
| RandevumHavale | SMS bağlantısında kapora bekleniyor: Havale + "Plan değişti mi?" | Var olan ekranların birleşimi (Havale + Randevum); tasarıma varyant olarak eklenmeli (T-80 (5)) |
| RandevumKaporaAlindi | Randevum, "Kapora alındı (havale ile)" satırı | Randevum'un varyantı (Randevum.png kapora satırıyla çizilmiş; satır metni T-80 (5)) |
| RandevumOnayBekliyor | Randevum, "Onay bekliyor" + "Salon onayı bekleniyor" kartı | Randevum'un varyantı; tasarıma eklenmeli (T-68 (4)) |
| RandevumSureGecti | Randevum, online değişiklik süresi geçti + "Salonu ara" | Randevum'un varyantı (T-59 (4), (7)) |
| RandevumTalepIptal | Randevum, "Talebiniz iptal edildi" | Randevum'un varyantı; tasarıma eklenmeli (T-68 (5)). "reddedildi" geçmiyor |

### Tanıtım sitesi
| Görüntü | Ne | Not |
|---|---|---|
| TemaMenu | Üst bardaki tema menüsü (Açık · Koyu · Sistem, açıklama satırı) | Ürün sahibinin tasarımı var ama depoda görüntüsü yok (T-129). Tasarım görüntüsü `design/ekranlar/tanitim-sitesi/`'ne eklenmeli. Görüntüdeki hero ekran görüntüsünde de yasaklı ad var (Main #4) |

## Özet
- Karşılaştırılan çift: rezervasyon 17, tanıtım 4. Durumlar.png ayrıca 6 desenle karşılaştırıldı.
- Fark yok: Iptal, Talep (2 ekran).
- Fark satırı (Durumlar dahil, "Fark yok" satırları hariç): rezervasyon 58, tanıtım 18 (2'si Main/Fiyatlar'a atıf yapan toplu satır); toplam 76.
  - bilinçli: 48 (rezervasyon 36, tanıtım 12)
  - hata: 7 (rezervasyon 6, tanıtım 1)
  - belirsiz: 19 (rezervasyon 16, tanıtım 3)
- En önemli hata: tanıtım sitesi ekran görüntülerinde (`web/tanitim/public/ekranlar/*.webp`) yasaklı ad geçiyor (T-133). Ardından Saat adımında "Bekleme listesine katılın" girişi eksik; BeklemeTeklif geri sayımı küçük; masaüstü üst şeridi içerik kabıyla hizasız.
- Tasarımda olmayan görüntü: rezervasyon 20 (yeni ekran 2, Durumlar parçası 6, varyant 12), tanıtım 1 (TemaMenu, tasarım depoda yok).
