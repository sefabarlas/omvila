# Reels planı

Instagram için 13–16 saniyelik dikey tanıtım videoları. Örnek ve kalıp: `kapora/video.html` → `kapora/kapora.mp4`.

**Klasör düzeni:** her video kendi klasöründedir: `<ad>/video.html` (sahneler), `<ad>/ses.mp3` (seslendirme), `<ad>/efekt.wav` (`efekt.py`'nin ürettiği efektler; seslendirme varsa altında kısık çalar), `<ad>/gorseller/`, çıktı `<ad>/<ad>.mp4` ve `<ad>/kapak.png`. Ortak araçlar `ortak/`'tadır: `kaydet.mjs` (kayıt) ve `sesler.py` (efekt sentezi). MP4, ses ve kapak git dışıdır.

## 0. Lansman öncesi

Profilde (instagram.com/omvila.app) Aralık 2026 itibarıyla altı statik gönderi var: "Her randevu tek yerde · Yakında" duyurusu, "Randevular telefonda, defterde, mesajlarda" (tanıdık mı), "Online randevu, dört adımda", "Kapora doğrudan sizin hesabınıza", "Salonda panel, cepte uygulama", "İptal edilen saat boş kalmasın". Gönderiler marka kurallarına uyar ve kalır: ürün zaten görünür olduğu için "ürün hiç görünmez" merak haftası yapılmaz. Reels'ler bu gönderilerin hareketli eşidir; biri okutur, öteki gösterir.

Amaç: Yakında sayfasının "Haber al" listesine yönlendirmek. Her videonun sonu: "Yakında · omvila.com.tr". Lansman tarihi kesinleşmeden tarih ve geri sayım yok; ilk salonlara avantaj (ör. ek deneme süresi) ürün sahibi karar vermeden anılmaz.

| Sıra | Ad | İçerik | Eşi olan gönderi |
|---|---|---|---|
| 1 | `logo` | Amblemin hikâyesi, kelime markası, "Her randevu tek yerde.", "Yakında". Profilde sabitlenir (hazır, ses efektli) | Her randevu tek yerde |
| 2 | `kimin-icin` | "Berberler için. Kuaförler için. Spalar için. Diyetisyenler için." → "Randevuyla çalışan her işletme için." (hazır, ses efektli) | Her randevu tek yerde |
| 3 | `daginik-gun` | "Randevular her yerde." Defter, cevapsız arama, "yarın 3'te yeriniz var mı?" mesajı, aynı saate iki kişi üst üste birikir; hepsi tek takvime toplanır, çakışma engeli görünür. Seslendirmesiz (hazır, ses efektli) | Randevular telefonda, defterde, mesajlarda |
| 4 | `kapora` | § 2'deki kapora videosu; kapanış "Yakında" (hazır; sondaki "Yakında." bekleme seslendirmesinden eklendi) | Kapora doğrudan sizin hesabınıza |
| 5 | `bekleme` | § 2; kapanış "İptal edilen saat boş kalmasın." (hazır; seslendirme ve altında efektler, kapanışta "Omvila. Yakında.") | İptal edilen saat boş kalmasın |
| 6 | `gece-randevu` | § 2; kapanış "Kapalıyken de randevu alın." (hazır; seslendirme ve altında efektler) | Online randevu, dört adımda |
| 7 | `hatirlatma` | § 2; kapanış "Unutulan randevu kalmasın." (hazır; seslendirme ve altında efektler) | Randevular telefonda, defterde… |
| — | hikâye anketleri | Reels değil hikâye, aralara: "Haftada kaç müşteriniz gelmiyor?", "Randevuları nerede tutuyorsunuz?" | — |
| Lansman | `yayinda` | Logo animasyonu + "Omvila yayında" + 14 gün ücretsiz deneme; ardından § 2'nin kalanı | — |
| Lansman sonrası | `kurucu` | Kurucunun kameraya 30–40 sn konuşması: neden, hangi dert. Kurucu kameraya hazır olduğunda; metni biz hazırlarız | — |

Profil: biyografi bağlantısı Yakında sayfası; öne çıkan hikâyeler "Omvila nedir", "Soru-cevap", "Kimin için". Mevcut gönderiler silinmez; sıfırdan başlamak istenirse Instagram'ın "Arşivle" seçeneği kullanılır (geri alınabilir).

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
- **Söz verme sınırları:** kapora doğrudan işletmenin hesabına; WhatsApp (kanal canlıda çalışana kadar), salon keşfi ve kartla abonelik ödemesi anılmaz; "güzellik sektörü" diye daraltılmaz.

## 2. Seri

Sıra, en sık duyulan dertten başlar. Her satırdaki süre ve sayılar `docs/alan/sureler-ve-ayarlar.md`'deki varsayılanlardır; değişirse metin de değişir.

| # | Ad | Dert (sahne 1) | Çözüm ve an (sahne 2–3) | Ekranlar | Durum |
|---|---|---|---|---|---|
| 1 | `kapora` | Müşteri gelmedi, saat boşa gitti | Daha önce gelmeyenden kapora; havale gelince "Kapora geldi" | Rezervasyon `Havale`, panel `RandevuPanelHavale` | Hazır |
| 2 | `hatirlatma` | Müşteri randevuyu unuttu | 1 gün ve 2 saat önce SMS kendiliğinden gider; uygulaması olana bildirim | SMS ve kilit ekranı bildirimi çizildi (metinler `bildirimler.md` şablonlarından, kilit ekranı `PushMusteri` düzeninde) | Hazır (seslendirmeli) |
| 3 | `bekleme` | İptal geldi, saat boş kalacak | Saat bekleme listesindekine teklif edilir, 15 dk onun için tutulur | Rezervasyon `BeklemeTeklif` (panel listesi şeritli ve küçük kaldığı için salon tarafı kartla anlatıldı) | Hazır (seslendirmeli) |
| 4 | `gece-randevu` | Saat 23:40, telefonunuz sessizde | Müşteri bağlantınızdan üye olmadan randevu alır; sabah takvimde görürsünüz | Rezervasyon `Saat` (gün şeridi kırpıldı), `Basari`; sabah takvimi çizildi (panel `Main` görüntüsünde başka tarih ve şeritler var) | Hazır (seslendirmeli) |
| 5 | `baglanti-qr` | Instagram'dan "fiyat ne, yer var mı" mesajları | Profildeki bağlantı ve tezgâhtaki QR kart randevu alır | Panel QR kartı (`qr-kart.e2e`), rezervasyon salon sayfası | Metin |
| 6 | `kapida-sira` | Randevusuz gelen müşteri ne kadar bekleyecek | Kapıda sıra: kim bekliyor, tahmini süre; sırası gelince randevuya çevir | Panel `KapidaSira` | Metin |
| 7 | `gelmedi` | 15 dakika geçti, müşteri yok | Randevu kendiliğinden "Gelmedi" olur; geldiyse geri alınır; iki kez gelmeyen riskli sayılır | Panel `Main`, müşteri kartı | Metin |
| 8 | `kasa` | Gün bitti, kasa tuttu mu | Tamamla ve ödeme al; günün tahsilatları; günü kapat | Panel `OdemeAl`, `Kasa` | Metin |
| 9 | `prim` | Ay sonu prim hesabı | Prim kendiliğinden hesaplanır; personel kendi primini görür | Panel `Raporlar`, işletme uygulaması Primim | Metin |
| 10 | `paket` | 10 seanslık paketin kaçı kaldı | Paket satılır, seans her randevuda düşer, müşteri kalanını görür | Panel `PaketSat`, müşteri kartı paketler | Metin |
| 11 | `gecis` | Eski programdan geçmek gözünüzü korkutuyor | Müşteri listesi CSV ile gelir, aynı kişiler birleşir; veri size aittir | Panel `MusteriIceAktar`, `Musteriler` | Metin |
| 12 | `deneme` | Kart bilgisi istemeyen deneme var mı | 14 gün ücretsiz, kart gerekmez, 200 SMS kontörü hediye | Panel `Kayit`, `KayitKurulum` | Metin |

"Metin": seslendirme taslağı aşağıda, ürün sahibinin onayını bekliyor.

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

[confident] Bağlantınızı profilinize ekleyin… QR kartı tezgâha koyun.

[cheerful] Müşteri boş saati kendisi seçer.

[warm] Omvila. On dört gün ücretsiz deneyin.
```

**6 · kapida-sira**
```
[warm] Randevusuz müşteri geldi.
Ne kadar bekleyecek?

[confident] Kapıda sırada kimin beklediğini… ve tahmini süreyi görürsünüz.

[cheerful] Sırası gelince… tek dokunuşla randevuya çevirin.

[warm] Omvila. On dört gün ücretsiz deneyin.
```

**7 · gelmedi**
```
[warm] On beş dakika geçti.
Müşteri yok.

[confident] Randevu kendiliğinden… gelmedi olarak işaretlenir.
Geç geldiyse geri alırsınız.

[cheerful] İki kez gelmeyen müşteriden… bir dahaki sefere kapora istenir.

[warm] Omvila. On dört gün ücretsiz deneyin.
```

**8 · kasa**
```
[warm] Gün bitti.
Kasa tuttu mu?

[confident] Randevuyu tamamlarken ödemeyi alırsınız.
Nakit, kart, havale… hepsi tek listede.

[cheerful] Günü kapatın… rakamlar hazır.

[warm] Omvila. On dört gün ücretsiz deneyin.
```

**9 · prim**
```
[warm] Ay sonu geldi.
Prim hesabı yine kâğıtta mı?

[confident] Omvila, her personelin primini… kendiliğinden hesaplar.

[cheerful] Ekibiniz de kendi primini… telefonundan görür.

[warm] Omvila. On dört gün ücretsiz deneyin.
```

**10 · paket**
```
[warm] On seanslık paket.
Kaçı kaldı?

[confident] Paketi satarsınız… her randevuda seans kendiliğinden düşer.

[cheerful] Müşteriniz de kalan seansını… telefonundan görür.

[warm] Omvila. On dört gün ücretsiz deneyin.
```

**11 · gecis**
```
[warm] Eski programdan geçmek mi?
Gözünüz korkmasın.

[confident] Müşteri listenizi… dosyayla getirirsiniz.
Aynı kişiler birleşir.

[cheerful] Ve müşterileriniz… her zaman size aittir.

[warm] Omvila. On dört gün ücretsiz deneyin.
```

**12 · deneme**
```
[warm] Denemek için kart bilgisi mi?
Gerek yok.

[confident] Telefon numaranızla kaydolun.
On dört gün ücretsiz.

[cheerful] İki yüz SMS kontörü de… bizden.

[warm] Omvila. Bugün başlayın.
```

Notlar:

- **7 · gelmedi:** "iki kez gelmeyenden kapora" yalnız işletme kaporayı "riskli müşterilerden" seçtiyse doğrudur (varsayılan). Ekranda "isterseniz" alt yazısı gösterilir.
- **8 · kasa:** "kart" burada salonun kendi POS'uyla aldığı ödemenin kaydıdır; OMVILA kartla ödeme almaz. Seslendirme "kartla ödeme alın" demez.
- **12 · deneme:** 200 kontör, SMS sağlayıcısı (T-03) ve kontör fiyatı kesinleşince yeniden doğrulanır.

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
4. **Sahneler:** `<ad>/video.html`, `kapora/video.html`'den kopyalanır (varlık yolları `../../../../packages/…`). Cümle başları sesten ölçülür:
   ```bash
   ffmpeg -i docs/pazarlama/reels/<ad>/ses.mp3 -af silencedetect=noise=-35dB:d=0.25 -f null - 2>&1 | grep silence_
   ```
   Başlık satırları ve geçişler bu anlara (+0,3 sn ses gecikmesi) yerleştirilir.
5. **Kayıt:** `node docs/pazarlama/reels/ortak/kaydet.mjs <ad> <süre_sn>`; klasördeki ses kendiliğinden eklenir.
6. **Kontrol:** her sahneden bir kare çıkarılıp bakılır: güvenli alan, yazı taşması, demo verisinde hata gibi duran rakam (ör. havale bildirilmişken "Salonda ödenecek").

## 5. Yayın

- **Sıklık:** haftada iki video; sıra § 2'deki gibi. Seri bitince en iyi izlenen üçü farklı açılış cümlesiyle yeniden kurulur.
- **Kapak:** sahne 1'in başlığı tam göründüğü kare (yaklaşık 2. saniye).
- **Açıklama:** iki cümle (dert ve çözüm) + "14 gün ücretsiz deneyin: omvila.com.tr". Emoji yok.
- **Etiketler:** #kuaför #berber #güzelliksalonu #spa #diyetisyen #randevu #onlinerandevu #salonyönetimi (her videoda en fazla 8).
- **Müzik:** Instagram'ın kitaplığından, seslendirmenin altında kısık.

### Açıklamalar (lansman öncesi)

Lansman öncesi videolar deneme yerine Yakında sayfasındaki "Haber al" listesine yönlendirir. Kapak olarak klasördeki `kapak.png` yüklenir.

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

## 6. Altyapıda sıradaki iş

Seri büyüdükçe kopyala-yapıştır yerine:

- Ortak stiller ve kapanış sahnesi tek dosyaya (`ortak/reels.css`, kapanış parçası).
- Sahne zamanlaması sesten otomatik: `kaydet.mjs` sessizlikleri ölçer, HTML'deki `data-cumle="3"` gibi işaretli öğelere gecikme verir.
- Ekran çekimi tek komut: hangi e2e ekranının çekileceği videonun yanındaki listeden okunur.
