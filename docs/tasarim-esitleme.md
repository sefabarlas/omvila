# Tasarım eşitlemesi (Aralık 2026)

Dilim 1–6 hızlı geliştirildiği için uygulamalar tasarımdan ayrıldı. Bu kayıt farkları listeler ve her farkı **bilinçli** (tasarım güncellenir), **hata** (kod düzeltilir) veya **belirsiz** (ürün sahibi karar verir) diye sınıflar. Yöntem ve sonrası için kural: [standartlar/tasarim-akisi.md](standartlar/tasarim-akisi.md).

## Yöntem

- Güncel görüntüler `main` 386e2e5 üzerinde alındı: dört web paketinin e2e'si (Prism'e karşı, saat sabit; salon 196, platform 42, rezervasyon 90, tanıtım 19 test geçti) ve iki Flutter uygulamasının ekran golden'ları gerçek yazı tipiyle (`OMVILA_PLATFORM_GOLDENS=1 fvm flutter test --update-goldens`; çıktı depo dışı).
- Her tasarım ekranı aynı adlı güncel görüntüyle yan yana gözle karşılaştırıldı (açık tema; koyu yalnız şüphede). Demo verisi farkı (ad, sayı, saat) fark sayılmadı.
- Sınıflama önerisi karşılaştırmayı yapan ajanındır; kanıt sütununda `acik-sorular.md` maddesi veya dilim karşılaştırma belgesi yazar. **Son karar ürün sahibinindir.**
- Belirsiz satırların hepsine ürün sahibi 1 Aralık 2026'da karar verdi. Öneri sütununda **karar: tasarıma dön** (kod düzeltilir), **karar: uygulama kalır** (tasarım güncellenir) veya **karar: yeni çözüm** (ikisi de değişir) yazar; gerekçe sütununda kararın kendisi var.

## Özet

| Yüzey | Eşlenen ekran | Bilinçli | Hata | Belirsiz | Ayrıntı |
|---|---|---|---|---|---|
| Salon paneli | 50 / 65 | 108 | 20 | 31 | [1](tasarim-esitleme/salon-paneli-1.md), [2](tasarim-esitleme/salon-paneli-2.md) |
| Platform paneli | 9 / 9 | 35 | 2 | 16 | [platform-paneli.md](tasarim-esitleme/platform-paneli.md) |
| Rezervasyon sayfası | 17 / 18 | 36 | 6 | 16 | [rezervasyon-ve-tanitim.md](tasarim-esitleme/rezervasyon-ve-tanitim.md) |
| Tanıtım sitesi | 4 / 4 | 12 | 1 | 3 | [rezervasyon-ve-tanitim.md](tasarim-esitleme/rezervasyon-ve-tanitim.md) |
| İşletme uygulaması | 28 / 28 | 28 | 30 | 12 | [isletme-uygulamasi.md](tasarim-esitleme/isletme-uygulamasi.md) |
| Müşteri uygulaması | 38 / 38 | 25 | 13 | 9 | [musteri-uygulamasi.md](tasarim-esitleme/musteri-uygulamasi.md) |
| **Toplam** | | **244** | **72** | **87** | |

### Belirsizler için kararlar

| Yüzey | Tasarıma dön | Uygulama kalır | Yeni çözüm |
|---|---|---|---|
| Salon paneli | 21 | 7 | 3 |
| Platform paneli | 12 | 1 | 3 |
| Rezervasyon ve tanıtım | 15 | 3 | 1 |
| İşletme uygulaması | 4 | 6 | 2 |
| Müşteri uygulaması | 5 | 3 | 1 |
| **Toplam** | **57** | **20** | **10** |

Ajan raporlarındaki belirsiz sayıları (toplam 88) bir satırı çift saymıştı; satır satır 87.

**Önce sözleşme veya tasarım sistemi gerektiren kararlar** (ayrı işler):

- **Başlık ölçüsü:** ekran tasarımı esas. Başlık tokenları ekranlara göre büyür, boş durum başlıkları web ve mobilde ExtraBold olur. Bu `design/tasarim-sistemleri/` ve `packages/design-tokens/` değişikliğidir; ayrı PR, ürün sahibi onayıyla. **Düzeltildi (2 Ara 2026):** `packages/design-tokens` mobil ölçeğinde `baslik-1` 28/34/800, yeni `alt-sayfa-basligi` 24/30/800 ve `bos-durum-basligi` 22/28/800; `design/tasarim-sistemleri/mobil` kopyasını ürün sahibi günceller.
- **İşletme uygulaması Bugün boş hâli:** bugünün çalışma saati sözleşmeye eklenir.
- **Müşteri uygulaması personel adımı:** "son randevunuz onunla" için son personel bilgisi sözleşmeye eklenir.
- **Salon paneli müşteri kartı:** "Paket sat" yanına "SMS gönder" eklenir. Elle SMS ucu yok; kontör ve salt okunur abonelik denetimiyle birlikte sözleşmeye eklenir.
- **Google Takvim kartında tam e-posta:** maske sunucuda yapılıyorsa uç değişir.

