# Reels planı

Instagram için 13–16 saniyelik dikey tanıtım videoları. Örnek ve kalıp: `kapora/video.html` → `kapora/kapora.mp4`.

**Klasör düzeni:** her video kendi klasöründedir: `<ad>/video.html` (sahneler), `<ad>/ses.mp3` (seslendirme), `<ad>/efekt.wav` (`efekt.py`'nin ürettiği efektler; seslendirme varsa altında kısık çalar), `<ad>/gorseller/`, çıktı `<ad>/<ad>.mp4` ve `<ad>/kapak.png`. Ortak araçlar `ortak/`'tadır: `kaydet.mjs` (kayıt) ve `sesler.py` (efekt sentezi). MP4, ses ve kapak git dışıdır.

## 0. Lansman öncesi

Profilde (instagram.com/omvila.app) Aralık 2026 itibarıyla altı statik gönderi var: "Her randevu tek yerde · Yakında" duyurusu, "Randevular telefonda, defterde, mesajlarda" (tanıdık mı), "Online randevu, dört adımda", "Kapora doğrudan sizin hesabınıza", "Salonda panel, cepte uygulama", "İptal edilen saat boş kalmasın". Gönderiler marka kurallarına uyar ve kalır: ürün zaten görünür olduğu için "ürün hiç görünmez" merak haftası yapılmaz. Reels'ler bu gönderilerin hareketli eşidir; biri okutur, öteki gösterir.

Amaç: Yakında sayfasının "Haber al" listesine yönlendirmek. Her videonun sonu: "Yakında · omvila.com.tr". Lansman tarihi kesinleşmeden tarih ve geri sayım yok; ilk salonlara avantaj (ör. ek deneme süresi) ürün sahibi karar vermeden anılmaz.

| Sıra | Ad | İçerik | Eşi olan gönderi |
|---|---|---|---|
| 1 | `logo` | Amblemin hikâyesi, kelime markası, "Her randevu tek yerde.", "Yakında". Profilde sabitlenir (paylaşıldı, ses efektli) | Her randevu tek yerde |
| 2 | `kimin-icin` | "Berberler için. Kuaförler için. Spalar için. Diyetisyenler için." → "Randevuyla çalışan her işletme için." (paylaşıldı, ses efektli) | Her randevu tek yerde |
| 3 | `daginik-gun` | "Randevular her yerde." Defter, cevapsız arama, "yarın 3'te yeriniz var mı?" mesajı, aynı saate iki kişi üst üste birikir; hepsi tek takvime toplanır, çakışma engeli görünür. Seslendirmesiz (paylaşıldı, ses efektli) | Randevular telefonda, defterde, mesajlarda |
| 4 | `kapora` | § 2'deki kapora videosu; kapanış "Yakında" (paylaşıldı; sondaki "Yakında." bekleme seslendirmesinden eklendi) | Kapora doğrudan sizin hesabınıza |
| 5 | `bekleme` | § 2; kapanış "İptal edilen saat boş kalmasın." (paylaşıldı; seslendirme ve altında efektler, kapanışta "Omvila. Yakında.") | İptal edilen saat boş kalmasın |
| 6 | `gece-randevu` | § 2; kapanış "Kapalıyken de randevu alın." (paylaşıldı; seslendirme ve altında efektler) | Online randevu, dört adımda |
| 7 | `hatirlatma` | § 2; kapanış "Unutulan randevu kalmasın." (paylaşıldı; seslendirme ve altında efektler) | Randevular telefonda, defterde… |
| 8 | `telefondan` | Salonda bilgisayar yok; kayıt, kurulum ve günlük işler OMVILA İşletme'de (Dilim 10). Kapanış "Salonunuz cebinizde." (hazır; seslendirme ve altında efektler) | Salonda panel, cepte uygulama |
| 9 | `tekrar-randevu` | Düzenli müşteri olağan aralığını geçti; Müşteriler › Tekrar zamanı listesi, salon arar, "Arandı" (Dilim 7). OMVILA müşteriye mesaj göndermez. Kapanış "Düzenli müşteriniz kaybolmasın." (hazır; seslendirme ve altında efektler, 13,5 sn) | — |
| 10 | `sadakat` | Kâğıt damga kartı yerine her tamamlanan randevuda damga, hedefe ulaşınca hediye hizmet; müşteri ilerlemeyi telefonda görür (Dilim 8). Bildirim gitmez. Kapanış "Kartı kaybolmayan sadakat." (hazır; seslendirme ve altında efektler, 14 sn) | — |
| 11 | `urun-stok` | Raftaki ürünün kaçı kaldı; ürün kasaya yazılır, stoktan düşer, azalan ürün işaretlenir (Dilim 11). Yalnız salonda satış. Kapanış "Raftaki ürün de kayıtlı." (hazır; seslendirme ve altında efektler, 11 sn) | — |
| 12 | `hediye-ceki` | Salonda hediye çeki satılır, müşteri kodla kullanır, tutar hesaptan düşer (Dilim 9). Para salonun kasasına girer; online satış yok. Kapanış "Hediyesi salonunuzdan." (hazır; seslendirme ve altında efektler, 13 sn; H-06 yüzünden tam ekran yerine kırpılmış ekran parçaları) | — |
| — | hikâye anketleri | **Ertelendi (17 Aralık 2026):** takipçi az; anket ya boş kalır ya da birkaç yanıtla yanıltır. Takipçi sayısı anlamlı yanıt alınacak düzeye gelince açılır, açılıştan sonra da olabilir. Reels değil hikâye: "Haftada kaç müşteriniz gelmiyor?", "Randevuları nerede tutuyorsunuz?" O zamana kadar hikâyede yeni videolar ve "Haber al" bağlantısı paylaşılır. | — |
| Lansman | `yayinda` | Logo animasyonu + "Artık yayında." + "31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın. · Kart bilgisi gerekmez · omvila.com.tr" (açılış kampanyası, 26 Aralık 2026 – 31 Ocak 2027) (hazır, 11 sn; efektler ve 4. saniyeden başlayan kısa seslendirme: "Omvila artık yayında. Otuz bir Ocak'a kadar kaydolun, otuz gün ücretsiz kullanın."; açılış günü paylaşılır); ardından § 2'nin kalanı | — |
| Lansman (reklam) | `yayinda-uzun` | Reklam için 25,5 sn: dert (defter, cevapsız arama, "Yarına yer var mı?"), "Artık yayında.", online randevu, SMS hatırlatma, kapora, kasa/paket/prim, "31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın. · Kart bilgisi gerekmez" (açılış kampanyası). Ses kapalı izlenebilsin diye her cümle ekranda; başlık ilk karede hazır; önemli her şey 4:5 akış kırpmasında. Ekranlar diğer videolardan (hazır: seslendirme ve altında efektler, 25,5 sn; reklam metni § 5) | — |
| Profil | `bir-saat` | Tek bir saatin hikâyesi: "Salı 14:30". Ayşe gelmez, saat boş geçer; kadran geri sarılır ve aynı saat OMVILA ile yeniden yaşanır: gece bağlantıdan seçilir, bir gün önce hatırlatma gider, Ayşe haber verince saat bekleme listesindeki Buse'ye geçer, Geldi, Tamamlandı; kart dolu bir günün takvimine oturur. "Saatleriniz boş kalmasın. Bize yazın, 10 dakikada gösterelim." Konuşmasız, 29 sn; ürün ekranı, tarih, fiyat ve kampanya yok, bütün işletme türlerine uyar. Profilde paylaşılır ve sabitlenir (ürün sahibi kararı, 2 Ocak 2027), mesajla gönderilmez; gönderi metni § 5 | — |
| Mesajla | `randevu-akisi` | Müşterinin telefonunda randevu baştan sona alınır: bağlantı, hizmet, kişi, gün ve saat, ad ve kod, "Randevunuz onaylandı". Aynı randevu salonun takviminde belirir, hatırlatma SMS'i gider. "Siz işinizdeyken randevu alınır. Aklınıza takılanı bu mesajdan sorun." Konuşmasız, altyazılı, 25 sn; gerçek ekranlar (rezervasyon sayfası ve OMVILA İşletme, test verisi). Instagram mesajına cevap verene gönderilir, profilde paylaşılmaz ([takip-metinleri.md](../satis-gorusmesi/takip-metinleri.md)) | — |
| Mesajla (yedek) | `tanisma` | `yayinda-uzun`'un tarihsiz sürümü: dert, on iki işletme türü, online randevu, SMS hatırlatma, kapora, kasa/paket/prim. Kapora, kasa ve paketi de görmek isteyene gönderilir. Seslendirme `yayinda-uzun`'dan kesilir (`ses.py`; yeni kayıt gerekmez), 26,5 sn | — |
| Tanıdık an 1 | `cumartesi` | "Cumartesi 10:00 için" mesaj, cevapsız arama, Instagram mesajı ve iki isimli defter kartı düşer, aynı saatin üstüne yığılır: "Saat bir, isteyen beş." → "Kime 'evet' dediniz?" Çözüm gösterilmez, OMVILA yalnız sondaki imzada (taslak, 12,5 sn: seslendirmesiz; ses ortam, olay sesleri ve yükselen ritimden oluşur; § 5 Tanıdık an) | — |
| Tanıdık an 2 | `yoldayim` | 14:00 randevusu "Yoldayım, 5 dk" yazar; saat 14:12, 14:25, 14:38'e atlar, mesajlar gelir ("Az kaldı", "Park yeri arıyorum", "Geldim sayılır"). Sonra günün takvimi domino gibi kayar: "Bir gecikme, bütün gün kayar." Çözüm gösterilmez (taslak, 12,5 sn: seslendirmesiz; ortam, mesaj ve saat sesleri, her gecikmede yarım ton inen bas; § 5 Tanıdık an) | — |
| Tanıdık an 3 | `gece-mesaj` | 23:40, salon kapalı: kilit ekranına SMS ve Instagram mesajları düşer ("Yarın yeriniz var mı?", "Fiyat ne?", "Kaçta açıyorsunuz?"): "Salon kapandı. Mesai bitmedi." Sabah 08:30'da aynı kişiler takvimde online randevuyla: "Bağlantınız gece de çalışır." Uygulama bildirimi gösterilmez (K4), fiyatın cevabı yok (taslak, 12,5 sn: seslendirmesiz; gece odası, titreşim, alçak akor; sabahta kuş ve aydınlık arpej; § 5 Tanıdık an) | — |
| Lansman sonrası | `kurucu` | Kurucunun kameraya 30–40 sn konuşması: neden, hangi dert. Kurucu kameraya hazır olduğunda; metni biz hazırlarız | — |

1–7 Aralık 2026'da paylaşıldı. 8–12, açılış tarihi belli olmadığı için hesabı açılışa kadar canlı tutar; açılıştan önce çıkarsa "Yakında" ile, sonra çıkarsa "On dört gün ücretsiz deneyin" ile biter (yalnız kapanış sahnesi ve son cümle değişir).

Profil: biyografi bağlantısı omvila.com.tr (Yakında sayfası, "Haber al" formu); öne çıkan hikâyeler "Omvila nedir", "Soru-cevap", "Kimin için" yayında; `logo` sabitli. Mevcut gönderiler silinmez; sıfırdan başlamak istenirse Instagram'ın "Arşivle" seçeneği kullanılır (geri alınabilir).

## 1. Kalıp

Her video aynı dört sahneyle kurulur. İzleyen ilk saniyede derdi tanır, son saniyede markayı görür.

| Sahne | Süre | Ekranda | Ses |
|---|---|---|---|
| 1 · Dert | 0–3 sn | İki satırlık başlık (ikinci satır mercan), dertli an: bir kart, bir durum etiketi | Derdi soru ya da kısa yargıyla söyler |
| 2 · Çözüm | 3–7 sn | Başlık (ikinci satır petrol), müşterinin gördüğü ekran telefonda | Çözümü tek cümleyle söyler |
| 3 · An | 7–11 sn | Salonun gördüğü ekran, dokunuş halkası, sonuç bildirimi | İşin bittiği anı söyler |
| 4 · Kapanış | 11–15 sn | Koyu zemin, logo, tek cümlelik vaat, şerit, omvila.com.tr | "Omvila. On dört gün ücretsiz deneyin." |

Sabitler:

- **Boyut:** 1080×1920, 30 fps. Üstte ~220 px, altta ~380 px Instagram arayüzü kalır; yazı ve önemli öğe bu alana girmez.
- **Renk ve yazı:** yalnız marka tokenları (`marka.css`), Plus Jakarta Sans. Başlıkta mercan yalnız dert satırında, petrol çözüm satırında.
- **Ses:** bütün seride aynı ses. Atakan (ElevenLabs), model Eleven v4, Stability 50, Similarity 75. Metin satır satır, araya `…` ile nefes. "Omvila" tek kelime okunur.
- **Ekranlar:** gerçek ürün ekranı, demo verisiyle, 3 kat çözünürlükte (bkz. § 4). Tasarım PNG'si ya da sitedeki küçük kopya kullanılmaz.
- **Kapak ve ızgara:** profil ızgarası videonun ortadaki 1080×1440'ını gösterir (y 240–1680). İlk kare gönderilerle aynı düzendedir: sol üstte mercan büyük harfli etiket (ör. "KAPORA"), sağ üstte küçük yatay logo, y ≈ 340’ta (kırpımın üstünden ~100 px pay); başlık altında. Kapak karesi HTML'deki `<meta name="kapak" content="<sn>">` ile seçilir, `kaydet.mjs` onu `<ad>/kapak.png` olarak da yazar; Instagram'da kapak olarak bu görsel yüklenir.
- **Metin kuralları:** "siz" hitabı; ünlem, emoji, "lütfen", "başarıyla", "kolayca", "sadece" yok. Uydurma sayı ("yüzde 40 daha az gelmeyen") ve müşteri yorumu yok; ekrandaki demo rakamları seslendirmede söylenmez.
- **Söz verme sınırları:** kapora doğrudan işletmenin hesabına; WhatsApp (kanal canlıda çalışana kadar), salon keşfi, kartla abonelik ödemesi ve fiyat anılmaz; "güzellik sektörü" diye daraltılmaz. Hediye çekinde geçerlilik süresi, süresi dolan bakiye ve iade anılmaz; bunlar hukuk teyidini (H-06) bekliyor. Kontör ürünün her yerinde "mesaj kontörü"dür (bir mesaj bir kontör; T-176), "SMS kontörü" denmez.
- **Kapsam dışı vaat yok:** OMVILA tekrar randevu ve sadakat için müşteriye mesaj göndermez (kampanya iletisi, İYS); ürün yalnız salonda satılır, online satış yok. Seslendirme "hatırlatır", "haber verir" gibi bir mesajı ima etmez.

## 2. Seri

Sıra, en sık duyulan dertten başlar. Her satırdaki süre ve sayılar `docs/alan/sureler-ve-ayarlar.md`'deki varsayılanlardır; değişirse metin de değişir.

| # | Ad | Dert (sahne 1) | Çözüm ve an (sahne 2–3) | Ekranlar | Durum |
|---|---|---|---|---|---|
| 1 | `kapora` | Müşteri gelmedi, saat boşa gitti | Daha önce gelmeyenden kapora; havale gelince "Kapora geldi" | Rezervasyon `Havale`, panel `RandevuPanelHavale` | Hazır |
| 2 | `hatirlatma` | Müşteri randevuyu unuttu | 1 gün ve 2 saat önce SMS kendiliğinden gider; uygulaması olana bildirim | SMS ve kilit ekranı bildirimi çizildi (metinler `bildirimler.md` şablonlarından, kilit ekranı `PushMusteri` düzeninde) | Hazır (seslendirmeli) |
| 3 | `bekleme` | İptal geldi, saat boş kalacak | Saat bekleme listesindekine teklif edilir, 15 dk onun için tutulur | Rezervasyon `BeklemeTeklif` (panel listesi şeritli ve küçük kaldığı için salon tarafı kartla anlatıldı) | Hazır (seslendirmeli) |
| 4 | `gece-randevu` | Saat 23:40, telefonunuz sessizde | Müşteri bağlantınızdan üye olmadan randevu alır; sabah takvimde görürsünüz | Rezervasyon `Saat` (gün şeridi kırpıldı), `Basari`; sabah takvimi çizildi (panel `Main` görüntüsünde başka tarih ve şeritler var) | Hazır (seslendirmeli) |
| 5 | `baglanti-qr` | Instagram'dan "fiyat ne, yer var mı" mesajları | Bağlantı hikâye görseliyle paylaşılır, QR kart tezgâhta durur; müşteri boş saati kendisi seçer | İşletme `RezervasyonSayfasi`, QR kartı ve hikâye görseli (adres omvila.com.tr ile geçici çizildi), rezervasyon `Saat` (gece-randevu ile aynı kırpma) | Hazır: seslendirme ve altında efektler, 16,1 sn |
| 6 | `kapida-sira` | Randevusuz gelen müşteri ne kadar bekleyecek | Kapıda sıra: kim bekliyor, tahmini süre; sırası gelince randevuya çevir | İşletme `Sira`, `SiraEkle` (yalnız panel kısmı, Sıra'nın üstüne kayar) | Hazır: seslendirme ve altında efektler, 16,1 sn |
| 7 | `gelmedi` | 15 dakika geçti, müşteri yok | Randevu kendiliğinden "Gelmedi" olur; geldiyse geri alınır; iki kez gelmeyen riskli sayılır | İşletme randevu ayrıntısı (Gelmedi), "Gelmedi işaretini geri al" paneli, müşteri kartı ("2 kez gelmedi"); üçü bu video için geçici golden testiyle çizildi, testler depoya girmedi. Kapora çipinde "Kapora ayarı sizde" | Hazır: seslendirme ve altında efektler, 17,9 sn |
| 8 | `kasa` | Gün bitti, kasa tuttu mu | Tamamla ve ödeme al; günün tahsilatları; günü kapat | İşletme `OdemeAl` ve `GunKapat` (yalnız alttan açılan panel, `BugunSahip` ve `Kasa`nın üstüne kayar), `Kasa` | Hazır: seslendirme ve altında efektler, 15,6 sn |
| 9 | `prim` | Ay sonu prim hesabı | Prim kendiliğinden hesaplanır; personel kendi primini görür | İşletme `Raporlar` (Personel ve prim satırları), personelin `Primim` ekranı | Hazır: seslendirme ve altında efektler, 16,2 sn |
| 10 | `paket` | 10 seanslık paketin kaçı kaldı | Paket satılır, seans her randevuda düşer, müşteri kalanını görür | İşletme `PaketSat`, `MusteriKartiPaketler` (seansın düşmesi ekranın üstüne çizilir: 3/5 → 2/5), müşteri `Paketlerim` | Hazır: seslendirme ve altında efektler, 15,5 sn |
| 11 | `gecis` | Eski programdan geçmek gözünüzü korkutuyor | Müşteri listesi CSV ile gelir, aynı kişiler birleşir; veri size aittir | Panel `MusteriIceAktar`, `Musteriler` (e2e, 2x; deneme ve kontör şeritleri kırpıldı), dizüstü çerçevesi | Hazır: seslendirme ve altında efektler, 16,6 sn |
| 12 | `deneme` | Kart bilgisi istemeyen deneme var mı | 31 Ocak'a kadar kaydolana 30 gün ücretsiz, kart gerekmez, 400 mesaj kontörü hediye (açılış kampanyası) | İşletme `Kayit` ("Ücretsiz deneme, kart gerekmez" satırı); kart ve kontör hediyesi çizim (kontör ekranı WhatsApp'ı andığı, abonelik ekranında tutar ve IBAN olduğu için kullanılmaz) | Hazır: seslendirme ve altında efektler, 13,8 sn |
| 14 | `onay` | Online randevu kontrolden çıkar mı | "Randevular onayımla kesinleşsin" açılır; talep Bildirimler'de tek dokunuşla onaylanır, müşteriye haber gider | İşletme `Randevu kuralları` (anahtarın kapalı hâli üstüne çizildi), `Bildirimler`; müşteri mesajı `appointment.approved` metninden çizildi | Taslak: seslendirme ve altında efektler, 14,7 sn; sahneler `uret.py` ile `zaman.json`'dan üretilir |
| 15 | `musteri-karti` | Geçen sefer ne yapılmıştı | Kart açılır: geçmişte hizmet, personel, tarih; not; Paketler sekmesi; ziyaret sayısı | İşletme `MusteriKarti` (uzun çekim, Not için kayar) ve `MusteriKartiPaketler`; çekimde satır ve paket tutarları çıkarıldı, Toplam "—" (fiyat yok) | Taslak: seslendirme ve altında efektler, 15 sn; sahneler `uret.py` ile `zaman.json`'dan üretilir |
| 16 | `personel` | Ekip büyüdü, herkes her şeyi görmeli mi | Personel kendi telefonuyla girer, yalnız kendi takvimini görür; rolü sahip verir; müşteri numarası personelde maskeli | İşletme `Personel`, `PersonelRol`, `PersonelYetkileri`, personel oturumunda `Takvimim` (geçici golden testi, depoya girmedi) ve `MusteriKartiYeni` (maskeli numara); rol paneli `Personel` üstüne kayar | Taslak: seslendirme ve altında efektler, 15 sn; sahneler `uret.py` ile `zaman.json`'dan üretilir |
| 17 | `ozel-gun` | Salon bir gün kapalı, randevu bağlantısı hâlâ açık mı | Özel gün eklenir, o gün online randevuya kapanır (müşterinin gün şeridinde "Kapalı"); uzun ya da kısa günde yalnız o günün saati değişir | İşletme `CalismaSaatleri` (Özel günler ve tatiller: 14 Şubat Uzun gün 09:00–22:00, 17 Şubat Eğitim günü kapalı), `OzelGunEkle`, `OzelGunEkleOzelSaat`; üçü geçici golden testiyle 3x çizildi, test depoya girmedi; müşterinin gördüğü "Kapalı" ve özel saat rozetle gösterilir | Taslak: seslendirme ve altında efektler, 15 sn; sahneler `uret.py` ile `zaman.json`'dan üretilir |
| 18 | `tekrarlayan` | Düzenli müşteri dört haftada bir gelir, her seferinde baştan mı yazılır | Yeni randevu'da "Tekrar › 4 haftada bir"; sonrakiler takvime kendiliğinden yazılır; iptalde "Yalnız bu randevu" ya da "Bu ve sonrakiler" | İşletme `YeniRandevu` (Tekrar'a kaydırılmış; alt çubuktaki tutar zemin rengiyle örtüldü) ve iptal alt sayfası (iki seçim); geçici golden testiyle 3x çizildi, test depoya girmedi; sonraki tarihler rozetle | Taslak: seslendirme ve altında efektler, 20,6 sn; sahneler `uret.py` ile `zaman.json`'dan üretilir |
| 19 | `surukle` | Müşteri saatini değiştirmek istiyor, randevu silinip yeniden mi yazılır | Salon panelinin takviminde randevu sürüklenip yeni saate ya da başka personele bırakılır; ipucu "… taşı · 14:00–14:45 · müşteriye mesaj gider"; dolu saate bırakılırsa randevu geri döner, "Saat dolu" | Taslak (20,6 sn) |
| 20 | `sayfa-galeri` | Müşteri bağlantıyı açıyor, salonu hiç görmemiş | Rezervasyon sayfası ayarında galeriye salon fotoğrafları eklenir, sıralanır, kapak rengi seçilir; müşteri bağlantıda hizmeti seçmeden önce salon kartını ve fotoğraf şeridini görür | Taslak (18,8 sn) |
| 21 | `sessiz-saat` | Randevu 09:00, iki saat önceki hatırlatma 07:00'ye düşüyor | Hatırlatma zamanlarını salon seçer; sessiz saate denk gelen hatırlatma 08:00'e kayar; doğrulama kodu ve kapora mesajı hemen gider | Taslak (16,9 sn) |
| 13 | `whatsapp` | Müşteri mesajı görmedi | Randevu ve hatırlatma WhatsApp'tan gider; ulaşmazsa SMS (T-176, T-177) | Kanal canlıda açılınca belirlenir | Kanal canlıda çalışınca yazılır |


"Metin": seslendirme taslağı aşağıda, ürün sahibinin onayını bekliyor.

Ekranlar mümkün olduğunca OMVILA İşletme'den alınır: Dilim 10 ile salon işleri telefonda da yapılıyor ve videodaki telefon çerçevesine panel tablosundan iyi oturuyor. Panel ekranında deneme ve kontör şeritleri, tablolarda okunmayan yazı kalır (bkz. § 4).

## 3. Seslendirme taslakları

Her biri ~14 saniye. Satır sonları ElevenLabs'te kısa nefes olur. Köşeli parantezli etiketler Eleven v4 ton etiketidir.

**2 · hatirlatma**
```
[warm] Müşteri randevuyu unuttu mu?
Koltuk boş kaldı.

[confident] Omvila, randevudan bir gün… ve iki saat önce hatırlatır.
SMS kendiliğinden gider.

[cheerful] Uygulaması olan müşteriye… bildirim olarak.

[warm] Omvila. On dört gün ücretsiz deneyin.
```

**3 · bekleme**
```
[warm] İptal geldi.
O saat boş mu kalacak?

[confident] Saat, bekleme listesindeki müşteriye teklif edilir.
On beş dakika… onun için tutulur.

[cheerful] Kabul etti mi? Randevu takviminizde.

[warm] Omvila. On dört gün ücretsiz deneyin.
```

**4 · gece-randevu**
```
[warm] Saat gece on bir buçuk.
Telefonunuz sessizde.

[confident] Müşteriniz bağlantınızdan… üye olmadan randevu alır.

[cheerful] Sabah takviminizi açarsınız.
Randevu orada.

[warm] Omvila. On dört gün ücretsiz deneyin.
```

**5 · baglanti-qr**
```
[warm] "Yarına yer var mı?"
Gün boyu aynı mesaj.

[confident] Rezervasyon bağlantınızı… hikâyenizde paylaşın.
Karekod kartını tezgâha koyun.

[cheerful] Müşteri boş saati kendisi seçer.

[warm] Omvila. Otuz bir Ocak'a kadar kaydolun, otuz gün ücretsiz kullanın.
```

**6 · kapida-sira**
```
[warm] Randevusuz müşteri geldi.
Ne kadar bekleyecek?

[confident] Kapıda sırada kimin beklediğini… ve tahmini süreyi görürsünüz.

[cheerful] Sırası gelince… tek dokunuşla randevuya çevirin.

[warm] Omvila. Otuz bir Ocak'a kadar kaydolun, otuz gün ücretsiz kullanın.
```

**7 · gelmedi**
```
[warm] On beş dakika geçti.
Müşteri yok.

[confident] Randevu kendiliğinden… gelmedi olarak işaretlenir.
Geç geldiyse geri alırsınız.

[cheerful] İki kez gelmeyen müşteriden… bir dahaki sefere kapora istenir.

[warm] Omvila. Otuz bir Ocak'a kadar kaydolun, otuz gün ücretsiz kullanın.
```

**8 · kasa**
```
[warm] Gün bitti.
Kasa tuttu mu?

[confident] Randevu biterken ödemeyi yazın.
Nakit, kart, havale… hepsi tek listede.

[cheerful] Günü kapatın… rakamlar hazır.

[warm] Omvila. Otuz bir Ocak'a kadar kaydolun, otuz gün ücretsiz kullanın.
```

**9 · prim**
```
[warm] Ay sonu geldi.
Prim hesabı yine kâğıtta mı?

[confident] Omvila, her personelin primini… kendiliğinden hesaplar.

[cheerful] Ekibiniz de kendi primini… telefonundan görür.

[warm] Omvila. Otuz bir Ocak'a kadar kaydolun, otuz gün ücretsiz kullanın.
```

**10 · paket**
```
[warm] On seanslık paket.
Kaçı kaldı?

[confident] Paketi satarsınız… her randevuda seans kendiliğinden düşer.

[cheerful] Müşteriniz de kalan seansını… telefonundan görür.

[warm] Omvila. Otuz bir Ocak'a kadar kaydolun, otuz gün ücretsiz kullanın.
```

**11 · gecis**
```
[warm] Eski programdan geçmek mi?
Gözünüz korkmasın.

[confident] Müşteri listenizi… dosyayla getirirsiniz.
Aynı kişiler birleşir.

[cheerful] Ve müşterileriniz… her zaman size aittir.

[warm] Omvila. Otuz bir Ocak'a kadar kaydolun, otuz gün ücretsiz kullanın.
```

**12 · deneme**
```
[warm] Denemek için kart bilgisi mi?
Gerek yok.

[confident] Telefon numaranızla kaydolun.
Otuz bir Ocak'a kadar kaydolana… otuz gün ücretsiz.

[cheerful] Dört yüz mesaj kontörü de… bizden.

[warm] Omvila. Bugün başlayın.
```

**Lansman (reklam) · yayinda-uzun**
```
[warm] Randevular hâlâ… defterde, mesajda, aramalarda mı?

[confident] Omvila artık yayında.
Müşteriniz bağlantınızdan… gece gündüz randevu alır.
Hatırlatma kendiliğinden gider.
Gelmeyenden kapora istersiniz… havale doğrudan size.

[cheerful] Kasa, paket, prim… hepsi telefonunuzda.

[warm] Omvila. Otuz bir Ocak'a kadar kaydolun, otuz gün ücretsiz kullanın.
```

### Yeni lansman öncesi videolar (§ 0, 8–12)

Kapanış "Omvila. Yakında."; açılıştan sonra çıkarsa "Omvila. On dört gün ücretsiz deneyin."

**8 · telefondan**
```
[warm] Salonda bilgisayar yok mu?
Gerek yok.

[confident] Telefon numaranızla kaydolun.
Saatler, hizmetler, ekibiniz… hepsi telefondan kurulur.

[cheerful] Kasa, paket, stok… cebinizde.

[warm] Omvila. Yakında.
```

**9 · tekrar-randevu**
```
[warm] Her ay gelen müşteriniz…
bu ay hiç uğramadı mı?

[confident] Omvila, her müşterinin ne sıklıkla geldiğini bilir.
Zamanı geçeni listeler.

[cheerful] Siz arayın… arandı diye işaretleyin.

[warm] Omvila. Yakında.
```

**10 · sadakat**
```
[warm] Kâğıt damga kartı…
yine kayboldu mu?

[confident] Her tamamlanan randevuda… damga kendiliğinden eklenir.

[cheerful] Hedefe ulaşınca hediye hizmet hazır.
Müşteriniz kartını telefonundan görür.

[warm] Omvila. Yakında.
```

**11 · urun-stok**
```
[warm] Raftaki şampuandan…
kaç tane kaldı?

[confident] Ürünü kasaya yazın… stoktan kendiliğinden düşer.

[cheerful] Azalan ürün… listede işaretlenir.

[warm] Omvila. Yakında.
```

**12 · hediye-ceki**
```
[warm] Müşteriniz hediye almak istiyor.
Salonunuzdan bir çek olsa?

[confident] Hediye çekini salonda satın… kodunu müşteriye verin.

[cheerful] Kod randevuda girilir… tutar hesaptan düşer.

[warm] Omvila. Yakında.
```

### Açılış sonrası ürün videoları (§ 5, 11 Ocak – 7 Şubat takvimi)

**onay**
```
[warm] Online randevu açmak istiyorsunuz… ama takvim kontrolünüzden çıkmasın.

[confident] Randevular… sizin onayınızla kesinleşsin.

[confident] Talep düşer, tek dokunuşla onaylarsınız… müşteriye haber gider.

[warm] Omvila. Otuz bir Ocak'a kadar kaydolun, otuz gün ücretsiz kullanın.
```

**personel**
```
[warm] Ekibiniz büyüdü… herkes her şeyi görmeli mi?

[confident] Her personel kendi telefonuyla girer… yalnız kendi takvimini görür.

[confident] Rolü siz verirsiniz; müşterinin numarası personelde gizli kalır.

[warm] Omvila. Otuz bir Ocak'a kadar kaydolun, otuz gün ücretsiz kullanın.
```

Notlar: personelin gördüğü (`calendar.view` K, `customer.phone.view` yok) `roller-yetkiler.md` matrisinden. Personelin kendi randevusunu iptal etmesi ve kapora işaretlemesi Personele ek yetkiler'den açılır; videoda anılmaz. Prim ("Primim") ve izin girme anılmaz.

**ozel-gun**
```
[warm] Salon bir gün kapalı… ama randevu bağlantınız hâlâ açık mı?

[confident] Özel gün eklersiniz… o gün online randevuya kapanır.

[confident] Uzun bir gün mü? Yalnız o günün saatlerini değiştirirsiniz.

[warm] Omvila. On dört gün ücretsiz deneyin.
```

Notlar: özel gün haftalık saatlerin yerine geçer; kapalı günde müşterinin gün şeridinde "Kapalı" yazar ve seçilemez, özel saatte yalnız o aralık verilir (Dilim 2, Dilim 10; `DayStrip`, `SpecialDaySheet`). Ad alanı "takvimde ve müşterinin göreceği kapalı gün notunda yazar". O güne önceden alınmış randevuların ne olacağı anılmaz. Örnek günler uydurmadır; 14 Şubat Sevgililer Günü'ne denk gelir.

**tekrarlayan**
```
[warm] Düzenli müşteriniz her dört haftada bir geliyor… her seferinde yeniden mi yazacaksınız?

[confident] Randevuyu bir kez girersiniz, "dört haftada bir" dersiniz… sonrakiler takvime kendiliğinden düşer.

[confident] Bir kez gelemeyecekse yalnız o randevuyu iptal edersiniz… bırakırsa, bu ve sonrakileri.

[warm] Omvila. On dört gün ücretsiz deneyin.
```

Notlar: Yeni randevu'da "Tekrar": Tekrarlanmasın, Her hafta, 2 haftada bir, 4 haftada bir (`AppointmentSeries`, v1 yalnız haftalık 1/2/4); seri `ExtendRecurringSeries` işiyle ileriye üretilir, süre ve sayı anılmaz. Çakışan tekrar eklenmez, salona söylenir ("… tekrar çakıştığı için eklenmedi"); videoda anılmaz. İptalde "Tekrarlayan randevu: Yalnız bu randevu / Bu ve sonrakiler" (`CancelSheet`); saat değiştirmede yalnız o randevu değişir. Ekranlar: İşletme `YeniRandevu` (Tekrar bölümü, "4 haftada bir" seçili) ve iptal alt sayfası ("Bu ve sonrakiler"), geçici golden testiyle 3x; sonraki tarihler rozetle gösterilir. Müşteri adı demo verisinden.

**surukle**
```
[warm] Müşteri arıyor… "Saatimi biraz ileri alabilir miyiz?"

[confident] Randevuyu tutun, yeni saate sürükleyin… müşteriye yeni saati bildiren mesaj kendiliğinden gider.

[confident] İsterseniz başka bir personele taşıyın… saat doluysa randevu geri döner; iki randevu üst üste binmez.

[warm] Omvila. On dört gün ücretsiz deneyin.
```