Bilinçli farkların neredeyse tamamı `acik-sorular.md`'deki bir varsayıma veya dilim karşılaştırma kaydına dayanıyor; tasarım tuvaline işlenmeye hazırdır. Hataların çoğu küçük stil farkıdır.

## Öncelikli bulgular

Eşitlemeyi beklemeden ele alınması önerilenler:

1. **Yasaklı ad tanıtım sitesi görsellerinde** (#192 ile düzeltildi) (T-133): `web/tanitim/public/ekranlar/*.webp` görüntüleri T-133'ten önce üretildi; panel takvimi ve telefon görüntülerinde yasaklı ad geçiyor. `check_forbidden_names.py` görselleri taramıyor. Görseller yeniden üretilmeli. Tasarım PNG'lerinde de aynı ad duruyor; tuval güncellenirken düzeltilir.
2. **Sağlık verisi örneği** (#192 ile düzeltildi) (ürün kuralı 4): salon paneli e2e verisinde (RandevuPanel) müşteri notu "Hassas cildim var…". Test verisi değiştirilmeli.
3. **Ekran görüntüsü kusurları**: salon panelinde yedi görüntü dar izinli oturumla, PersonelRolu saat sabitlenmeden, Personel tek kişilik hâlde, Hizmetler tutarsız Prism verisiyle çekilmiş. Bunlar düzeltilmeden o ekranlar güvenle karşılaştırılamaz ve tuvale aktarılamaz.
4. **Tasarımın kendi içindeki çelişki**: mobil ekran PNG'leri başlıkları tasarım sistemi tokenlarından (baslik-1 24/700, baslik-2 20/600) daha büyük ve kalın çiziyor; boş durum başlıklarında web'de de aynı ayrılık var. Ürün sahibi kararı: ekran tasarımı esas; tokenlar büyür (yukarıdaki ayrı iş).

## Tasarımda olmayan ekranlar

Uygulamada olup tasarımda karşılığı olmayan görüntüler. "Yeni" olanlar tuvale yeni ekran olarak eklenir; "varyant" olanlar var olan ekranın yanına konur.

| Yüzey | Yeni ekran | Varyant |
|---|---|---|
| Salon paneli | AyarlarAbonelikTanimsiz, AyarlarKaporaYok, DegerlendirmelerTumu, HavaleBildir, KontorAl, KontorAlHavale, MusteriKartiDegerlendirmeler, MusteriKartiOdemeler, MusteriKartiPaketler, PersonelGoogle, Primim, ProfilMenu, RandevuPanelHavale, RandevuPanelKapora, RandevuPanelKaporaAlindi, RandevuPanelKaporaIade | 1199/899 kırılımları (Ayarlar*, Kasa, Paketler, Raporlar, Degerlendirmeler, Tablet*); Durum* (Durumlar ekranının parçası) |
| Platform paneli | PBankaHareketleri, PMarkaDetayKontor, PMarkaDetayKontorEkle, ProfilMenu | Main1199, Main899, PMarkaDetayYonetici, POnayDetayKontrol, POnaySms |
| Rezervasyon sayfası | BeklemeKatildi, Degerlendir | HavaleBildirildi, RandevumOnayBekliyor, RandevumTalepIptal, RandevumHavale, Masaustu*, Onay*; Durum* (Durumlar'ın parçası) |
| Tanıtım sitesi | TemaMenu | — |
| Müşteri uygulaması | — | baglanti_gecersiz, main_yukleniyor, yr_basari_onay_bekliyor |

Salon paneli satırındaki sınıflama dosya adına göredir, görüntüler tek tek açılmadı; tuvale aktarılırken doğrulanır.

## Görüntüsü olmayan tasarım ekranları

Bu ekranlar e2e'de tasarımdaki adla çekilmiyor; eşitlemeden önce `ekranlar.e2e.ts`'e eklenmeleri gerekir:

- Salon paneli: Durumlar (tasarım sistemi katalog sayfası, uygulamada tek ekran karşılığı yok; desenler kendi ekranlarında görünür). Diğer 14 ekran eklendi, farkları [salon-paneli-2.md § Sonradan eklenen görüntüler](tasarim-esitleme/salon-paneli-2.md#sonradan-eklenen-görüntüler-aralık-2026).

Rezervasyon sayfasının Durumlar ekranı, desenlerin yerleştiği ekranlardaki Durum* parça görüntüleriyle (açık + koyu) karşılanır: [rezervasyon-ve-tanitim.md § Durumlar](tasarim-esitleme/rezervasyon-ve-tanitim.md#durumlar-tasarım-durumlarpng--güncel-durum-görüntüleri).

## Sonraki adımlar

1. ~~**Ürün sahibi kararı:** belirsiz satırlar ve öncelikli bulgu 4.~~ Verildi (1 Aralık 2026; öncelikli bulgu 4 → ekran tasarımı esas).
2. ~~**Görüntüleri düzelt:** öncelikli bulgu 3 ve "Görüntüsü olmayan tasarım ekranları"; e2e yeniden koşulur.~~ Yapıldı (1–2 Aralık 2026; #198, #217, #236). Salon Durumlar görüntüsü bilerek yok.
3. ~~**Hataları düzelt:** yüzey başına `fix` PR'ları (önce 1 ve 2).~~ Büyük ölçüde yapıldı (#196–#237). Kayıttaki satırlar 2 Aralık 2026'da kodla karşılaştırıldı; düzeltilenlere "Düzeltildi", kalanlara "Kalan" notu düşüldü. Kalanlar:
   - ~~Tasarım sistemleri: depodaki mobil başlık tokenları (#238), panel EmptyState ölçüleri (#243) ve panel kart başlığı (`kart-basligi` 16/22/800/-0.02em, 2 Ara kararı) Claude Design'daki tasarım sistemlerine de girilmeli; yoksa sonraki dışa aktarım geri alır.~~ Yapıldı (2 Aralık 2026): Claude Design'da Ürün Panel v13 ve Ürün Mobil v10 güncellendi.
   - Kalanlardan sonra görülen küçük farklar (2 Aralık 2026, #249'da kapandı):
     - Platform paneli kart yan boşluğu 20 → 22 px (`shared/Card.module.css`).
     - Kenarsız kart başlık satırı 20 → 16 px içeride (Main "Dikkat isteyen markalar", PMarkaDetay "Kontör hareketleri").
     - POnayDetay Dekont kutusu 62 → 72 px; dosya simgesi 40 × 48 px beyaz kutuda (tanımsız `--bosluk-10` yerine token hesabı).
     - POnayDetay seçili banka hareketi satırı beyaz değil, diğerleri gibi `--zemin-ikincil` (yalnız çerçeve marka rengi).
     - Salon paneli çalışma saatleri aralıkları tek akışta sarar (Personel'de ikinci aralık ilk satırda başlar); saat alanı 110 px, kaldır butonu küçük, Personel'de gün sütunu 92 px.
     - PersonelGoogle ve Personel e2e görüntülerinde "Verdiği hizmetler" tasarım verisiyle dolu (`e2e/services-demo.ts` `staffServicesDemo`).
     - Hizmetler tablosunda "İşlemler" başlığı görünmez, ekran okuyucu metni kalır (`hideLabel`).
   - Son küçük farklar (2 Aralık 2026, bu PR'da kapandı):
     - Personel "Verdiği hizmetler" kenarsız kartta "Hizmet / Süre / Ek ücret" başlıklı tablo; süre ayrı sütunda solda, ek ücret sağda; hücreler kart kenarından 12 px.
     - Çalışma saatlerinde tek aralıklı günde de × var; tek aralığı kaldırmak günü kapatır (Personel, AyarlarSube).
     - Main "Dikkat isteyen markalar" satırları kart kenarından 12 px (16 px idi); kenarsız kartta tablo kartın yuvarlak alt köşelerinde biter (PMarkaDetay, PPlanlar).
     - POnayBos boş kartında tanımsız `--bosluk-10` yerine `--bosluk-2` (EmptyState'in 48 px'iyle 56 px, tasarımdaki gibi).
     - Keratin özel süresi "75 dk (özel)" yerine "1 sa 15 dk (özel)" kalır: ortak süre biçimi (`docs/alan/sozluk.md` § Biçimler; rezervasyon-ve-tanitim.md BeklemeTeklif #3 kararı).
4. ~~**Tuvali güncelle**~~ Yapıldı (1 Aralık 2026): altı tuvalde bilinçli farklar, "uygulama kalır" ve "yeni çözüm" kararları işlendi; 33 yeni ekran (açık + koyu) eklendi. Fiyat ve OMVILA banka hesabı tuvallerde "Belirlenmedi" (S-14). Bildirim ve dağıtım tuvaline dokunulmadı (fark kaydı yok).
5. ~~**Görüntüleri depoya al**~~ Yapıldı: tuvallerden "All artboards (.png)" ile alınan görüntüler `design/ekranlar/`'da (324 güncellendi, 66 yeni); envanter `scripts/gen_inventory.py` ile üretildi.
6. Bu dosya kapanır; bundan sonra [tasarim-akisi.md](standartlar/tasarim-akisi.md) § 2 kuralı istisnasız uygulanır.