Notlar: Sürükle-bırak yalnız salon panelinin takviminde (web; Dilim 2 KK12); İşletme uygulamasında yok, videoda telefon gösterilmez. Bırakırken ipucu: "Zeynep Aksoy'a taşı · 14:00–14:45 · müşteriye mesaj gider" (`CalendarPage.describeDrop`); dolu yere bırakılırsa blok geri döner, "Saat dolu: … artık boş değil." Müşteriye `appointment.rescheduled` gider; kanal anılmaz ("mesaj"). Mesai dışına taşımada "Yine de taşı" onayı videoda yok. Ekran: `design/ekranlar/salon-paneli/TakvimSaltOkunur.png`'nin takvim kartı (aynı gün verisi; salt okunur şeridi ve tutarlı özet kartları kırpıldı); sürükleme, ipucu ve "Saat dolu" uyarısı videoda canlandırılır (`uret.py`).

**sayfa-galeri**
```
[warm] Müşteri bağlantınızı açtı… salonunuzu hiç görmedi.

[confident] Rezervasyon sayfanıza salonunuzun fotoğraflarını ekleyin… sıralayın, kapak rengini seçin.

[confident] Müşteri hizmeti seçmeden önce salonunuzu görür… randevusunu da aynı sayfadan alır.

[warm] Omvila. On dört gün ücretsiz deneyin.
```

Notlar: Galeri `BrandGallery` (T-165): fotoğraflar salon kartının altında yatay şeritte, 4:3 kırpılır; galeri boşsa şerit çizilmez (`SalonGallery`). Kapak rengi `BookingPageSettings.CoverColorToken` (petrol, mercan, kum), salon başlığının zemini. En çok fotoğraf sayısı ayardan gelir, anılmaz. "Müşteriye not" (`PreAppointmentNote`) yalnız müşteri uygulamasının randevu ekranında gösteriliyor, web rezervasyon sayfasında gösterilmiyor (20 Aralık 2026 itibarıyla); bu yüzden videoda yok. Değerlendirmeler ve puan anılmaz (davet yalnız push, K4). Ekranlar: İşletme `RezervasyonSayfasi` (Galeri ve Görünüm) ve rezervasyon sayfası `Main`'in üst kısmı (salon kartı ve fotoğraf şeridi; puan satırı örtülür, hizmet listesi ve tutarlar kırpılır). Sahne yüzeyden bağımsız anlatılır; panelde de Ayarlar › Rezervasyon sayfası.

**sessiz-saat**
```
[warm] Randevu sabah dokuzda… iki saat önceki hatırlatma, yedide mi gitsin?

[confident] Hatırlatma zamanlarını siz seçersiniz… gece ya da sabah erkene denk gelen, sabah sekize kayar.

[confident] Doğrulama kodu ve kapora mesajı beklemez… hemen gider.

[warm] Omvila. On dört gün ücretsiz deneyin.
```

Notlar: Sessiz saat 22:00–08:00, şube yerel saati (`QuietHoursLocal`, platform ayarı; müşteri tarafında salon değiştiremez, bu yüzden "siz seçersiniz" yalnız hatırlatma zamanları için). `ReminderPlanner`: başlangıç − ofset sessiz saate düşerse 08:00'e kayar; kayan an randevudan sonraya düşerse atlanır; varsayılan ofsetler 1 gün ve 2 saat önce, salon ekler veya kaldırır. Kod, kapora ve bekleme teklifi kaydırılmaz (`bildirimler.md`). İşletme push'unun sessiz saati anılmaz (uygulama mağazada değil, K4). Kanal adı anılmaz: mesaj balonu yalnız "Hatırlatma: Bugün 09:00'da … randevunuz var." metniyle, kanal ve gönderen adı olmadan çizilir. Ekranlar: panel `AyarlarBildirim`'in Hatırlatmalar kartı (açıklama satırı WhatsApp ve uygulama andığı için örtülür) ve çizim mesaj ekranı; saat 07:00'den 08:00'e kayar.

**musteri-karti**
```
[warm] Müşteri koltukta… geçen sefer ne yapılmıştı?

[confident] Müşteri kartını açın: hangi hizmet, kim yaptı, ne zaman… hepsi orada.

[confident] Notu, paketi, kaç kez geldiği… tek kartta.

[warm] Omvila. Otuz bir Ocak'a kadar kaydolun, otuz gün ücretsiz kullanın.
```

Notlar:

- **7 · gelmedi:** "iki kez gelmeyenden kapora" yalnız işletme kaporayı "riskli müşterilerden" seçtiyse doğrudur (varsayılan). Ekranda "isterseniz" alt yazısı gösterilir.
- **8 · kasa:** "kart" burada salonun kendi POS'uyla aldığı ödemenin kaydıdır; OMVILA kartla ödeme almaz. Seslendirme "kartla ödeme alın" demez.
- **12 · deneme:** kontör deneme hediyesidir (`TrialCredits`, S-14): kampanyada 400, 1 Şubat'tan sonra 200. SMS sağlayıcısı kesinleşti (T-03, Mutlucell); kontör hem WhatsApp hem SMS mesajında kullanıldığı için seslendirme "mesaj kontörü" der.
- **5 · baglanti-qr:** hikâye görseli ve QR kartı OMVILA İşletme › Rezervasyon sayfasından paylaşılır (C5).
- **8 · telefondan:** kayıt, kurulum, kasa, paket ve ürün işleri İşletme'de var (Dilim 10, 11). CSV, birleştirme, Google Takvim ve ikinci şube webde kalır; seslendirme "her şey telefonda" demez.
- **9 · tekrar-randevu:** olağan aralık en az 3 ziyaretten hesaplanır, aralığın 1,5 katı geçince liste gelir (`RebookMinVisits`, `RebookOverdueFactor`). OMVILA müşteriye mesaj göndermez; salon arar. Liste Personel rolünde görünmez.
- **10 · sadakat:** hedef ve hediye hizmeti salon seçer (2–50 randevu); demo verisinde 10 randevuda bir Fön. Seslendirme sayı söylemez. İlerleme bildirimle gitmez; müşteri rezervasyon sayfasındaki Randevum'da ve müşteri uygulamasındaki Paketlerim'de görür.
- **11 · urun-stok:** ekranlar İşletme `Urunler`, `UrunSat`, `OdemeAlUrun`. Satış yalnız salonda; stok eksiye düşebilir, azalan ürün için bildirim yok ("listede işaretlenir" bu yüzden).
- **12 · hediye-ceki:** ekranlar İşletme `HediyeCekleri`, `HediyeCekiSat`, `OdemeAlHediyeCeki`. Çek yalnız salonda satılır ve kullanılır; parayı salon kendi kasasına alır, OMVILA aracılık etmez. Kod SMS ya da e-postayla gitmez, salon müşteriye kendisi verir ("kodunu müşteriye verin"). Geçerlilik süresi, kısmi kullanım, süresi dolan bakiye ve iade seslendirmede ve ekranda anılmaz (H-06 açık); ekran görüntüsünde son kullanma günü görünüyorsa kırpılır.
- **onay:** "Randevular onayımla kesinleşsin" marka ayarıdır (`RequiresApproval`, varsayılan kapalı); açıksa online talep "Onay bekliyor" düşer, yanıt süresi (`ApprovalTimeoutMinutes`, varsayılan 2 saat) dolarsa talep iptal olur. Onaylanınca müşteriye `appointment.approved` gider. Hizmete özel onay İşletme'nin hizmet formunda olmadığı için anılmaz. Ekranlar İşletme `Randevu kuralları` (anahtar) ve `Bildirimler` ("Yeni online randevu" · Onayla).
- **musteri-karti:** ekranlar İşletme `MusteriKarti` (Geçmiş, Notlar, Ziyaret/Gelmedi) ve `MusteriKartiPaketler`. Not müşteri eklenirken yazılır; kartta not düzenleme ve randevuya renk kaydı yok, seslendirme "not yazın" demez. "Toplam" tutarı ve Ödemeler sekmesi fiyat gösterdiği için kapatılır ya da kullanılmaz. "Gelmedi" `gelmedi` videosunda anlatıldı, burada yalnız sayaç olarak görünür.
- **13 · whatsapp:** metin, canlıdaki kanal sırası ve onaylı şablonlar kesinleşince yazılır (T-176, T-177). O zamana kadar hiçbir videoda WhatsApp anılmaz.


## 4. Üretim akışı (bir video)

1. **Metin onayı:** § 3'teki taslak ürün sahibince onaylanır.
2. **Ses:** ElevenLabs'te § 1'deki ayarlarla üretilir, `<ad>/ses.mp3` olarak videonun klasörüne konur (git dışı). Seslendirmenin başına 0,3 sn pay için `video.html`'e `<meta name="ses-gecikme" content="300">` yazılır; efektler `python3 docs/pazarlama/reels/<ad>/efekt.py` ile `efekt.wav` olarak üretilir; `kaydet.mjs` ikisini karıştırır (efekt seslendirmenin altında %35, tepe sınırlı).
3. **Ekranlar:** ilgili e2e ekran testi 3 kat çözünürlükle çalıştırılır, görüntü `<ad>/gorseller/<ekran>@3x.png` olur. Geçici ayar dosyası:
   ```ts
   // web/<uygulama>/e2e/playwright.reels.config.ts (iş bitince silinir)
   import base from './playwright.config';
   export default { ...base, use: { ...base.use, deviceScaleFactor: 3 } };
   ```
   Rezervasyon sayfası için Next.js geliştirme sunucusu `web/rezervasyon/AGENTS.md`'ye kendi bölümünü ekler; çekimden sonra `git checkout` ile geri alınır.
   OMVILA İşletme ekranları ekran goldenlerinin sahte verisiyle (`test/helpers/fake_api.dart`, Kuaför Defne) 3 kat çizilir; simülatör ve giriş gerekmez. Geçici olarak (commit edilmez, iş bitince `git checkout` ile geri alınır):
   - `mobile/isletme/test/flutter_test_config.dart`: `AlchemistConfig`'e `ciGoldensConfig: CiGoldensConfig(enabled: Platform.environment['OMVILA_REELS'] != '1')` (depodaki CI goldenleri değişmesin).
   - `mobile/isletme/test/helpers/screen_golden.dart`: `OMVILA_REELS=1` iken `screenGoldenTest` yalnız açık temayı, `fileName: 'reels_$fileName'` adıyla, `SizedBox(1170×2532)` → `OverflowBox(390×844)` → `Transform.scale(3, topLeft)` içinde çizer (Transform ile çizim keskin kalır).
   ```bash
   cd mobile/isletme && OMVILA_PLATFORM_GOLDENS=1 OMVILA_REELS=1 fvm flutter test --update-goldens test/goldens_test.dart test/goldens_screens_test.dart test/goldens_products_test.dart test/goldens_owner_test.dart --name 'Kasa|Ürünler'
   ```
   - Rezervasyon adresi görünecekse `mobile/isletme/test/helpers/fixtures.dart`'taki `'url': 'https://omvila.com/kuafor-defne'` ve `test/goldens_screens_test.dart`'taki iki çizim adresi geçici olarak `https://omvila.com.tr/kuafor-defne` yapılır (sahte verideki adres gerçek alan adı değil).
   Çıktı `test/goldens/macos/reels_<ad>.png` (1170×2532, gerçek yazı tipi); `<ad>/gorseller/isletme-<ad>@3x.png` olarak kopyalanıp silinir. Sahte veride tarih 25 Kasım 2026'dır; tarih satırı görüntü yukarı kaydırılarak gizlenir.
   **Telefon çerçevesi:** `ortak/telefon.css` (gerçek oran: 54 pt durum çubuğu + 390×844 pt uygulama, kamera adası, yan tuşlar, düz gövde). Kullanımı dosyanın başında, örneği `telefondan/video.html`'de; koyu üst kenarlı ekranda `durum koyu`. Eski kesik çerçeve (yalnız ekranın üstü) yeni videolarda kullanılmaz.
4. **Sahneler:** `<ad>/video.html`, `kapora/video.html`'den kopyalanır (varlık yolları `../../../../packages/…`). Cümle başları sesten ölçülür:
   ```bash
   ffmpeg -i docs/pazarlama/reels/<ad>/ses.mp3 -af silencedetect=noise=-38dB:d=0.12 -f null - 2>&1 | grep silence_
   ```
   Başlık satırları ve geçişler bu anlara (+0,3 sn ses gecikmesi) yerleştirilir.
5. **Kayıt:** `node docs/pazarlama/reels/ortak/kaydet.mjs <ad> <süre_sn>`; klasördeki ses kendiliğinden eklenir.
6. **Kontrol:** her sahneden bir kare çıkarılıp bakılır: güvenli alan, yazı taşması, demo verisinde hata gibi duran rakam (ör. havale bildirilmişken "Salonda ödenecek").

## 5. Yayın

- **Sıklık:** 20 Aralık 2026'dan başlayarak her gün bir içerik (§ 5 takvimleri); türler sırayla değişir. 11 Ocak'tan sonra haftalık düzen: bilgi, yeniden, tanıdık an, soru-cevap, ürün, şablon, yeniden (§ 5, 11 Ocak – 7 Şubat takvimi). Seri bitince en iyi izlenen üçü farklı açılış cümlesiyle yeniden kurulur.
- **Kapak:** sahne 1'in başlığı tam göründüğü kare (yaklaşık 2. saniye).
- **Açıklama:** iki cümle (dert ve çözüm) + "14 gün ücretsiz deneyin: omvila.com.tr". Emoji yok.
- **Etiketler:** #kuaför #berber #güzelliksalonu #spa #diyetisyen #randevu #onlinerandevu #salonyönetimi (her videoda en fazla 8).
- **Müzik:** Instagram'ın kitaplığından, seslendirmenin altında kısık.

### Açıklamalar (lansman öncesi)

Lansman öncesi videolar deneme yerine Yakında sayfasındaki "Haber al" listesine yönlendirir. Kapak olarak klasördeki `kapak.png` yüklenir.

WhatsApp canlıda açılınca hatırlatmalar önce WhatsApp'tan gider. O gün `hatirlatma` videosunun açıklamasındaki "SMS ile hatırlatır" cümlesi "mesajla hatırlatır" diye düzenlenir; video silinmez.

**1 · logo** (profilde sabitlenir)
```
Randevular telefonda, defterde, mesajlarda dağılmasın diye OMVILA'yı yapıyoruz. Online randevu, hatırlatma, kapora ve takvim tek yerde.

Açılışta ilk siz haber alın: omvila.com.tr'deki "Haber al" (bağlantı profilde).

#omvila #randevu #onlinerandevu #salonyönetimi #kuaför #berber #güzelliksalonu #yakında
```

**2 · kimin-icin**
```
Berber, kuaför, güzellik salonu, spa ya da diyetisyen: randevuyla çalışıyorsanız OMVILA sizin için. Hangi işi yaparsanız yapın, günün bütün randevuları tek takvimde.

Açılışta haber almak için: omvila.com.tr'deki "Haber al" (bağlantı profilde).

#kuaför #berber #güzelliksalonu #spa #diyetisyen #randevu #onlinerandevu #salonyönetimi
```

**3 · daginik-gun**
```
Defterde bir saat, mesajda bir soru, cevapsız aramalarda bir randevu; sonunda aynı saate iki kişi. OMVILA'da hepsi tek takvimde ve dolu saate ikinci randevu verilmez.

Açılışta haber almak için: omvila.com.tr'deki "Haber al" (bağlantı profilde).

#randevu #randevutakvimi #onlinerandevu #salonyönetimi #kuaför #berber #güzelliksalonu #omvila
```

**4 · kapora**
```
Gelmeyen müşteri boş kalan bir saat demek. Daha önce gelmeyenden kapora isteyin: müşteri havaleyi doğrudan sizin hesabınıza yapar, siz "Kapora geldi" deyince randevu onaylanır.

OMVILA ödemeye aracılık etmez, komisyon almaz. Açılışta haber almak için: omvila.com.tr'deki "Haber al" (bağlantı profilde).

#kapora #randevu #onlinerandevu #salonyönetimi #kuaför #berber #güzelliksalonu #omvila
```

**5 · bekleme**
```
İptal gelen saat boş kalmak zorunda değil. Saat bekleme listesindeki müşteriye teklif edilir, 15 dakika onun için tutulur; kabul ederse randevu takviminizde.

Açılışta haber almak için: omvila.com.tr'deki "Haber al" (bağlantı profilde).

#beklemelistesi #randevu #onlinerandevu #salonyönetimi #kuaför #berber #güzelliksalonu #omvila
```

**6 · gece-randevu**
```
Saat gece 23:30, salon kapalı, telefonunuz sessizde. Müşteriniz bağlantınızdan üye olmadan randevu alır; sabah takviminizi açtığınızda randevu orada.

Açılışta haber almak için: omvila.com.tr'deki "Haber al" (bağlantı profilde).

#onlinerandevu #randevu #randevual #salonyönetimi #kuaför #berber #güzelliksalonu #omvila
```

**7 · hatirlatma**
```
Unutulan randevu boş kalan bir saat demek. OMVILA randevudan 1 gün ve 2 saat önce müşteriye SMS ile hatırlatır; uygulaması olan müşteriye bildirim olarak gider.

Açılışta haber almak için: omvila.com.tr'deki "Haber al" (bağlantı profilde).

#randevuhatırlatma #randevu #onlinerandevu #salonyönetimi #kuaför #berber #güzelliksalonu #omvila
```

**8 · telefondan**
```
Salonda bilgisayar olmasa da olur. OMVILA İşletme'de telefon numaranızla kaydolur; saatleri, hizmetleri ve ekibinizi telefondan kurarsınız. Kasa, paket ve stok da cebinizde.

Açılışta haber almak için: omvila.com.tr'deki "Haber al" (bağlantı profilde).

#salonyönetimi #salonuygulaması #randevu #onlinerandevu #kuaför #berber #güzelliksalonu #omvila
```

**9 · tekrar-randevu**
```
Her ay gelen müşteriniz bu ay uğramadıysa OMVILA bunu fark eder. Her müşterinin ne sıklıkla geldiğini bilir, zamanı geçeni Müşteriler › Tekrar zamanı listesinde gösterir. Siz arar, "Arandı" diye işaretlersiniz; OMVILA müşterinize mesaj göndermez.

Açılışta haber almak için: omvila.com.tr'deki "Haber al" (bağlantı profilde).

#salonyönetimi #müşteritakibi #randevu #kuaför #berber #güzelliksalonu #omvila
```

**10 · sadakat**
```
Kâğıt damga kartı kaybolur, OMVILA'daki kaybolmaz. Her tamamlanan randevuda damga kendiliğinden eklenir; hedefe ulaşınca hediye hizmet kasada hazır olur. Hedefi ve hediyeyi siz seçersiniz. Müşteriniz kartını OMVILA uygulamasında görür.

Açılışta haber almak için: omvila.com.tr'deki "Haber al" (bağlantı profilde).

#salonyönetimi #sadakatkartı #müşterisadakati #kuaför #berber #güzelliksalonu #omvila
```

**11 · urun-stok**
```
Raftaki ürünü de OMVILA'da tutun. Ürünü Tamamla ve ödeme al'da kaleme yazarsınız ya da randevusuz satarsınız; stoktan kendiliğinden düşer. Azalan ve tükenen ürün Ürünler listesinde işaretlenir. Satış salonda yapılır.

Açılışta haber almak için: omvila.com.tr'deki "Haber al" (bağlantı profilde).

#salonyönetimi #stoktakibi #kuaför #berber #güzelliksalonu #omvila
```

**12 · hediye-ceki**
```
Hediye almak isteyen müşteriniz salonunuzdan alsın. Hediye çekini salonda satarsınız, kodunu müşterinize siz verirsiniz. Kod randevunun ödemesinde girilir, tutar ödemeden düşer. Çek salonda satılır ve salonda kullanılır.

Açılışta haber almak için: omvila.com.tr'deki "Haber al" (bağlantı profilde).

#salonyönetimi #hediyeçeki #kuaför #berber #güzelliksalonu #omvila
```

### Açılış kampanyası (26 Aralık 2026 – 31 Ocak 2027)

31 Ocak dahil bu tarihe kadar kaydolan işletme 30 gün ücretsiz deneme ve 400 mesaj kontörü alır; 1 Şubat'tan itibaren standart 14 gün ve 200 kontör geri gelir. Teklifin göründüğü her karede ve açıklamada son tarih yazar, metin sitedekiyle aynıdır: "31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın." Yer darsa "31 Ocak'a kadar 30 gün ücretsiz".

- 27 Aralık – 31 Ocak içerikleri kampanya metnini kullanır; kapanış seslendirmesi `ortak/kampanya.py` ile kurulur. 1 Şubat ve sonrası 14 günle kalır.
- 1 Şubat'ta yapılacaklar: Instagram biyografisi "14 gün ücretsiz deneyin" olur, `yayinda-uzun` reklamı durdurulur ya da 14 günlük sürümle değiştirilir, sabitlenen `yayinda` gözden geçirilir.

### Açılışa kadar günlük takvim (20–25 Aralık 2026)

Açılış 26 Aralık 2026 Cumartesi (A). 19 Aralık'a kadar lansman öncesi 1–9 paylaşıldı (son: `tekrar-randevu`, 19 Aralık). Açılışa kadar her gün bir içerik; tür sırayla değişir (ürün videosu, bilgi, tanıdık an), aynı türden iki içerik art arda gelmez. Lansman öncesi videolar "Yakında" ile bittiği için hepsi açılıştan önce çıkar; tanıdık an videolarının tarih sınırı yoktur, `yoldayim` açılış sonrasına kaldı (2 Ocak).

| Gün | İçerik | Aynı gün |
|---|---|---|
| 20 Aralık Pazar | `hediye-ceki` (§ 0, 12) | Yılbaşına 11 gün kala. Hikâyede video ve "Haber al" bağlantı çıkartması |
| 21 Aralık Pazartesi | `bilgi-kapora` (kaydırmalı, 8 sayfa) | Hikâyede gönderi kartı ("Hikâyene ekle") |
| 22 Aralık Salı | `sadakat` (§ 0, 10) | Hikâyede video |
| 23 Aralık Çarşamba | `cumartesi` (tanıdık an) | Cumartesi randevusu hafta içinde sorulur; hafta ortası buna uygun. Hikâyede video ve "Sizin en çok istenen saatiniz?" sorusu (soru çıkartması) |
| 24 Aralık Perşembe | `urun-stok` (§ 0, 11) | Hikâyede video |
| 25 Aralık Cuma | `gece-mesaj` (tanıdık an) | Kilit ekranında "Cuma 23:40" yazar; akşam paylaşılır. Hikâyede video ve "Haber al" bağlantı çıkartması |

### Açılış sonrası takvim

Açılış 26 Aralık 2026 Cumartesi (A). Saat yazılmayan günlerde paylaşım saati serbesttir; açılıştan bir iki hafta sonra İstatistikler › Takipçiler'deki en aktif saatlere göre sabitlenir. A günü yalnız açılışa ayrılır, aynı gün başka gönderi yok; Meta reklamı (`yayinda-uzun`, § 5 Reklam metni) aynı gün başlar. Açılıştan sonra da her gün bir içerik. Ürün videolarının sırası ürün sahibinin seçtiği gibi kalır (önce deneme, sonra her gün kullanılan işler, en sonda geçişi kolaylaştıranlar); araya tanıdık an, bilgi ve şablon girer, aynı türden iki içerik art arda gelmez. "Yeni" işaretli içerikler henüz yok; tarihinden en az bir gün önce hazırlanır (aşağıdaki "Hazırlanacaklar").

| Gün | İçerik | Aynı gün |
|---|---|---|
| A · 26 Aralık Cumartesi | `yayinda` | Reklam `yayinda-uzun` ile başlar. Profilde sabitlenir (`logo`un yanında; üç sabit hakkı var). Biyografi "Yakında · Haber al" yerine "31 Ocak'a kadar 30 gün ücretsiz" olur, bağlantı omvila.com.tr. Hikâyede video ve bağlantı çıkartması. |
| 27 Aralık Pazar | `deneme` | Hikâyede video ve bağlantı çıkartması |
| 28 Aralık Pazartesi | `bilgi-iptal` (yeni, kaydırmalı) | Hikâyede örnek iptal kuralı sayfası ve "Gönderiye bak" çıkartması |
| 29 Aralık Salı | `kasa` | Hikâyede video |
| 30 Aralık Çarşamba | `fiyat-ne` (yeni, tanıdık an) | Hikâyede video |
| 31 Aralık Perşembe | `paket` | Sabah, en geç 10:00 (akşam yılbaşı paylaşımlarında kaybolur). Hikâyede video |
| 1 Ocak Cuma | `yilbasi` (yeni, reels; yedeği tekil görsel) | Hikâye 00:00–00:05: dikey görsel (`02.png`), Meta Business Suite'ten zamanlanabilir. Reels 11:00–13:00: tatil sabahı salon sahipleri telefonda, gece yarısının kalabalığı geçmiş. Yılın ilk günü, ürün anlatılmaz |
| 2 Ocak Cumartesi | `yoldayim` (tanıdık an) | Hikâyede video |
| 3 Ocak Pazar | `bilgi-baglanti` (yeni, kaydırmalı) | Hikâyede bağlantı çıkartması |
| 4 Ocak Pazartesi | `gelmedi` | Hikâyede video |
| 5 Ocak Salı | `son-dakika` (yeni, tanıdık an) | Hikâyede video |
| 6 Ocak Çarşamba | `kapida-sira` | Hikâyede video |
| 7 Ocak Perşembe | `sablon-bos-saat` (yeni, hikâye şablonu) | Gönderi: `01`–`03` (4:5, kaydırmalı). Hikâye: önce doldurulmuş örnek (`05`), sonra boş şablon (`04`); boş şablon "Şablon" adlı öne çıkana eklenir, salonlar ekran görüntüsünü oradan alır |
| 8 Ocak Cuma | `prim` | Hikâyede video |
| 9 Ocak Cumartesi | `baglanti-qr` | Hikâyede video ve bağlantı çıkartması |
| 10 Ocak Pazar | `gecis` | Hikâyede video ve bağlantı çıkartması; öne çıkan hikâyelere "Başlarken" (deneme, baglanti-qr, gecis) eklenir |

11 Ocak'tan sonrası aşağıdaki haftalık düzenle sürer.

### 11 Ocak – 7 Şubat 2027 takvimi

11 Ocak'ta hazır ürün videosu kalmaz. Her gün bir içerik sürer; yük haftalık bir düzene bağlanır, aynı türden iki içerik art arda gelmez:

| Gün | Tür | Ne |
|---|---|---|
| Pazartesi | Bilgi | Kaydırmalı "Salon notları": ürünü anlatmaz, kaydedilmek için |
| Salı | Yeniden | Açılıştan önce "Yakında" ile biten bir video, kapanışı "On dört gün ücretsiz deneyin" ile (§ 0: yalnız kapanış sahnesi ve son cümle değişir; seslendirmedeki "Omvila. Yakında." kesilir, yerine `onay` kaydındaki "Omvila. On dört gün ücretsiz deneyin." eklenir, yeni seslendirme gerekmez; `ortak/yeniden.py <ad>` `<ad>-deneyin/` klasörünü kurar, git dışında). 31 Ocak'a kadar paylaşılanlarda kapanış kampanya metnidir (`ortak/kampanya.py`) |
| Çarşamba | Tanıdık an | Seslendirmesiz, 12,5 sn; § 5 Tanıdık an kuralları |
| Perşembe | Soru-cevap | Salon sahibinin sorduğu tek soru, 2–3 sayfalık kaydırmalı; cevap ürün gerçeğine dayanır, yeni vaat yok |
| Cuma | Ürün | Henüz anlatılmamış bir özellik, § 1 kalıbıyla (seslendirmeli, gerçek ekran) |
| Cumartesi | Şablon | Salonun kendi hikâyesinde kullanacağı 9:16 şablon ve kısa kullanım gönderisi (`sablon-bos-saat` gibi) |
| Pazar | Yeniden | Salı ile aynı |

İlk iki hafta kesin; 3. ve 4. hafta adaydır. 24 Ocak'ta İstatistikler'e bakılır: en çok izlenen ve kaydedilen türler, takipçilerin en aktif saati. Buna göre 3–4. hafta değişebilir ve günlük paylaşım saati sabitlenir. `kurucu` videosu ve hikâye anketleri (§ 0) hazır olduklarında bir Cumartesi ya da Pazar yerine girer.

Anılmayacaklar (§ 1 sınırlarına ek): değerlendirme daveti yalnız uygulama bildirimiyle gider (`bildirimler.md`, `review.invite`); mağaza uygulamaları yayında değilken (K4) değerlendirme videosu yapılmaz. Google Takvim aktarımı gerçek OAuth istemcisi gelene kadar (K7) anılmaz.

| Gün | İçerik | Tür | Ne |
|---|---|---|---|
| 11 Ocak Pazartesi | `bilgi-hatirlatma` (taslak hazır) | Bilgi | Hatırlatma mesajını nasıl yazarsınız: ne zaman gider, içinde ne olur (saat, adres, değiştirme yolu), örnek metinler |
| 12 Ocak Salı | `bir-saat` (hazır) | Ürün hikâyesi | "Salı 14:30"un hikâyesi, 29 sn, konuşmasız (§ 0). Profilde sabitlenir, hikâyede video ve bağlantı çıkartması (ürün sahibi kararı, 2 Ocak 2027) |
| 13 Ocak Çarşamba | `yanlis-gun` (taslak hazır) | Tanıdık an | Müşteri kapıda: "Bugün değil miydi?" Randevusu yarın; bugünün takvimi dolu |
| 14 Ocak Perşembe | `soru-uygulama` (taslak hazır) | Soru-cevap | "Müşterim uygulama indirmek zorunda mı?" Hayır: bağlantıdan üye olmadan randevu alır |
| 15 Ocak Cuma | `onay` (taslak hazır) | Ürün | Online talep gelir, "Onay bekliyor"; tek dokunuşla onaylanır, müşteriye haber gider; onay gerekmeyen hizmet doğrudan takvime düşer (`RandevuKurallari`, `RandevuDetay`) |
| 16 Ocak Cumartesi | `kapora` (taslak hazır) | Yeniden | `kapora-deneyin`, 17,2 sn; efekt yok (asıl video da efektsiz). 12 Ocak'tan kaydı; kapanışı 31 Ocak kampanyası olduğu için ocakta kalır |
| 17 Ocak Pazar | `hatirlatma` (taslak hazır) | Yeniden | `hatirlatma-deneyin`, 18,1 sn |
| 18 Ocak Pazartesi | `bilgi-gec-kalan` (taslak hazır) | Bilgi | Geç kalan müşteriye ne dersiniz: tolerans süresi, kısaltılmış hizmet, tekrar edene kural, örnek mesaj |
| 19 Ocak Salı | `gece-randevu` (taslak hazır) | Yeniden | `gece-randevu-deneyin`, 16 sn |
| 20 Ocak Çarşamba | `gecen-sefer` (taslak hazır) | Tanıdık an | "Geçen sefer hangi renkti?" Defterde sayfa yok, mesajlarda yok, kimse hatırlamıyor |
| 21 Ocak Perşembe | `soru-kart` (taslak hazır) | Soru-cevap | "Denemek için kart bilgisi gerekiyor mu?" Hayır; 31 Ocak'a kadar kaydolana 30 gün, 400 mesaj kontörü hediye (`deneme` ile aynı gerçekler) |
| 22 Ocak Cuma | `musteri-karti` (taslak hazır) | Ürün | Müşterinin geçmişi (hizmet, personel, tarih), notu ve paketleri tek kartta (`MusteriKarti`, `MusteriKartiPaketler`); tutar ve Ödemeler sekmesi gösterilmez |
| 23 Ocak Cumartesi | `sablon-kapali` (taslak hazır) | Şablon | "Bu tarihlerde kapalıyız": kapalı günler, açılış ve mesajlara dönüş satırı boş, bağlantı çıkartması yeri. Gönderi `01`–`03`, hikâye önce `05`, sonra `04` |
| 24 Ocak Pazar | `bekleme` (taslak hazır) | Yeniden | `bekleme-deneyin`, 16,8 sn; İstatistik değerlendirmesi bugün |
| 25 Ocak Pazartesi | `bilgi-tekrar-gelen` (taslak hazır) | Bilgi | Düzenli müşteriyi kaybetmemek: olağan aralığı bilmek, aramak, bir sonraki randevuyu kapıda vermek (mesaj gönderimi önerilmez) |
| 26 Ocak Salı | `telefondan` (taslak hazır) | Yeniden | `telefondan-deneyin`, 17,3 sn; kurulum ekranı #605'teki omvila.com.tr görüntüsüyle işlenir |
| 27 Ocak Çarşamba | `kapali-gun` (taslak hazır) | Tanıdık an | Pazartesi, salon kapalı; telefon gün boyu çalar |
| 28 Ocak Perşembe | `soru-veri` (taslak hazır) | Soru-cevap | "Müşteri listem kimde kalır?" Sizde; CSV ile dışa aktarılır, OMVILA başka markaya göstermez |
| 29 Ocak Cuma | `personel` (taslak hazır) | Ürün | Personel kendi takvimini görür, yetkileri siz verirsiniz, müşteri numarası personelde maskelidir (`PersonelYetkileri`, `PersonelRol`) |
| 30 Ocak Cumartesi | `sablon-ekibimiz` (taslak hazır) | Şablon | "Ekibimizle tanışın": fotoğraf ve unvan alanları boş |
| 31 Ocak Pazar | `tekrar-randevu` (taslak hazır) | Yeniden | `tekrar-randevu-deneyin`, 16,5 sn |
| 1 Şubat Pazartesi | `bilgi-hediye-ceki` (taslak hazır) | Bilgi | Sevgililer Günü'ne iki hafta: salonda hediye çeki nasıl satılır (geçerlilik, iade ve süresi dolan bakiye anılmaz, H-06) |
| 2 Şubat Salı | `daginik-gun` (taslak hazır) | Yeniden | `daginik-gun-deneyin`, 11 sn; seslendirme yok, yalnız yazı değişir |
| 3 Şubat Çarşamba | `iki-ayse` (taslak hazır) | Tanıdık an | "Ayşe Hanım geldi." Hangi Ayşe? Aynı gün iki Ayşe, defterde soyadı yok |
| 4 Şubat Perşembe | `soru-iptal` (taslak hazır) | Soru-cevap | "Müşteri iptal için beni aramak zorunda mı?" Hayır: randevu mesajındaki bağlantıdan üye olmadan iptal eder ya da saatini değiştirir. `soru-personel` yerine (o soruyu 29 Ocak `personel` cevapladı) |
| 5 Şubat Cuma | `ozel-gun` (taslak hazır) | Ürün | Kapalı gün ve özel saat: o gün online randevuya kapanır (`OzelGunEkle`, `OzelGunEkleOzelSaat`) |
| 6 Şubat Cumartesi | `sablon-hediye-ceki` (taslak hazır) | Şablon | "Sevgililer Günü'ne hediye çeki salonumuzda": salon adı ve hizmet satırları boş |
| 7 Şubat Pazar | `hediye-ceki` (taslak hazır) | Yeniden | Sevgililer Günü haftası; `hediye-ceki-deneyin`, 13,2 sn |

Yeniden kurulacaklar sırası: `kapora`, `hatirlatma`, `gece-randevu`, `bekleme`, `telefondan`, `tekrar-randevu`, `daginik-gun`, `hediye-ceki`. 24 Ocak'tan sonra en iyi izlenen üç video, farklı açılış başlığıyla bu sıraya eklenebilir. `urun-stok` (9 Şubat) ve `sadakat` (14 Şubat) sonraki takvimdedir.

Her yeni içerik tarihinden en az bir gün önce hazırlanır. Ürün videoları gerçek ekran istediği için diğerlerinden iki gün önce başlanır.

#### Hazırlanacaklar

| İçerik | Tür | Ne | Son gün |
|---|---|---|---|
| `bilgi-iptal` | Kaydırmalı | Randevu iptal kuralınızı nasıl yazarsınız: süre, kapora iadesi, tekrar eden iptal; biyografi ve onay mesajı için örnek cümleler | 27 Aralık · taslak hazır |
| `fiyat-ne` | Tanıdık an | Gün boyu "Fiyat ne?" mesajları; her biri ayrı cevap ister, iş yarıda kalır. Cevap gösterilmez, fiyat yazılmaz | 29 Aralık · taslak hazır |
| `yilbasi` | Reels ve tekil görsel | Yeni yıl; vaat ve sayı yok, OMVILA imzası. Reels (9 sn): saat 23:59:57'den 00:00:00'a sayar, 31 Aralık yaprağı yırtılıp uçar, 1 Ocak çıkar, ışıltılar; "Yeni yılda takviminiz hep dolu olsun." Gece yarısından sonra Jingle Bells nakaratı çalar (1857 bestesi, kamu malı; çan ve kızak çıngırağıyla `efekt.py`'de sentez, lisans gerekmez). Seçilmeyen kendi melodimiz `efekt.py ozgun` ile üretilir. Aynı tasarım görsel olarak: akış (`01.png`, yedek) ve hikâye (`02.png`) | 31 Aralık · taslak hazır |
| `bilgi-baglanti` | Kaydırmalı | Instagram biyografinize randevu bağlantısı: nereye konur, hikâyede bağlantı çıkartması, öne çıkanlar | 2 Ocak · taslak hazır |
| `son-dakika` | Tanıdık an | Randevuya bir saat kala "Gelemeyeceğim" mesajı; saat boş kalır | 4 Ocak · taslak hazır |
| `sablon-bos-saat` | Hikâye şablonu | "Bu hafta boş saatlerimiz": günler yazılı, saatlerin yeri ve bağlantı çıkartmasının yeri boş 9:16 şablon, köşede küçük OMVILA imzası. Doldurulmuş örnek (uydurma saatler) ve 3 sayfalık kullanım gönderisi (ekran görüntüsü al, yazı aracıyla yaz, bağlantı çıkartması koy) | 6 Ocak · taslak hazır |
| `sablon-kurallar` | Hikâye şablonu | "Randevu kurallarımız": İptal ve erteleme ("En geç … önce haber verin"), Kapora, Geç kalma başlıkları yazılı, kural alanları ve bağlantı çıkartmasının yeri boş 9:16 şablon, köşede küçük OMVILA imzası. Doldurulmuş örnek (uydurma kurallar, kapora salonun IBAN'ına havale) ve 3 sayfalık kullanım gönderisi; `bilgi-iptal`e gönderme yapar | 16 Ocak · taslak hazır |
| `sablon-kapali` | Hikâye şablonu | "Bu tarihlerde kapalıyız": Kapalı olduğumuz günler (başlangıç – bitiş), Yeniden açılıyoruz, Mesajlarınıza dönüş başlıkları yazılı, alanlar ve bağlantı çıkartmasının yeri boş 9:16 şablon, köşede küçük OMVILA imzası. Doldurulmuş örnek (uydurma tarihler) ve 3 sayfalık kullanım gönderisi; gönderide tek cümle: İşletme › Çalışma saatleri › "Özel gün ekle" ile randevu bağlantısı o günlere saat vermez | 23 Ocak · taslak hazır |
| `sablon-ekibimiz` | Hikâye şablonu | "Ekibimizle tanışın": dört kişilik ızgara; fotoğraf dairesi, ad ve uzmanlık satırı boş, altta "Kiminle isterseniz, bağlantıdan seçin." ve bağlantı çıkartmasının yeri; köşede küçük OMVILA imzası. Doldurulmuş örnek (fotoğraf yerine baş harfler, demo verisindeki uydurma adlar) ve 3 sayfalık kullanım gönderisi; gönderide tek cümle: müşteri bağlantıdan kiminle olacağını seçer ya da "Fark etmez" der | 30 Ocak · taslak hazır |
| `sablon-hediye-ceki` | Hikâye şablonu | "Hediye çeki salonumuzda" (üstte "14 Şubat"): çek kartında salon adı ve hediye edilebilecek üç hizmet satırı boş, altta "Salona uğrayın, kartı birlikte hazırlayalım." ve konum çıkartmasının yeri (çek yalnız salonda satılır, bağlantı çıkartması önerilmez); köşede küçük OMVILA imzası. Tutar, geçerlilik ve iade yok (H-06). Doldurulmuş örnek (Kuaför Defne; Fön, Kesim ve fön, Boya ve bakım) ve 3 sayfalık kullanım gönderisi; gönderide tek cümle: çek Kasa › Hediye çekleri'nden satılır, kodu salon verir | 6 Şubat · taslak hazır |
| `sablon-hizmetler` | Hikâye şablonu | "Hizmetlerimiz ve süreleri" (üstte "Randevudan önce"): dört satırda hizmet adı, kısa açıklama ve süre alanları boş, tutar yok; altta "Hizmeti seçin, saati bağlantıdan alın." ve bağlantı çıkartmasının yeri; köşede küçük OMVILA imzası. Doldurulmuş örnek (Saç kesimi, Kesim ve fön, Fön, Boya; süreler örnek) ve 3 sayfalık kullanım gönderisi; gönderide tek cümle: müşteri randevu bağlantısında hizmeti adı, süresi ve açıklamasıyla görüp seçer | 13 Şubat · taslak hazır |
| `sablon-yorum` | Hikâye şablonu | "Sizden gelenler" (üstte "Müşterimiz ne dedi?"): beş boş yıldız, alıntı satırları boş, ad yerine baş harf ve hizmet adı; altta "Siz de randevunuzu bağlantıdan alın." ve bağlantı çıkartmasının yeri; köşede küçük OMVILA imzası. Doldurulmuş örnek (uydurma alıntı, "S. A.", Kesim ve fön) ve 3 sayfalık kullanım gönderisi: müşteriden izin alın, tam ad yazmayın. OMVILA'nın değerlendirme daveti anılmaz (yalnız push, müşteri uygulaması K4'e bağlı); puan ortalaması ve sayı yok | 20 Şubat · taslak hazır |
| `sablon-once-sonra` | Hikâye şablonu | "Önce, sonra" (üstte "Salonumuzdan"): yan yana iki boş fotoğraf alanı (Önce / Sonra etiketli), hizmet adı alanı, sabit not "Müşterimizin izniyle paylaşıldı."; altta "Siz de randevunuzu bağlantıdan alın." ve bağlantı çıkartmasının yeri. Gönderi: izin al, aynı açı ve ışık, izin notunu silme; OMVILA cümlesi: aynı fotoğraf rezervasyon sayfasının galerisine | Taslak (3 sayfa + boş ve dolu hikâye) |
| `sablon-bayram` | Hikâye şablonu | "Çalışma saatlerimiz" (üstte "Bayram"): dört boş gün satırı (gün adı ve saat ya da "Kapalı"); altta "Randevunuzu bağlantıdan şimdiden alın." ve bağlantı çıkartmasının yeri. Bayram tarihi yazılmaz. Gönderi: ekran görüntüsü, günü ve saati yaz, çıkartma; OMVILA cümlesi: aynı günler özel gün olarak girilir, kapalı günler online randevuya kapanır | Taslak (3 sayfa + boş ve dolu hikâye) |

**yilbasi** (1 Ocak; reels `yilbasi.mp4`, hikâyede `02.png`; reels yerine görsel paylaşılırsa `01.png`)
```
Yeni yılda takviminiz hep dolu olsun. İyi yıllar.

#omvila #yeniyıl #kuaför #berber #güzelliksalonu #salonsahibi
```

Paylaşmadan önce her seferinde:

- Kapak olarak klasördeki `kapak.png` yüklenir; açıklama aşağıdan aynen kopyalanır.
- Günlük takvim kayarsa ve bir lansman öncesi video (§ 0, 8–12) açılışa kadar paylaşılmazsa bu sıranın arasına girer; kapanışı "On dört gün ücretsiz deneyin" ile yeniden kaydedilir ve açıklamasındaki "Haber al" satırı "14 gün ücretsiz deneyin: omvila.com.tr" olur.
- Mağaza uygulamaları (OMVILA İşletme ve müşteri uygulaması) mağazada değilse açıklamalara mağaza adı ve indirme bağlantısı eklenmez; açıklamalar bu yüzden mağaza anmaz.
- WhatsApp kanalı canlıda açılmadan hiçbir açıklama WhatsApp anmaz.

### 8 Şubat – 7 Mart 2027 takvimi (aday)

Haftalık düzen aynı kalır (Pazartesi bilgi, Salı yeniden, Çarşamba tanıdık an, Perşembe soru-cevap, Cuma ürün, Cumartesi şablon, Pazar yeniden). Lansman öncesi videoların sonuncusu (`urun-stok`, `sadakat`) bu dönemde yeniden paylaşılır; ardından Salı ve Pazar 24 Ocak istatistiğindeki en iyi üç videoya, farklı açılış başlığıyla ayrılır. Yeniden havuzu 23 Şubat'ta biter; 28 Şubat'tan sonra Salı ikinci ürün günü (2 Mart'ta ocaktan kayan `sablon-kurallar`), Pazar ikinci tanıdık an günü olur. Hepsi adaydır; 24 Ocak istatistiği 3. ve 4. haftayı değiştirebilir.

Her konu yazılmadan önce belgeden doğrulanır; doğrulanamayan soru-cevap başka bir soruyla değişir. Tutar, mağaza uygulaması (K4), Google Takvim (K7) ve WhatsApp anılmaz; değerlendirme videosu yapılmaz. Ramazan Bayramı tarihi metne yazılmadan önce teyit edilir.

| Gün | İçerik | Tür | Ne |
|---|---|---|---|
| 8 Şubat Pazartesi | `bilgi-hizmet-listesi` (taslak hazır) | Bilgi | Hizmet listenizi nasıl yazarsınız: ad, süre, neyin dahil olduğu; tutar yazılmaz. `fiyat-ne` ile bağlantılı |
| 9 Şubat Salı | `urun-stok` (taslak hazır) | Yeniden | Lansman öncesi video, kapanışı "14 gün ücretsiz"; `urun-stok-deneyin`, 11,6 sn |
| 10 Şubat Çarşamba | `not-kagidi` (taslak hazır) | Tanıdık an | Ayna kenarında kâğıt notlar ("Ayşe H. 3'te", "Seda pzt?"), biri yere düşer: "Hangi not güncel?" |
| 11 Şubat Perşembe | `soru-online-hizmet` (taslak hazır) | Soru-cevap | "Her hizmetimi online randevuya açmak zorunda mıyım?" Hayır: hizmette ve personelde "Online randevuya açık" kapatılır, özel gün o gün kapanır; "Randevular onayımla kesinleşsin". `soru-online-kapat` yerine: salonun online randevusunu tümden kapatan ayar yok (yalnız salt okunur abonelikte kapanır) |
| 12 Şubat Cuma | `tekrarlayan` (taslak hazır) | Ürün | Düzenli müşteriye tekrarlayan randevu (her hafta, 2 haftada, 4 haftada bir); iptalde "yalnız bu" ya da "bu ve sonrakiler" (`AppointmentSeries`, Dilim 2) |
| 13 Şubat Cumartesi | `sablon-hizmetler` (taslak hazır) | Şablon | "Hizmetlerimiz": ad ve süre satırları boş, tutar yok; `bilgi-hizmet-listesi` ile aynı dil |
| 14 Şubat Pazar | `sadakat` (taslak hazır) | Yeniden | Sevgililer Günü; kapanışı "14 gün ücretsiz"; `sadakat-deneyin`, 14,6 sn |
| 15 Şubat Pazartesi | `bilgi-bos-saat` (taslak hazır) | Bilgi | Hafta içi boş saatleri doldurmak: hikâyede duyurmak, bekleme listesi, düzenli müşteriye önermek; indirim ve tutar önerilmez |
| 16 Şubat Salı | 1. en iyi video | Yeniden | 24 Ocak istatistiğine göre, farklı açılış başlığıyla |
| 17 Şubat Çarşamba | `sesli-mesaj` (taslak hazır) | Tanıdık an | Boya yaparken 1 dk 47 sn'lik sesli mesaj; işe yarayan tek cümle sonda: "Perşembe 4 olur mu?" Uygulama adı ve logosu yok |
| 18 Şubat Perşembe | `soru-kontor` (taslak hazır) | Soru-cevap | "SMS kontörü bitince ne olur?" Randevular durmaz, SMS gönderilmez; azalınca panelde uyarı ve e-posta, bitince günde bir e-posta (`owner.credits_low`, `owner.credits_exhausted`); "Kontör al", havaleyle. Tutar, eşik sayısı ve uygulama bildirimi yok |
| 19 Şubat Cuma | `surukle` (taslak hazır) | Ürün | Randevu takvimde sürüklenip başka saate ya da personele taşınır; dolu yere bırakılamaz, müşteriye haber gider (Dilim 2 KK12) |
| 20 Şubat Cumartesi | `sablon-yorum` (taslak hazır) | Şablon | Müşteri yorumu kartı: alıntı alanı boş, ad yerine baş harf |
| 21 Şubat Pazar | 2. en iyi video | Yeniden | İstatistiğe göre |
| 22 Şubat Pazartesi | `bilgi-fotograf-izni` (taslak hazır) | Bilgi | Müşteri fotoğrafını paylaşmadan önce izin istemek; örnek izin cümlesi |
| 23 Şubat Salı | 3. en iyi video | Yeniden | İstatistiğe göre; yeniden havuzu biter |
| 24 Şubat Çarşamba | `mesai-sonu` (taslak hazır) | Tanıdık an | 19:58, kapı kilitlenirken: "5 dakikalık bir kesim olur mu?" |
| 25 Şubat Perşembe | `soru-izin` (taslak hazır) | Soru-cevap | "Personelin izin günü nasıl girilir?" Personel › izin ekle (gün ya da saat); o saatler randevuya kapanır (`TimeOff`, Dilim 10) |
| 26 Şubat Cuma | `sayfa-galeri` (taslak hazır) | Ürün | Rezervasyon sayfası: galeri ve kapak rengi; müşteri salonu hizmet seçmeden önce görür (`RezervasyonSayfasi`, `Main`). Fotoğraf sayısı, müşteriye not ve değerlendirmeler anılmaz |
| 27 Şubat Cumartesi | `sablon-once-sonra` (taslak hazır) | Şablon | Önce/sonra fotoğraf çerçevesi ve "izinle paylaşıldı" notu; `bilgi-fotograf-izni` ile bağlantılı |
| 28 Şubat Pazar | — | Tanıdık an (ikinci) | Konu 24 Ocak istatistiğinden sonra seçilir |
| 1 Mart Pazartesi | `bilgi-bayram` (taslak hazır) | Bilgi | Bayram öncesi yoğunluk: erken duyurmak, kapalı günü ve uzun günü girmek (`ozel-gun` ile bağlantılı) |
| 2 Mart Salı | `sablon-kurallar` (taslak hazır) | Şablon | "Randevu kurallarımız": iptal süresi, kapora, geç kalma satırları boş; `bilgi-iptal` ile aynı dil. 16 Ocak'tan kaydı |
| 3 Mart Çarşamba | `erken-gelen` (taslak hazır) | Tanıdık an | Müşteri 40 dakika erken gelir, koltuk dolu |
| 4 Mart Perşembe | `soru-gelmeyen` (taslak hazır) | Soru-cevap | "Hep gelmeyen müşteriye ne yapabilirim?" Riskli işaretlenir, kapora istenebilir (`gelmedi`, `kapora` ile aynı gerçekler) |
| 5 Mart Cuma | `sessiz-saat` (taslak hazır) | Ürün | Sessiz saate (22:00–08:00) denk gelen müşteri hatırlatması 08:00'e kayar; doğrulama kodu ve kapora mesajı beklemez (`QuietHoursLocal`, `ReminderPlanner`). İşletme bildirimi anılmaz (push, K4) |
| 6 Mart Cumartesi | `sablon-bayram` (taslak hazır) | Şablon | "Bayramda çalışma saatlerimiz": günler ve saatler boş |
| 7 Mart Pazar | — | Tanıdık an (ikinci) | Konu 24 Ocak istatistiğinden sonra seçilir |

### Açıklamalar (açılış sonrası)

Kalıp: dert, çözüm, "14 gün ücretsiz deneyin: omvila.com.tr" (bağlantı profilde). Fiyat, WhatsApp ve uydurma sayı yok; videodaki demo rakamları açıklamada tekrarlanmaz. "Kart" geçen yerde kastedilen salonun kendi POS cihazıdır; OMVILA ödeme almaz.

**A · yayinda** (profilde sabitlenir)
```
OMVILA artık yayında. Online randevu, takvim, kapora, kasa ve müşterileriniz tek yerde.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın. Kart bilgisi gerekmez: omvila.com.tr (bağlantı profilde).

#omvila #randevu #onlinerandevu #salonyönetimi #kuaför #berber #güzelliksalonu #spa
```

**A+3 · deneme**
```
Denemek için kart bilgisi vermeniz gerekmez. Telefon numaranızla kaydolursunuz. 31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın; 400 mesaj kontörü de hediye.

Bugün başlayın: omvila.com.tr (bağlantı profilde).

#omvila #ücretsizdeneme #salonyönetimi #randevu #kuaför #berber #güzelliksalonu #diyetisyen
```

**A+7 · kasa**
```
Gün bitti, kasa tuttu mu? Randevu biterken ödemeyi yazarsınız: nakit, kendi POS cihazınızdan kart ya da havale. Gün sonunda tahsilatlar tek ekranda, günü kapatırken sayımla karşılaştırırsınız.

OMVILA ödemeye aracılık etmez, komisyon almaz. 31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr

#kasatakibi #salonyönetimi #randevu #kuaför #berber #güzelliksalonu #omvila
```

**A+10 · paket**
```
Paketin kaçıncı seansındaydık? Paketi OMVILA'da satarsınız; her tamamlanan randevuda seans kendiliğinden düşer. Kalanı siz de müşteriniz de görür.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr

#seanspaketi #salonyönetimi #randevu #güzelliksalonu #spa #kuaför #omvila
```

**A+14 · gelmedi**
```
Randevu saatinden 15 dakika geçti, müşteri yok. Randevu kendiliğinden "Gelmedi" olur; geç geldiyse aynı gün geri alırsınız. İki kez gelmeyen müşteri işaretlenir, bir sonraki randevusunda kapora isteyip istemeyeceğinize siz karar verirsiniz.

Süreyi ve sınırı ayarlardan değiştirebilirsiniz. 31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr

#gelmeyenmüşteri #kapora #randevu #salonyönetimi #kuaför #berber #güzelliksalonu #omvila
```

**A+17 · kapida-sira**
```
Randevusuz gelen müşteri ne kadar bekleyecek? Kapıdan geleni sıraya eklersiniz; kim bekliyor ve tahmini süre görünür. Sırası gelince randevuya çevirirsiniz, takvime de işlenir.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr

#berber #kuaför #randevusuz #salonyönetimi #randevu #omvila
```

**A+21 · prim**
```
Ay sonu prim hesabı kâğıtta bitmesin. Randevu tamamlandıkça her personelin primi kendiliğinden hesaplanır; siz raporda görürsünüz, ekibiniz kendi primini kendi telefonunda.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr

#personelprimi #salonyönetimi #kuaför #berber #güzelliksalonu #omvila
```

**A+24 · baglanti-qr**
```
"Yarına yer var mı?" sorusuna gün boyu cevap yetiştirmeyin. Rezervasyon bağlantınızı hikâye görseliyle paylaşın, QR kartı tezgâha koyun; müşteriniz üye olmadan boş saati kendisi seçer.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr

#onlinerandevu #randevual #qrkod #salonyönetimi #kuaför #berber #güzelliksalonu #omvila
```

**A+28 · gecis**
```
Eski programdan geçmek gözünüzü korkutmasın. Müşteri listenizi CSV dosyasıyla panelden içe aktarırsınız; aynı numaralı kayıtlar birleşir, mevcut notlar korunur. Müşterileriniz size aittir, istediğiniz an dışa aktarırsınız.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr

#salonyönetimi #müşterilistesi #randevu #kuaför #berber #güzelliksalonu #omvila
```

**bir-saat** (12 Ocak Salı, profilde sabitlenir)
```
Salı 14:30. Ayşe gelecekti, gelmedi. Saat boş geçti.

Aynı saati baştan alalım: gece bağlantıdan seçildi, bir gün önce hatırlatması gitti, Ayşe gelemeyeceğini haber verdi, saat bekleyen müşteriye geçti.

Sizde ayda kaç saat boş geçiyor? Yorumlara yazın.

#randevu #onlinerandevu #beklemelistesi #salonyönetimi #kuaför #berber #güzelliksalonu #omvila
```

### Reklam metni (yayinda-uzun)

Meta reklamı (Instagram Reels ve akış), video `yayinda-uzun.mp4`, kapak `kapak.png`. Hedef bağlantı omvila.com.tr'nin kayıt sayfası. Kural aynı: fiyat, WhatsApp, mağaza, uydurma sayı ve müşteri yorumu yok.

- **Ana metin:**
  ```
  Randevular defterde, mesajda, cevapsız aramalarda dağılmasın. OMVILA ile müşteriniz bağlantınızdan gece gündüz randevu alır, hatırlatma SMS'i kendiliğinden gider, gelmeyenden kapora istersiniz; havale doğrudan sizin hesabınıza. Kasa, paket ve prim de telefonunuzda.

  31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın. Kart bilgisi gerekmez.
  ```
- **Başlık:** `31 Ocak'a kadar 30 gün ücretsiz`
- **Açıklama:** `Kart bilgisi gerekmez`
- **Düğme:** Kaydol (Sign up)
- **Kısa ana metin (yer darsa):** `Online randevu, hatırlatma, kapora ve kasa tek yerde. 31 Ocak'a kadar 30 gün ücretsiz, kart bilgisi gerekmez.`

**Instagram açıklaması (reels olarak da paylaşılırsa)**

Reklamdan ayrı, hesapta reels olarak paylaşılırsa kullanılır. Kalıp açılış sonrası açıklamalarla aynı; `yayinda` ile aynı hafta paylaşılmaz.
```
Randevular hâlâ defterde, mesajda, cevapsız aramalarda mı? OMVILA ile müşteriniz bağlantınızdan gece gündüz randevu alır, hatırlatma SMS'i kendiliğinden gider. Gelmeyenden kapora istersiniz, havale doğrudan sizin hesabınıza. Kasa, paket ve prim de telefonunuzda.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın. Kart bilgisi gerekmez: omvila.com.tr (bağlantı profilde).

#omvila #onlinerandevu #randevu #salonyönetimi #kuaför #berber #güzelliksalonu #spa

### Tanıdık an

Özellik anlatmayan, salon sahibinin yaşadığı anı gösteren kısa videolar. Ürün ekranı yok; seslendirme yok, her şey ekranda yazılı. Ses yine boş kalmaz: ortam (salon uğultusu, makas), olay sesleri (bildirim, titreşim, kalem) ve anla birlikte yükselip kesilen ritim (`efekt.py`'de sentezlenir, lisans gerekmez); OMVILA yalnız son 1,5 saniyede imza ("Her randevu tek yerde."). Amaç kaydedilmek ve etiketlenmek; açıklama yorum sorusuyla biter. Gülünen durumdur, müşteri küçümsenmez. Adlar uydurma; sayı, fiyat ve WhatsApp yok.

| Sıra | Ad | An | Durum |
|---|---|---|---|
| 1 | `cumartesi` | Aynı saati dört kanaldan beş kişi ister | Taslak (12,5 sn) |
| 2 | `yoldayim` | "Yoldayım, 5 dk" ile gerçek saat; bir gecikme günü kaydırır | Taslak (12,5 sn) |
| 3 | `gece-mesaj` | 23:40, salon kapalı, mesajlar düşer; sabah aynı kişiler takvimde | Taslak (12,5 sn) |
| 4 | `fiyat-ne` | Fön çekerken altı "Fiyat ne?" mesajı; her mesajda iş durur, fön üçte birde "Yarıda kaldı": "Her mesaj, yarım kalan bir iş." → "Fiyatlarınız bir yerde yazılı mı?" Fiyat ve cevap yok | Taslak (12,5 sn) |
| 5 | `son-dakika` | 13:02, boya karıştırılmış, 14:00–16:00 Selin'e ayrılmış; "Çok özür dilerim, bugün gelemeyeceğim." Blok boşalır, "şu an" çizgisi boş iki saatin içinden geçer: "İki saat, boş kaldı." → "Boşalan saati kim duyacak?" Müşteri özür diler, küçümsenmez | Taslak (12,5 sn) |
| 6 | `yanlis-gun` | Salı 13:05, kapıda Selin: "13:00'te randevum vardı." 13:00'te Ece var; yarının kartı kayarak gelir: Çarşamba 13:00 Selin. "Bugün değil miydi?" → "Randevu yarın, bugün yer yok." → "Tarih müşterinin elinde yazılı mı?" Kimin yanıldığı söylenmez | Taslak (12,5 sn) |
| 7 | `gecen-sefer` | Koltukta Melis: "Geçen seferki rengin aynısı." Defterde 5 Ekim satırı var, renk yazılmamış; mesajlarda "renk" araması boş; yan koltuktan Buse: "Ben yapmadım, sen yapmıştın." "Geçen seferki gibi olsun." → "Defterde yok, mesajlarda yok." → "Kimse hatırlamıyor." → "Müşterinin rengi nerede yazılı?" Renk numarası yok, müşteri küçümsenmez | Taslak (12,5 sn) |
| 8 | `kapali-gun` | Pazartesi, "Salon kapalı": 09:12'den 21:30'a cevapsız aramalar ve "Bugün açık mısınız?", "Kaçta açıyorsunuz?", "Hâlâ kapalı mısınız?" mesajları düşer. "Pazartesi. Salon kapalı." → "Telefon susmuyor." → "İzin günü, izin değil." → "Kapalı gününüz nerede yazılı?" Soran müşteri küçümsenmez | Taslak (12,5 sn) |
| 9 | `iki-ayse` | Salı 13:00, kapı zili: "Kapıda: Ayşe Hanım." Defterde bugün iki Ayşe, 11:00 Boya ve 15:00 Fön; soyadı ve numara yok. İki satır işaretlenir, notlar düşer: "2 saat geç?", "2 saat erken?" "Ayşe Hanım geldi." → "Hangi Ayşe?" → "Biri geç mi, biri erken mi?" → "Defterinizde soyadı var mı?" Kimin yanıldığı söylenmez | Taslak (12,5 sn) |
| 10 | `not-kagidi` | Aynanın kenarı randevu notlarıyla dolu: "Ayşe H. 3'te", "Cuma 11 Melis", "Seda pzt?", "Seda salı 4", "Ece perşembe?". "Ece" notu kopup düşer: "Biri düştü. Ne yazıyordu?" Seda'nın iki notuna soru işareti: "Seda pazartesi mi, salı mı?" → "Hangi not güncel?" Çözüm ve ürün ekranı yok, OMVILA yalnız imzada | Taslak (12,5 sn) |
| 11 | `sesli-mesaj` | "Elleriniz boyada, sesli mesaj geldi." Nur Hanım'dan 1:47'lik sesli mesaj; dinlemeye başlanır, konuşma parçaları düşer ("Merhaba, kusura bakmayın…", "Hani geçen sefer konuşmuştuk ya…", "Neyse, onu sonra anlatırım…"): "Bir dakika kırk yedi saniye." İleri sarılır, son parça işaretlenir: "Perşembe 4 olur mu?" → "İşe yarayan cümle en sonda." → "Bugün kaç tane dinlediniz?" Mesajlaşma ekranı genel çizim, uygulama adı ve logosu yok; OMVILA yalnız imzada | Taslak (12,5 sn) |
| 12 | `mesai-sonu` | "Saat 19:58, kapı kilitleniyor." Tabela "Kapalı"ya döner, kilit çevrilir; "Tam o an kapı çalınır.": "Beş dakikalık bir kesim olur mu?" Tabela geri "Açık", saat 20:41'e akar, "5 dk · 43 dk": "Beş dakika, kırk üç sürdü." → "Siz kapıyı açar mısınız?" Kapı çizim; kapıdaki kişi gösterilmez; OMVILA yalnız imzada | Taslak (12,5 sn) |
| 13 | `erken-gelen` | "Randevusu 14:00, 13:20'de kapıda.": "Erken geldim, hemen alabilir misiniz?" Koltukta "Dolu" rozeti, "Koltuk dolu, fön daha bitmedi."; saat 14:00'e akar, üç çay bardağı gelir: "Kırk dakika, üç çay." → "Erken geleni ne yaparsınız?" Saat ve koltuk çizim; müşteri gösterilmez; OMVILA yalnız imzada | Taslak (12,5 sn) |

**cumartesi**
```
Cumartesi 10:00. Biri mesaj atar, biri arar, biri Instagram'dan yazar, defterde de iki isim var. Saat bir, isteyen beş.

Sizin en çok istenen saatiniz hangisi? Yorumlara yazın.

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #cumartesi #salonhayatı #omvila
```

**yoldayim**
```
"Yoldayım, 5 dakika." Saat 14:00, sonra 14:12, 14:25, 14:38. Bir randevu gecikince arkasındaki bütün gün kayar.

Sizin duyduğunuz en uzun "5 dakika" kaç dakikaydı? Yorumlara yazın.

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #salonhayatı #gecikme #omvila
```

**gece-mesaj**
```
Salon kapandı, telefon susmadı. "Yarın yeriniz var mı?", "Kaçta açıyorsunuz?" Randevu bağlantınız profilinizdeyse müşteri boş saati gece kendisi seçer; sabah takviminizde görürsünüz.

Siz gece kaçta son mesaja cevap verdiniz? Yorumlara yazın.

#kuaför #berber #güzelliksalonu #salonsahibi #onlinerandevu #randevu #salonhayatı #omvila
```

**fiyat-ne**
```
Fön yarıda, telefon elde: "Fiyat ne?" Her mesaj ayrı bir cevap, her cevap yarım kalan bir iş. Fiyatlarınız randevu sayfanızda yazılıysa müşteri sormadan görür, boş saati de kendisi seçer.

Bugün kaç kez "fiyat ne?" diye soruldu? Yorumlara yazın.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #salonhayatı #onlinerandevu #omvila
```

**son-dakika**
```
Boya karıştırıldı, koltuk hazır, saat 13:02. "Çok özür dilerim, bugün gelemeyeceğim." İki saat bir anda boşalır. Boşalan saati bekleyen biri varsa ona haber gitmeli; yoksa o iki saat öylece geçer.

Siz son dakika iptalinden sonra boş saati nasıl dolduruyorsunuz? Yorumlara yazın.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #iptal #salonhayatı #omvila
```

**yanlis-gun**
```
Kapı çalar: "13:00'te randevum vardı." Takvime bakarsınız, 13:00'te başka biri var; onun randevusu yarın. Bugün yer yok. Randevunun tarihi müşterinin elinde yazılı olursa bu kapıdaki konuşma hiç yaşanmaz.

Sizin kapınızda kaç kez "bugün değil miydi?" soruldu? Yorumlara yazın.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #salonhayatı #hatırlatma #omvila
```

**gecen-sefer**
```
"Geçen seferki rengin aynısı." Deftere bakarsınız, tarih var, renk yok. Mesajlarda da yok, yan koltuktaki de hatırlamıyor. Kim yaptı, hangi hizmet, ne zaman: müşterinin geçmişi tek kartta durursa bir sonraki gelişinde aramak gerekmez.

Siz müşterilerinizin rengini nereye yazıyorsunuz? Yorumlara yazın.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #saçboyası #randevu #salonhayatı #omvila
```

**kapali-gun**
```
Pazartesi, salon kapalı. Sabah cevapsız arama, öğlen "Bugün açık mısınız?", akşam "Yarın sabah yer var mı?" İzin günü, izin değil. Kapalı gününüz randevu sayfanızda yazılıysa müşteri sormadan görür, açık olduğunuz günden saatini kendisi seçer.

Siz izin gününüzde telefona bakıyor musunuz? Yorumlara yazın.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #salonhayatı #izingünü #omvila
```

**iki-ayse**
```
Salı 13:00, kapı çalar: "Ayşe Hanım geldi." Defterde bugün iki Ayşe var, biri 11:00'de, biri 15:00'te; soyadı yok, numara yok. Gelen iki saat geç mi kaldı, iki saat erken mi geldi? Müşterinin adı, soyadı ve telefonu bir arada yazılıysa aynı adı taşıyan iki kişi karışmaz.

Sizin salonunuzda kaç Ayşe var? Yorumlara yazın.

14 gün ücretsiz deneyin: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #salonhayatı #müşterikaydı #omvila
```

**not-kagidi** (10 Şubat)
```
Aynanın kenarı randevu notlarıyla dolu. Biri düştü; ne yazıyordu? Seda için iki not var, biri pazartesi, biri salı. Hangisi güncel? Not kâğıdı yapışır, düşer, eskisi atılmaz; randevu tek yerde yazılıysa hangisinin güncel olduğu sorulmaz.

Sizin aynanızda kaç not var? Yorumlara yazın.

14 gün ücretsiz deneyin: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #salonhayatı #notkağıdı #omvila
```

**sesli-mesaj** (17 Şubat)
```
Elleriniz boyada, telefona bir dakika kırk yedi saniyelik sesli mesaj geliyor. Selam, özür, araya giren konular; işe yarayan tek cümle en sonda: "Perşembe 4 olur mu?" Müşteri boş saati kendisi görüp seçebilseydi bu mesaj hiç gelmezdi.

Bugün kaç tane dinlediniz? Yorumlara yazın.

14 gün ücretsiz deneyin: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #salonhayatı #seslimesaj #omvila
```

**mesai-sonu** (24 Şubat)
```
Saat 19:58, tabelayı çevirdiniz, kilidi döndürdünüz. Tam o an kapı çalınır: "Beş dakikalık bir kesim olur mu?" Beş dakika, kırk üç sürdü.

Siz kapıyı açar mısınız? Yorumlara yazın.

14 gün ücretsiz deneyin: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #salonhayatı #mesaisonu #omvila
```

**erken-gelen** (3 Mart)
```
Randevusu 14:00, saat 13:20'de kapıda: "Erken geldim, hemen alabilir misiniz?" Koltuk dolu, fön daha bitmedi. Kırk dakika, üç çay.

Erken geleni ne yaparsınız? Yorumlara yazın.

14 gün ücretsiz deneyin: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #salonhayatı #randevu #omvila
```

**sablon-bos-saat** (gönderi `01`–`03`)
```
Bu hafta boş saatiniz mi var? Hikâyenizde söyleyin. Günleri yazdığımız boş şablon hikâyemizde ve öne çıkanlarda "Şablon" adıyla duruyor: ekran görüntüsünü alın, saatlerinizi yazı aracıyla ekleyin, alttaki alana bağlantı çıkartmasını koyun.

Kaydedin; boş saat kalan her hafta işinize yarar.

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #hikâyeşablonu #salonyönetimi #omvila
```

**sablon-kurallar** (gönderi `01`–`03`)
```
Kuralınız var mı? Hikâyenizde yazın. İptal ve erteleme, kapora ve geç kalma başlıklarını yazdığımız boş şablon hikâyemizde ve öne çıkanlarda "Şablon" adıyla duruyor: ekran görüntüsünü alın, kuralınızı yazı aracıyla ekleyin, alttaki alana bağlantı çıkartmasını koyun, hikâyeyi öne çıkanlara ekleyin.

Yazılı kural tartışmayı baştan bitirir. Kuralı nasıl yazacağınızı "İptal kuralınızı nasıl yazarsınız" gönderimizde anlattık.

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #hikâyeşablonu #iptalkuralı #omvila
```

**sablon-kapali** (gönderi `01`–`03`)
```
Tatile mi çıkıyorsunuz, bakımda mı kapalısınız? Önceden söyleyin. Kapalı günleri, açılış gününü ve mesajlara ne zaman döneceğinizi yazdığınız boş şablon hikâyemizde ve öne çıkanlarda "Şablon" adıyla duruyor: ekran görüntüsünü alın, tarihleri yazı aracıyla ekleyin, alttaki alana bağlantı çıkartmasını koyun.

OMVILA kullanıyorsanız aynı günleri Çalışma saatleri › Özel gün ekle ile girin; randevu bağlantınız o günlere saat vermez.

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #hikâyeşablonu #tatil #omvila
```

**kapora, yeniden** (16 Ocak)
```
Gelmeyen müşteri boş kalan bir saat demek. Daha önce gelmeyenden kapora isteyin: müşteri havaleyi doğrudan sizin hesabınıza yapar, siz "Kapora geldi" deyince randevu onaylanır.

OMVILA ödemeye aracılık etmez, komisyon almaz. 31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#kapora #randevu #onlinerandevu #salonyönetimi #kuaför #berber #güzelliksalonu #omvila
```

**hatirlatma, yeniden** (17 Ocak)
```
Unutulan randevu boş kalan bir saat demek. OMVILA randevudan 1 gün ve 2 saat önce müşteriye SMS ile hatırlatır; uygulaması olan müşteriye bildirim olarak gider.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#randevuhatırlatma #randevu #onlinerandevu #salonyönetimi #kuaför #berber #güzelliksalonu #omvila
```

**gece-randevu, yeniden** (19 Ocak)
```
Saat gece 23:30, salon kapalı, telefonunuz sessizde. Müşteriniz bağlantınızdan üye olmadan randevu alır; sabah takviminizi açtığınızda randevu orada.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr

#onlinerandevu #randevu #randevual #salonyönetimi #kuaför #berber #güzelliksalonu #omvila
```

**bekleme, yeniden** (24 Ocak)
```
İptal gelen saat boş kalmak zorunda değil. Saat bekleme listesindeki müşteriye teklif edilir, 15 dakika onun için tutulur; kabul ederse randevu takviminizde.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#beklemelistesi #randevu #onlinerandevu #salonyönetimi #kuaför #berber #güzelliksalonu #omvila
```

**telefondan, yeniden** (26 Ocak)
```
Salonda bilgisayar olmasa da olur. Telefon numaranızla kaydolur; saatleri, hizmetleri ve ekibinizi telefondan kurarsınız. Kasa, paket ve stok da cebinizde.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#salonyönetimi #salonuygulaması #randevu #onlinerandevu #kuaför #berber #güzelliksalonu #omvila
```

**tekrar-randevu, yeniden** (31 Ocak)
```
Her ay gelen müşteriniz bu ay uğramadıysa OMVILA bunu fark eder. Her müşterinin ne sıklıkla geldiğini bilir, zamanı geçeni Müşteriler › Tekrar zamanı listesinde gösterir. Siz arar, "Arandı" diye işaretlersiniz; OMVILA müşterinize mesaj göndermez.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#salonyönetimi #müşteritakibi #randevu #kuaför #berber #güzelliksalonu #omvila
```

**daginik-gun, yeniden** (2 Şubat)
```
Defterde bir saat, mesajda bir soru, cevapsız aramalarda bir randevu; sonunda aynı saate iki kişi. OMVILA'da hepsi tek takvimde ve dolu saate ikinci randevu verilmez.

14 gün ücretsiz deneyin: omvila.com.tr (bağlantı profilde).

#randevu #randevutakvimi #onlinerandevu #salonyönetimi #kuaför #berber #güzelliksalonu #omvila
```

**hediye-ceki, yeniden** (7 Şubat)
```
14 Şubat'a bir hafta var. Hediye almak isteyen müşteriniz salonunuzdan alsın. Hediye çekini salonda satarsınız, kodunu müşterinize siz verirsiniz. Kod randevunun ödemesinde girilir, tutar ödemeden düşer. Çek salonda satılır ve salonda kullanılır.

14 gün ücretsiz deneyin: omvila.com.tr (bağlantı profilde).

#salonyönetimi #hediyeçeki #sevgililergünü #kuaför #berber #güzelliksalonu #omvila
```

**urun-stok, yeniden** (9 Şubat)
```
Raftaki ürünü de OMVILA'da tutun. Ürünü Tamamla ve ödeme al'da kaleme yazarsınız ya da randevusuz satarsınız; stoktan kendiliğinden düşer. Azalan ve tükenen ürün Ürünler listesinde işaretlenir. Satış salonda yapılır.

14 gün ücretsiz deneyin: omvila.com.tr (bağlantı profilde).

#salonyönetimi #stoktakibi #kuaför #berber #güzelliksalonu #omvila
```

**sadakat, yeniden** (14 Şubat)
```
Kâğıt damga kartı kaybolur, OMVILA'daki kaybolmaz. Her tamamlanan randevuda damga kendiliğinden eklenir; hedefe ulaşınca hediye hizmet kasada hazır olur. Hedefi ve hediyeyi siz seçersiniz. Müşteriniz kartını telefonundan görür.

14 gün ücretsiz deneyin: omvila.com.tr (bağlantı profilde).

#salonyönetimi #sadakatkartı #müşterisadakati #kuaför #berber #güzelliksalonu #omvila
```

### Bilgi (kaydırmalı)

Ürünü anlatmayan, salon sahibine işe yarar bilgi veren kaydırmalı gönderiler (4:5, 1080×1350). Amaç kaydedilmek ve bir salon sahibine gönderilmek; OMVILA en fazla bir sayfada bir cümleyle ve sonda imzada geçer. Hazır metin (mesaj, biyografi cümlesi) içerir. Fiyat, tutar, uydurma sayı yok; kapora her yerde salonun kendi IBAN'ına havaledir. PNG'ler `node docs/pazarlama/reels/ortak/sayfala.mjs <klasör>` ile `01.png`… olarak yazılır (git dışında).

| Sıra | Ad | Konu | Durum |
|---|---|---|---|
| 1 | `bilgi-kapora` | Gelmeyen müşteriden kapora nasıl istenir: kuralı duyurun, herkesten istemeyin, mesajı siz yazmayın, iade kuralı, takip (8 sayfa). Kapora mesajını OMVILA kendisi gönderdiği için elle yazılacak şablon yok; OMVILA 5. ve 7. sayfada geçer (21 Aralık 2026 düzeltmesi) | Taslak |
| 2 | `bilgi-iptal` | Randevu iptal kuralınızı nasıl yazarsınız: süre, geç iptal, tekrar eden, başka saat önerme, görünür yer (8 sayfa) | Taslak |
| 3 | `bilgi-baglanti` | Instagram biyografinize randevu bağlantısı: biyografiye ekleme, biyografi cümlesi, hikâyede bağlantı çıkartması, öne çıkanlar, mesaja bağlantıyla cevap (8 sayfa) | Taslak |
| 4 | `bilgi-hatirlatma` | Hatırlatma mesajını nasıl yazarsınız: iki kez gönderin, gerekeni yazın, değiştirme yolunu ekleyin, kısa ve sıcak tutun; örnek mesajlar (8 sayfa) | Taslak |
| 5 | `bilgi-gec-kalan` | Geç kalan müşteriye ne dersiniz: tolerans süresi, kısalacaksa kapıda söyleme, haber vereni ayırma, tekrar edene çözüm önerme, kuralı bir kez yazma; örnek mesajlar (8 sayfa) | Taslak |
| 6 | `bilgi-tekrar-gelen` | Düzenli müşteriniz neden gelmez oldu: ritmini bilin, sonraki randevuyu kapıda verin, ritmi geçeni arayın, nedenini sorun, listeyi her hafta açın; örnek cümleler. Mesaj ve kampanya önerilmez (8 sayfa) | Taslak |
| 7 | `bilgi-hediye-ceki` | Sevgililer Günü'nde hediye salonunuzdan olsun: tutarı hizmete bağlayın, kasada bir cümleyle sorun, hikâyede duyurun, kodu kartla verin, her çeki kaydedin; örnek cümleler. Geçerlilik, son kullanma, kısmi kullanım ve iade anılmaz (H-06) (8 sayfa) | Taslak |
| 8 | `bilgi-hizmet-listesi` | Hizmet listeniz soruları sizin yerinize cevaplasın: adı müşterinin diliyle yazın, süreyi gerçek yazın (bekleyen hizmette aşamalar), neyin dahil olduğunu bir satırda söyleyin, fiyatı sabit ya da başlayan olarak gösterin, listeyi kısa tutun. Tutar ve fiyat örneği yok; süreler örnek (8 sayfa) | Taslak |
| 9 | `bilgi-bos-saat` | Hafta içi boş saat boş kalmak zorunda değil: boşluğun desenini görün, hikâyenizde duyurun (`sablon-bos-saat`), isteyenleri bir listede tutun, düzenli müşteriye hafta içini önerin, uzun işleri sakin saate alın; örnek mesajlar. İndirim, kampanya ve tutar yok; haftalık desen örnek (8 sayfa) | Taslak |
| 10 | `bilgi-fotograf-izni` | Fotoğrafı paylaşmadan önce sorun: "Saç sizin eseriniz, yüz müşterinin."; çekmeden önce sorun (örnek cümle), nerede paylaşacağınızı söyleyin (etiket için ayrıca sorun), yüz görünmeden de olur ("hayır"a ısrar yok), izni not edin ve vazgeçerse kaldırın. OMVILA yalnız 7. sayfada: galeriye yüklerken panelin hatırlatması, konum bilgisi silinir; OMVILA onay kaydı tutmaz. Hukuki görüş değil, yasa maddesi yok (8 sayfa) | Taslak |
| 11 | `bilgi-bayram` | Bayram öncesi beş hazırlık: günleri kararlaştır (arife uzun gün, ilk iki gün kapalı, üçüncü gün kısa gün örneği), hikâyede erken duyur, düzenli müşteriyi ara, uzun işleri arifeden öne al, kapalı günü takvime de gir. Bayram tarihi yazılmaz. OMVILA cümlesi: çok günlü kapalı gün tek kayıt, online randevuya kapanır; arifede yalnız o günün saati | Taslak (8 sayfa) |

**bilgi-kapora**
```
Haber vermeden gelmeyen müşteri yüzünden saatleriniz boşa gidiyorsa kapora isteme zamanı gelmiştir. Kimseyi kırmadan kapora istemenin dört adımı sayfalarda; havale bilgisini müşterinize OMVILA gönderir.

Kaydedin; kapora isteyeceğiniz gün lazım olur.

#kuaför #berber #güzelliksalonu #salonsahibi #kapora #randevu #salonyönetimi #omvila
```

**bilgi-iptal**
```
Kural yoksa her iptal pazarlık olur. Süreyi, geç iptalde ne olacağını ve tekrar edene ne yapacağınızı baştan yazın; örnek cümleler sayfalarda, kopyalayıp kullanabilirsiniz.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #iptal #salonyönetimi #omvila
```

**bilgi-baglanti**
```
Müşteri yazmadan önce profilinize bakar. Randevu bağlantısı oradaysa "yer var mı" diye sormaz, saatini kendisi seçer. Biyografiye eklemek, hikâyede çıkartma ve öne çıkanlar için dört adım sayfalarda.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #onlinerandevu #instagramipuçları #salonyönetimi #omvila
```

**onay** (15 Ocak)
```
Online randevuya geçmek istiyorsunuz ama takvim kontrolünüzden çıkmasın. "Randevular onayımla kesinleşsin" açıkken her talep onayınızı bekler; tek dokunuşla onaylarsınız, müşteriye haber gider.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr

#onlinerandevu #randevu #salonyönetimi #kuaför #berber #güzelliksalonu #salonsahibi #omvila
```

**musteri-karti** (22 Ocak)
```
"Geçen seferki gibi olsun." Müşteri kartını açın: hangi hizmet, kim yaptı, ne zaman; müşteri eklenirken yazdığınız not, paketi ve kaç kez geldiği aynı kartta.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr

#müşteriyönetimi #randevu #salonyönetimi #kuaför #berber #güzelliksalonu #salonsahibi #omvila
```

**personel** (29 Ocak)
```
Ekip büyüdü, kim neyi görsün? Her personel kendi telefonuyla girer ve yalnız kendi takvimini görür. Rolü siz verirsiniz; müşterinin telefon numarası personelde gizli kalır.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#salonyönetimi #salonuygulaması #kuaför #berber #güzelliksalonu #salonsahibi #ekip #omvila
```

**ozel-gun** (5 Şubat)
```
Salon bir gün kapalı ama randevu bağlantınız açık mı? Çalışma saatleri › Özel gün ekle ile o günü kapatırsınız; müşteriniz bağlantıda "Kapalı" görür, saat seçemez. Uzun ya da kısa bir günde yalnız o günün saatlerini değiştirirsiniz.

14 gün ücretsiz deneyin: omvila.com.tr (bağlantı profilde).

#salonyönetimi #çalışmasaatleri #onlinerandevu #kuaför #berber #güzelliksalonu #salonsahibi #omvila
```

**tekrarlayan** (12 Şubat)
```
Düzenli müşteriniz dört haftada bir geliyor; her seferinde baştan mı yazıyorsunuz? Yeni randevuda "Tekrar"dan her hafta, 2 haftada bir ya da 4 haftada bir seçersiniz; sonraki randevular takvime kendiliğinden yazılır. Bir kez gelemeyecekse yalnız o randevuyu, bırakırsa bu ve sonrakileri iptal edersiniz.

14 gün ücretsiz deneyin: omvila.com.tr (bağlantı profilde).

#salonyönetimi #randevu #düzenlimüşteri #kuaför #berber #güzelliksalonu #salonsahibi #omvila
```

**surukle** (19 Şubat)
```
Müşteri arıyor: "Saatimi biraz ileri alabilir miyiz?" OMVILA'nın salon panelinde randevuyu tutun, yeni saate sürükleyin; müşteriye yeni saati bildiren mesaj kendiliğinden gider. İsterseniz başka bir personele taşıyın. Saat doluysa randevu geri döner; iki randevu üst üste binmez.

14 gün ücretsiz deneyin: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #salonyönetimi #omvila
```

**sayfa-galeri** (26 Şubat)
```
Müşteri bağlantınızı açtı ama salonunuzu hiç görmedi. OMVILA'da rezervasyon sayfanıza salonunuzun fotoğraflarını ekleyin, sıralayın, kapak rengini seçin. Müşteri hizmeti seçmeden önce salonunuzu görür, randevusunu da aynı sayfadan alır.

14 gün ücretsiz deneyin: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #salonyönetimi #omvila
```

**sessiz-saat** (5 Mart)
```
Randevu sabah dokuzda; iki saat önceki hatırlatma yedide mi gitsin? OMVILA'da hatırlatma zamanlarını siz seçersiniz; gece ya da sabah erkene denk gelen hatırlatma sabah sekize kayar. Doğrulama kodu ve kapora mesajı beklemez, hemen gider.

14 gün ücretsiz deneyin: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #salonyönetimi #omvila
```

**bilgi-hatirlatma**
```
Unutan müşteri kötü niyetli değildir; hatırlatma ona gelemeyeceğini zamanında söyleme fırsatı verir. Ne zaman gönderilir, içinde ne olur, nasıl yazılır: dört adım ve kopyalayıp kullanabileceğiniz örnek mesajlar sayfalarda.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #hatırlatma #salonyönetimi #omvila
```

**bilgi-gec-kalan** (18 Ocak)
```
Geç kalan müşteriye ne dersiniz? Kızmadan, baştan söylenmiş bir kuralla. Tolerans süresini belirleyin, hizmet kısalacaksa kapıda söyleyin, "yoldayım" diyeni ayırın, tekrar edene sitem değil çözüm önerin. Örnek mesajlar içeride.

Kaydedin; bir sonraki gecikmede lazım olur. Bir salon sahibi arkadaşınıza da gönderin.

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #salonhayatı #müşteriilişkileri #omvila
```

**bilgi-tekrar-gelen** (25 Ocak)
```
Düzenli müşteriniz neden gelmez oldu? Genelde küsmedi; araya iş girdi, unuttu. Her müşterinin ritmini bilin, sonraki randevuyu kapıda verin, ritmi geçeni toplu mesajla değil kişisel bir aramayla arayın, nedenini sorun. Örnek cümleler içeride.

Kaydedin; bu hafta kimi arayacağınızı bilin. Bir salon sahibi arkadaşınıza da gönderin.

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #salonhayatı #müşteriilişkileri #omvila
```

**bilgi-hediye-ceki** (1 Şubat)
```
14 Şubat'a iki hafta var. Hediye arayan çok, salonunuzda hediye çeki olduğunu bilen az. Tutarı bir hizmete bağlayın, kasada bir cümleyle sorun, hikâyenizde duyurun, kodu küçük bir kartla verin ve her çeki kaydedin. Kopyalayabileceğiniz cümleler içeride.

Kaydedin; 14 Şubat'a hazır girin. Bir salon sahibi arkadaşınıza da gönderin.

#kuaför #berber #güzelliksalonu #salonsahibi #hediyeçeki #sevgililergünü #salonyönetimi #omvila
```

**bilgi-hizmet-listesi** (8 Şubat)
```
"Bu ne, ne kadar sürer?" diye yazan müşteri cevap bekler, siz o sırada koltuktasınız. Hizmet listeniz bu soruları sizin yerinize cevaplasın: adı müşterinin diliyle yazın, süreyi gerçek yazın, neyin dahil olduğunu bir satırda söyleyin, fiyatı sabit mi başlayan mı göstereceğinize karar verin, listeyi kısa tutun.

Kaydedin; listenizi bu hafta müşterinin gözüyle bir kez okuyun. Bir salon sahibi arkadaşınıza da gönderin.

#kuaför #berber #güzelliksalonu #salonsahibi #hizmetlistesi #salonyönetimi #omvila
```

**bilgi-bos-saat** (15 Şubat)
```
Cumartesi dolar, salı sabahı boş kalır. Boş olduğunu çoğu zaman bilen tek kişi sizsiniz. İndirim yapmadan doldurmanın beş yolu: boşluğun desenini görün, hikâyenizde gün gün duyurun, isteyenleri bir listede tutun, düzenli müşteriye hafta içini önerin, uzun işleri sakin saate alın. Kopyalayabileceğiniz cümleler içeride.

Kaydedin; bu hafta bir boş saati doldurun. Bir salon sahibi arkadaşınıza da gönderin.

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #salonyönetimi #omvila
```

**bilgi-fotograf-izni** (22 Şubat)
```
Saç sizin eseriniz, yüz müşterinin. Fotoğrafı paylaşmadan önce sorun: sonuç ortadayken tek cümle yeter. Nerede paylaşacağınızı söyleyin, etiketlemeden önce ayrıca sorun. Yüz görünmeden de güzel fotoğraf olur; "hayır" diyene ısrar etmeyin. İzni not edin, müşteri vazgeçerse fotoğrafı kaldırın. Kopyalayabileceğiniz izin cümlesi içeride.

Kaydedin; bir salon sahibi arkadaşınıza da gönderin.

#kuaför #berber #güzelliksalonu #salonsahibi #fotoğraf #salonyönetimi #omvila
```

**bilgi-bayram** (1 Mart)
```
Bayramdan önceki günler her yıl dolar; günlerini erken söyleyen salon takvimini sakin doldurur. Hangi gün kapalı, arife uzun mu, kim çalışıyor: şimdi kararlaştırın, hikâyenizde tek paylaşımla duyurun. Düzenli müşterinizi yer kalmadan siz arayın, uzun işleri arifeden öne alın. Kapalı günü takvime de girin: OMVILA'da bayram günleri tek kayıtla kapalı gün olur, o günler online randevuya kapanır.

Kaydedin; bir salon sahibi arkadaşınıza da gönderin.

#kuaför #berber #güzelliksalonu #salonsahibi #bayram #salonyönetimi #omvila
```

### Soru-cevap

Salon sahibinin sorduğu tek soru ve kısa cevap; 3 sayfalık kaydırmalı (4:5): soru (koyu), cevap, "sonra ne olur" (koyu). Cevap ürünün bugünkü gerçeğine dayanır, yeni vaat ve sayı yok; kanal adı (SMS, WhatsApp) gerekmedikçe anılmaz, mağaza uygulamaları (K4) anılmaz. Son sayfa yorumda soru ister: sonraki soru-cevaplar yorumlardan da seçilebilir. PNG'ler `sayfala.mjs` ile (git dışında).

| Sıra | Ad | Soru | Durum |
|---|---|---|---|
| 1 | `soru-uygulama` | "Müşterim uygulama indirmek zorunda mı?" Hayır: bağlantıya dokunur, hizmeti ve saati seçer, telefonuna gelen kodu yazar; randevusunu mesajdaki bağlantıdan görür, süre içinde değiştirir ya da iptal eder | Taslak |
| 2 | `soru-kart` | "Denemek için kart bilgisi gerekiyor mu?" Hayır: telefon numarası, gelen kod, salon kurulumu; kart ve şifre yok. 31 Ocak'a kadar kaydolana 30 gün her şey açık, 400 mesaj kontörü hediye (açılış kampanyası). Süre bitince kendiliğinden ücret çekilmez; devam edilmezse 7 gün her şey çalışır, sonra salt okunur, veriler görünür ve dışa aktarılır. Fiyat, plan adı ve ödeme yolu yok | Taslak |
| 3 | `soru-veri` | "Müşteri listem kimde kalır?" Sizde: başka salon göremez, istediğiniz an CSV olarak indirirsiniz, eski listeyi CSV ile getirirsiniz. Panelde Müşteriler › Dışa aktar, yetki işletme sahibinde; abonelik kapansa da panel salt okunur, liste dışa aktarılır. Arşiv ve silme süreleri anılmaz | Taslak |
| 4 | `soru-iptal` | "Müşteri iptal için beni aramak zorunda mı?" Hayır: randevu mesajındaki bağlantıdan iptal eder ya da saatini değiştirir; üye olmaz, uygulama indirmez; iptal edilen saat takvimde boşalır. Ücretsiz iptal süresini salon Ayarlar › Randevu kuralları'ndan belirler; süre geçince bağlantı "salonu arayın" der, salon her zaman iptal edebilir. Kanal adı ve süre sayısı anılmaz | Taslak |
| 5 | `soru-online-hizmet` | "Her hizmetimi online randevuya açmak zorunda mıyım?" Hayır: önce görüşmek istediğiniz hizmeti online randevuya kapatırsınız, sayfada görünmez; aynı ayar personelde de var; özel gün eklenen gün online randevuya kapanır. Açık olanı da "Randevular onayımla kesinleşsin" ile görmeden kesinleştirmezsiniz. Salonu tümden kapatan ayar olmadığı için o vaat edilmez | Taslak |
| 6 | `soru-kontor` | "SMS kontörü bitince ne olur?" Cevap "Durmaz.": Randevu (online randevu alınır, takvim çalışır) / SMS (kontör gelene kadar gönderilmez) / Haber (azalınca panelde uyarı ve e-posta, bitince günde bir e-posta). Son sayfa "Bitmeden alın.": panelde "Kontör al", paket seçilir, havaleyle ödenir; bakiye Ayarlar › Bildirimler ve SMS'te. Tutar, eşik sayısı, uygulama bildirimi ve WhatsApp yok | Taslak |
| 7 | `soru-izin` | "Personelin izin günü nasıl girilir?" Cevap "Bir kayıt.": Personel bölümünden izin eklenir (panelde Personel › İzin ve tatil, İşletme uygulamasında personel kartı › İzinler; ikisi de adıyla anılmaz); Kim, ne zaman (tüm gün ya da birkaç saat) / Saatler kapanır (o saatlere bağlantıdan randevu alınmaz) / Randevular silinmez (etkilenenler görünür, başka kişiye taşınır). Son sayfa: tür (yıllık izin, eğitim, mola), bütün şubelerde geçerli. sağlık anılmaz | Taslak |
| 8 | `soru-gelmeyen` | "Hep gelmeyen müşteriye ne yapabilirim?" Cevap "Kapora isteyin.": Sayılır (gelmediği her randevu müşteri kartına yazılır) / Riskli olur (kaç kez gelmeyenin riskli sayılacağını salon seçer; varsayılan sayı yazılmaz) / Kapora istenir (riskli müşteri havaleyi salonun hesabına yapar; kapora ayarı "Yalnızca riskli müşterilerde" iken, varsayılan). Sayfa 3: salonun girdiği randevuda "Kapora iste", tutarı salon yazar; havale gelince "Kapora geldi". Tutar yok | Taslak (3 sayfa) |

**soru-uygulama**
```
"Müşterim uygulama indirmek zorunda mı?" Hayır. Bağlantınıza dokunur, hizmeti ve boş saati seçer, telefonuna gelen kodu yazar; üyelik ve şifre yok. Randevusunu da mesajdaki bağlantıdan görür, değiştirir.

Sizin sorunuz ne? Yorumlara yazın, sıradaki soru-cevapta cevaplayalım.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #onlinerandevu #randevu #salonyönetimi #omvila
```

**soru-kart**
```
"Denemek için kart bilgisi gerekiyor mu?" Hayır. Telefon numaranızı yazar, gelen kodu girer, salonunuzu kurarsınız. 31 Ocak'a kadar kaydolursanız 30 gün her şey açık, 400 mesaj kontörü hediye. Süre bitince kendiliğinden ücret çekilmez; devam etmezseniz verileriniz görünür kalır, dışa aktarabilirsiniz.

Sizin sorunuz ne? Yorumlara yazın, sıradaki soru-cevapta cevaplayalım.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #ücretsizdeneme #randevu #salonyönetimi #omvila
```

**sablon-ekibimiz** (gönderi, 30 Ocak)
```
Müşteri koltuğa oturmadan sizi tanısın. Hikâyemizdeki boş şablonun ekran görüntüsünü alın, her daireye bir fotoğraf koyun, altına adı ve uzmanlığı yazın; alttaki alana bağlantı çıkartmasını ekleyin. OMVILA'da rezervasyon bağlantınızdan randevu alan müşteri kiminle olacağını seçer ya da "Fark etmez" der.

Şablon öne çıkanlarda "Şablon" adıyla duruyor. Kaydedin; ekibe yeni biri katılınca yeniden paylaşın.

#kuaför #berber #güzelliksalonu #salonsahibi #ekibimiz #hikâyeşablonu #instagramhikâye #omvila
```

**sablon-hediye-ceki** (gönderi, 6 Şubat)
```
14 Şubat'a hazır şablon. Hikâyemizdeki boş şablonun ekran görüntüsünü alın, salonunuzun adını ve hediye edilebilecek hizmetleri yazı aracıyla yazın, alttaki alana konum çıkartmasını koyun. OMVILA'da çeki Kasa › Hediye çekleri'nden satarsınız; kodu müşterinize siz verirsiniz.

Şablon öne çıkanlarda "Şablon" adıyla duruyor. Kaydedin; 14 Şubat'a kadar birkaç kez paylaşın.

#kuaför #berber #güzelliksalonu #salonsahibi #hediyeçeki #sevgililergünü #hikâyeşablonu #omvila
```

**sablon-hizmetler** (gönderi, 13 Şubat)
```
Hizmet listeniz hikâyenizde. Hikâyemizdeki boş şablonun ekran görüntüsünü alın, en çok sorulan dört hizmetinizi, süresini ve neyin dahil olduğunu yazı aracıyla yazın, alttaki alana bağlantı çıkartmasını koyun. OMVILA'da müşteri randevu bağlantınızda hizmeti adı, süresi ve açıklamasıyla görüp seçer.

Şablon öne çıkanlarda "Şablon" adıyla duruyor. Kaydedin; hizmet değişince yeniden paylaşın.

#kuaför #berber #güzelliksalonu #salonsahibi #hizmetlistesi #hikâyeşablonu #omvila
```

**sablon-yorum** (gönderi, 20 Şubat)
```
Güzel yorumu hikâyenize taşıyın. Önce müşterinize sorun: yorumunu paylaşabilir misiniz? İzin vermeyeninkini paylaşmayın. Hikâyemizdeki boş şablonun ekran görüntüsünü alın; yorumu, yıldızları ve hizmeti yazın, tam ad yerine baş harf kullanın. Alttaki alana bağlantı çıkartmasını koyun; yorumu okuyan, randevusunu aynı hikâyeden alır.

Şablon öne çıkanlarda "Şablon" adıyla duruyor. Kaydedin; her güzel yorumda yeniden kullanın.

#kuaför #berber #güzelliksalonu #salonsahibi #müşteriyorumu #hikâyeşablonu #omvila
```

**sablon-once-sonra** (gönderi, 27 Şubat)
```
Emeğinizi yan yana gösterin. Çekmeden önce müşterinize sorun; isterse yüzü görünmeden çekin. İki fotoğrafı aynı açıdan, aynı ışıkta çekin. Hikâyemizdeki boş şablonun ekran görüntüsünü alın, fotoğrafları yerleştirin, hizmeti yazın; alttaki alana bağlantı çıkartmasını koyun. İzin notunu silmeyin.

OMVILA'da aynı fotoğrafı rezervasyon sayfanızın galerisine de ekleyin; müşteri randevu almadan önce görür. Şablon öne çıkanlarda "Şablon" adıyla duruyor.

#kuaför #berber #güzelliksalonu #salonsahibi #öncesonra #hikâyeşablonu #omvila
```

**sablon-bayram** (gönderi, 6 Mart)
```
Bayram saatleriniz tek hikâyede. Hikâyemizdeki boş şablonun ekran görüntüsünü alın; her satıra günü ve saati yazın, kapalı gün için "Kapalı" yazın. Alttaki alana bağlantı çıkartmasını koyun; müşteri sormadan bilir, randevusunu şimdiden alır. Arifeden birkaç gün önce bir kez daha paylaşın.

OMVILA'da aynı günleri özel gün olarak girin; kapalı günler online randevuya kapanır. Şablon öne çıkanlarda "Şablon" adıyla duruyor.

#kuaför #berber #güzelliksalonu #salonsahibi #bayram #hikâyeşablonu #omvila
```

**soru-veri**
```
"Müşteri listem kimde kalır?" Sizde. Başka bir salon listenizi göremez; istediğiniz an panelde Müşteriler › Dışa aktar ile CSV olarak indirirsiniz. Eski programınızdaki listeyi de CSV ile getirirsiniz. Aboneliğinizi kapatsanız da listenizi yine dışa aktarabilirsiniz.

Sizin sorunuz ne? Yorumlara yazın, sıradaki soru-cevapta cevaplayalım.

31 Ocak'a kadar kaydolun, 30 gün ücretsiz kullanın: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #müşterilistesi #randevu #salonyönetimi #omvila
```

**soru-iptal** (4 Şubat)
```
"Müşteri iptal için beni aramak zorunda mı?" Hayır. Randevu mesajındaki bağlantıdan iptal eder ya da saatini değiştirir; üye olmaz, uygulama indirmez. İptal edilen saat takviminizde boşalır. Ücretsiz iptal süresini siz belirlersiniz; süre geçince bağlantı müşteriye salonu aramasını söyler.

Sizin sorunuz ne? Yorumlara yazın, sıradaki soru-cevapta cevaplayalım.

14 gün ücretsiz deneyin: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #randevu #iptal #salonyönetimi #omvila
```

**soru-online-hizmet** (11 Şubat)
```
"Her hizmetimi online randevuya açmak zorunda mıyım?" Hayır. Önce görüşmek istediğiniz hizmeti online randevuya kapatırsınız, bağlantınızda görünmez; aynı ayar personelde de var. Özel gün eklediğiniz gün online randevuya kapanır. Açık olanı da görmeden kesinleştirmek istemezseniz "Randevular onayımla kesinleşsin" deyin.

Sizin sorunuz ne? Yorumlara yazın, sıradaki soru-cevapta cevaplayalım.

14 gün ücretsiz deneyin: omvila.com.tr (bağlantı profilde).

#kuaför #berber #güzelliksalonu #salonsahibi #onlinerandevu #salonyönetimi #omvila
```

**soru-kontor** (18 Şubat)
```
SMS kontörü bitince ne olur? Randevular durmaz: bağlantınızdan online randevu alınır, takviminiz çalışır. Kontör gelene kadar yalnız müşteriye SMS gönderilmez. Kontör azalınca panelde uyarı ve e-posta, bitince günde bir e-posta gelir. Bitmeden panelde "Kontör al"a basın, paketi seçin, havaleyle ödeyin.

Sorunuz mu var? Yorumlara yazın, sıradaki soru-cevapta cevaplayalım.

#kuaför #berber #güzelliksalonu #salonsahibi #sms #salonyönetimi #omvila
```

**soru-izin** (25 Şubat)
```
Personelin izin günü nasıl girilir? OMVILA'da Personel bölümünden izin ekleyin: kişiyi seçin, tüm gün ya da birkaç saat girin. O saatlere bağlantınızdan randevu alınmaz. Var olan randevular silinmez; etkilenenleri görür, başka kişiye taşırsınız. Eğitim ve mola da aynı yerden girilir; izin kişinin çalıştığı bütün şubelerde geçerlidir.

Sorunuz mu var? Yorumlara yazın, sıradaki soru-cevapta cevaplayalım.

#kuaför #berber #güzelliksalonu #salonsahibi #personel #salonyönetimi #omvila
```

**soru-gelmeyen** (4 Mart)
```
Hep gelmeyen müşteriye ne yapabilirim? Kapora isteyin. OMVILA'da gelmediği her randevu müşteri kartına yazılır; kaç kez gelmeyenin riskli sayılacağını siz seçersiniz. Riskli müşteri bağlantıdan randevu alırken kaporayı salonunuzun hesabına havale eder. Telefonla gelen randevuda da "Kapora iste" deyin; havale gelince "Kapora geldi" ile işaretleyin.

Sorunuz mu var? Yorumlara yazın, sıradaki soru-cevapta cevaplayalım.

#kuaför #berber #güzelliksalonu #salonsahibi #kapora #salonyönetimi #omvila
```

## 6. Altyapıda sıradaki iş

Seri büyüdükçe kopyala-yapıştır yerine:

- Ortak stiller ve kapanış sahnesi tek dosyaya (`ortak/reels.css`, kapanış parçası).
- Sahne zamanlaması sesten otomatik: `kaydet.mjs` sessizlikleri ölçer, HTML'deki `data-cumle="3"` gibi işaretli öğelere gecikme verir.
- Ekran çekimi tek komut: hangi e2e ekranının çekileceği videonun yanındaki listeden okunur.
