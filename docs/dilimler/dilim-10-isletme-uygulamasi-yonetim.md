# Dilim 10: Salon yönetimi OMVILA İşletme'de (A8)

## Durum
Onaylandı (ürün sahibi, 11 Aralık 2026; S-29…S-32). Parça 1 tasarımı hazır (11 Aralık 2026); Parça 1 uygulandı: kayıt ve Menü sekmesi, kurulum kartı, Menü bölümleri, İşletme bilgileri, Çalışma saatleri ve özel günler, Hizmetler (liste, boş hâl, hazır liste, kategori, hizmet ekle ve düzenle), Personel (liste, boş hâl, Personel ekle, hizmete özel ayar, prim, detay, izinler, kişinin saatleri ve hizmetleri, rol, unvan, pasifleştirme), Randevu kuralları, Kapora ve IBAN ve Rezervasyon sayfası (bağlantı, paylaş, kopyala, görünüm, müşteriye not, galeri, QR kartı, hikâye görseli). Parça 2 tasarımı hazır (12 Aralık 2026; panelin aynı akışlarından uyarlandı, yeni ürün kararı yok; panelin "Müşteri paketleri" sekmesi uygulamada müşteri kartının Paketler sekmesindedir). Parça 2 uygulandı (12 Aralık 2026): Kaporasız onayla, Salon iade etti (Kapora kartı ve Geçmiş), Tamamla ve ödeme al'da sadakat hediyesi ve hediye çeki, Kasa ve gün kapatma, Paketler (oluştur, düzenle, sat), Hediye çekleri (liste, sat), Bekleme listesi (liste, ekle, saat öner, teklifi geri al), Değerlendirmeler ve yanıt, Müşteriler › Tekrar zamanı, müşteri kartı (sadakat kartı ve düzeltme; Randevular, Paketler, Ödemeler, Değerlendirmeler sekmeleri; seans geri ver, devret; şablondan SMS). Parça 3 tasarımı hazır (12 Aralık 2026; panelin aynı sayfalarından uyarlandı). Parça 3 uygulandı (12 Aralık 2026, #468); uçtan uca akış ve tasarım karşılaştırması [dilim-10-tasarim-karsilastirma.md](dilim-10-tasarim-karsilastirma.md) (#471). Ürün sahibi demosu yapıldı (28 Aralık 2026'da bildirildi); dilim tamamlandı. Uygulamaya özgü kararlar: Menü'ye Personel yetkileri (Kurulum), Müşteri bildirimleri ve Salon paneli (Hesap) satırları eklendi; mesaj şablonları uygulamada yalnız listelenir, düzenleme panelde kalır; rol izin tablosu uygulamada yok (S-31), Personel yetkileri ekranı panele yönlendirir. Kod tasarımdan önce başlamaz ([tasarim-akisi.md](../standartlar/tasarim-akisi.md)).

## Amaç
Bilgisayarı olmayan bir salon OMVILA'yı yalnız telefonla kurabilir ve yönetebilir. Bugün OMVILA İşletme günü yürütür (randevu, onay, kapora, ödeme, sıra, müşteri). Salonu kurmak (kayıt, saatler, hizmetler, personel, IBAN) ve yönetmek (kasa, paket, rapor, abonelik) yalnız salon panelindedir. Panelin en dar kırılımı da tablettir (899 px). Bilgisayarı olmayan salon bu yüzden hesap bile açamıyor. Bu dilim, panelde yapılan işlerin sık kullanılanlarını uygulamaya taşır.

## Yaklaşım (S-29)
- **Ekranlar Flutter'da yerel olarak yapılır.** Salon paneli telefona uyarlanmaz; uygulamada paneli gösteren WebView yoktur. Gerekçe: uygulama zaten aynı `/api/v1/manage` uçlarını ve `session.permissions` izinlerini kullanıyor. Push, oturum, kamera, galeri, paylaşma ve tema uygulamada hazır. WebView'da ikinci giriş, ayrı görünüm ve geri tuşu sorunları çıkar.
- **Yeni uç yok.** Bu dilimdeki ekranların uçları sözleşmede var (aşağıda). Uygulamaya özgü bir ihtiyaç çıkarsa önce sözleşmeye eklenir.
- **Panel yerinde kalır.** Panel ve uygulama aynı veriyi gösterir; biri ötekinin yerini almaz. Kurallar (yetki, doğrulama, süre, plan sınırı) backend'dedir ve iki istemcide aynıdır.
- **Görünüm uygulamanın tasarım sistemidir** ([mobil](../../design/tasarim-sistemleri/mobil/README.md)). Panel ekranları birebir küçültülmez: tablolar listeye, yan paneller tam ekran sayfaya veya alt sayfaya, çok sütunlu formlar adım adım akışa dönüşür.

## Gezinme (S-30)
Beş sekme (Bugün, Takvim, Müşteriler, Bildirimler, Profil) kalır. **Profil sekmesi "Menü" olur:** üstte kişi başlığı (Profilim'i açar) ve primim kartı yine durur, altında izinle görünen bölümler gelir:
- **İşletme:** Kasa, Paketler, Hediye çekleri, Bekleme listesi, Değerlendirmeler, Raporlar.
- **Kurulum:** Hizmetler, Personel, Çalışma saatleri, Rezervasyon sayfası, Kapora ve IBAN, Randevu kuralları, Sadakat kartı.
- **Hesap:** Abonelik ve fatura, SMS ve kontör, Bildirimler, Ayarlar (tema, logo).

Satırların görünürlüğü [roller-yetkiler.md § Menü görünürlüğü](../alan/roller-yetkiler.md) tablosuna uyar. Personel rolü yalnız kendisine açık satırları görür. Sekme adı ve bölüm düzeni tasarımda kesinleşir.

## Kapsam

İş üç parçadır. Her parça ayrı ayrı tasarlanır, uygulanır ve gösterilir. Sıra, salonun telefonla ilk günden çalışabilmesine göredir.

### Parça 1: Kayıt ve kurulum (canlıya çıkış için gerekli)
- **Kayıt:** girişte `SignupRequired` dönen numaraya "Bu numarayla kayıtlı bir işletme hesabı yok" yerine "İşletmenizi oluşturun" akışı açılır: Adınız soyadınız, İşletme adı, Ne tür bir işletme?, kullanım koşulları ve aydınlatma metni onayı (Dilim 1, T-130 ile aynı alanlar ve sıra) → `manageSignup`. Personel ekranı ("İşletme sahibiniz sizi eklemeli") personel olarak eklenmesi beklenen kişi için ayrı bir seçenek olarak kalır.
- **Kurulum listesi:** `Brand(Onboarding)` iken Bugün'ün üstünde kurulum kartı: çalışma saatleri, hizmetler, personel ("tek başıma çalışıyorum"), rezervasyon bağlantısını paylaşma. Adımlar `manageGetOnboarding` ve `manageRecordOnboardingEvent` ile, tamamlanma kuralları Dilim 1'deki gibidir.
- **İşletme bilgileri:** ad, tür, iletişim, adres (`manageGetBrand`, `manageUpdateBrand`, `manageUpdateBranch`). Logo zaten var.
- **Çalışma saatleri ve özel günler:** haftalık aralıklar (gece yarısını aşan aralık dahil, T-163), kapalı gün ve tatil (`manageGetBranchWorkingHours`, `manageSetBranchWorkingHours`, `manageListBranchOverrides`, `manageCreateBranchOverride`, `manageDeleteBranchOverride`).
- **Hizmetler:** liste, ekle ve düzenle (aşamalı hizmet, kapora modu), kategori, hazır şablonlardan ekleme, şube fiyatı (`manage-catalog/*`, `manageListServiceTemplates`, `manageCreateServicesFromTemplates`, `manageSetBranchServicePrice`).
- **Personel:** liste, ekle (ad, telefon, rol, fotoğraf), verdiği hizmetler, çalışma saatleri ("İşletme saatleriyle aynı"), izin ekleme ve silme (`manage-staff/*`, `manageSetStaffServices`, `manageSetStaffWorkingHours`, `manageCreateTimeOff`, `manageDeleteTimeOff`, `manageUpdateUser`). Plan sınırı backend'den gelen hatayla gösterilir.
- **Rezervasyon sayfası:** bağlantı ve QR'ı paylaşma (`share_plus`), hikâye görseli, online randevu açık/kapalı, onay modu, galeri (telefonun galerisinden; mevcut kırpma ekranı 4:3 çerçeveyle, GaleriKirp; dokununca sola/sağa taşı ve kaldır, basılı tutup sürükleyerek sırala; en çok 10 fotoğraf, GalleryMaxPhotos) (`manageGetBookingPageSettings`, `manageUpdateBookingPageSettings`, `manageAddBrandGalleryPhoto`, `manageDeleteBrandGalleryPhoto`, `manageReorderBrandGallery`).
- **Kapora ve IBAN, randevu kuralları:** `manageGetBankAccount`, `manageUpdateBankAccount`, `manageGetBrandSettings`, `manageUpdateBrandSettings`. IBAN tam hâli yalnız düzenlerken ve `settings.payment` izniyle gösterilir.

### Parça 2: Günlük para ve müşteri işleri
- **Kapora:** onay alt sayfasına "Kaporasız onayla" (`manageApproveAppointment`, `waiveDeposit = true`), randevu detayına "Salon iade etti" (`manageMarkDepositRefunded`). Bugün yalnız "Kapora geldi" ve "Hatırlat" var.
- **Tamamla ve ödeme al:** sadakat hediyesi (Dilim 8) ve hediye çeki (Dilim 9) yöntemleri. Nakit, Kart, Havale ve Paketten zaten var.
- **Kasa ve gün kapatma:** günün tahsilatları, yöntem kartları, beklenen nakit, "Günü kapat" (`manageGetCashDay`, `manageCloseCashDay`).
- **Paketler:** paket tanımı oluşturma ve düzenleme, müşteriye paket satma, seansı geri verme, devretme, iade (`manageListPackages`, `manageCreatePackage`, `manageUpdatePackage`, `manageSellPackage`, `manageRestorePackageSession`, `manageTransferCustomerPackage`, `manageRefundCustomerPackage`, `manageListAllCustomerPackages`).
- **Hediye çekleri:** satma, listeleme, iptal (Dilim 9 uçları; o dilim bitmeden bu satır başlamaz).
- **Müşteri kartı sekmeleri:** Ödemeler, Paketler, Değerlendirmeler, sadakat kartı ve düzeltme; müşteriye SMS (`manageListCustomerPayments`, `manageListCustomerReviews`, `manageGetCustomerLoyaltyCard`, `manageAdjustCustomerLoyaltyCard`, `manageGetCustomerSmsOptions`, `manageSendCustomerSms`).
- **Müşteriler › Tekrar zamanı:** liste ve "Arandı" (Dilim 7, `manageListRebookDueCustomers`, `manageMarkCustomerCalled`). Uygulamada "Ara" düğmesi doğrudan çalıştığı için en çok bu ekran telefona yakışır.
- **Bekleme listesi:** liste, ekleme, teklif ve teklifi geri çekme (`manageListWaitlist`, `manageAddToWaitlist`, `manageOfferSlot`, `manageWithdrawWaitlistOffer`).
- **Değerlendirmeler:** liste ve yanıt (`manageListReviews`, `manageReplyReview`).

### Parça 3: İşletme sahibinin işleri
- **Genel bakış:** `report.view` izni olan kişide Bugün'e sahip özeti (günün tahsilatı, doluluk, Dikkat isteyenler) (`manageGetOverview`). Bugün'ün bento düzeni korunur; ayrı sekme açılmaz.
- **Raporlar ve prim:** dönem seçimi, hak edilen gelir ve tahsilat, gelmedi oranı, online payı, personel primi (`manageGetReportOverview`, `manageGetCommissionReport`). Grafikler telefon genişliğine göre sadeleşir.
- **Abonelik ve fatura:** plan, durum, faturalar (PDF paylaşma) (`manageGetSubscription`, `manageListInvoices`, `manageGetInvoicePdf`). Tutarlar S-14'e kadar boştur. Uygulamada havale bilgisi ve "Havaleyi bildir" yoktur; ekranda bağlantısız "Kontör ve abonelik salon panelinden yönetilir." yazar (mağaza R2, 17 Aralık 2026; [KARAR-GUNLUGU](../urun/KARAR-GUNLUGU.md)).
- **SMS ve kontör:** kalan kontör, SMS gönderen adı başvurusu, marka bildirim ayarları (`manageGetSmsOverview`, `manageRequestSmsSender`, `manageGetNotificationSettings`, `manageUpdateNotificationSettings`). Kontör alma uygulamada yoktur, salon panelindedir (mağaza R2).
- **Sadakat kartı ve personele ek yetkiler:** `manageGetLoyaltyProgram`, `manageUpdateLoyaltyProgram`, `manageGetStaffPermissionSettings`, `manageUpdateStaffPermissionSettings`.

### Şubeler (#492; 19 Aralık 2026)
- **Şube seçici:** birden çok şubeye erişen kullanıcıda Bugün başlığındaki şube adı dokunulabilir; alt sayfada erişilen şubeler listelenir (`SubeSec`). Seçim cihazda hatırlanır; şubeye bağlı bütün ekranlar seçili şubeyi gösterir. Tek şubede ve şube yöneticisinde seçici yoktur. Seçili şube oturumdaki şubeler arasında değilse ilk şubeye dönülür.
- **Şube ekle** (`settings.manage`): şube seçimi alt sayfasından ve İşletme bilgileri'nden (`SubeEkle`). Ad, adres, ilçe, il, telefon; çalışma saatleri ve şube fiyatları seçili şubeden kopyalanır veya sonra girilir (`manageCreateBranch`). Plan sınırında (403 `planLimit`) uyarı şeridi çıkar, buton pasifleşir (`SubeEkleSinir`); abonelik uygulamada değiştirilmez (mağaza R2). Eklenen şube seçili olur.

### Kapsam dışı (webde kalır; S-31)
CSV içe ve dışa aktarma, müşteri birleştirme, KVKK silme talebi, veri dışa aktarma ve saklama süresi, Google Takvim bağlantısı, rol matrisinin görüntülenmesi. (İkinci şube ekleme 19 Aralık 2026'da kapsama alındı; yukarıda "Şubeler (#492)".) Bunlar seyrek yapılır ve büyük ekran ister. Uygulamada ilgili yerde "Bu işlem salon panelinden yapılır" notu ve panel bağlantısı gösterilir. Panel bu sayfalarda telefon tarayıcısında okunur ve kullanılabilir olmalıdır (en az 375 px). Bu, panelin geri kalanını telefona uyarlamak anlamına gelmez.

Ödeme alınmaz (kural 1): kasa, paket ve hediye çeki ekranları yalnız kayıt tutar. Abonelikte kart akışı T-06'ya bağlıdır ve bu dilime girmez. Uygulamada kontör ve abonelik satın alınmaz, havale bildirilmez; bunlar yalnız salon panelinden yapılır (mağaza R2: Apple 3.1.1, Play ödeme politikası).

## Ekranlar
Tasarlanacak (`design/ekranlar/isletme-uygulamasi/`, açık + koyu). Adlar taslaktır, tuvalde kesinleşir:
- **Parça 1 (tasarlandı):** Giris (Kayıt bağlantısı eklendi), Kayit, GirisKod (kayıtta kod adımı olarak da kullanılır), MainKurulum (Bugün'deki kurulum kartı), IsletmeBilgileri, CalismaSaatleri, CalismaSaatleriAralik (aralık menüsü), OzelGunEkle, OzelGunEkleOzelSaat, Hizmetler, HizmetlerBos, HizmetSablon, HizmetEkle, HizmetEkleAsama, HizmetEkleKapora (menüler), AsamaEkle, KategoriEkle, Personel, PersonelBos, PersonelEkle, PersonelDetay, IzinEkle, IzinEkleSaatli ve Personel alt ekranları (PersonelHizmetAyar, PersonelPrim, PersonelSaatleri, PersonelHizmetler, PersonelRol, PersonelUnvan, PersonelPasif), RezervasyonSayfasi (galeri bu ekranda), RezervasyonGaleriFoto (fotoğraf alt sayfası), GaleriKirp (4:3 kırpma), KaporaIban, RandevuKurallari, Profil (Menü sekmesi). Sekme çubuğundaki Profil sekmesi Menü oldu (ikon `menu`); Bugün, Takvim, Müşteriler ve Bildirimler görüntüleri buna göre güncellendi.
- **Parça 2 (tasarlandı):** KaporaOnay (Kaporasız onayla), RandevuDetay (Salon iade etti), OdemeAl (sadakat, hediye çeki), Kasa, KasaBos, GunKapat, Paketler, PaketlerBos, PaketOlustur, PaketSat, PaketSeansGeriVer, PaketDevret, HediyeCekleri, HediyeCekiSat, MusteriKarti (sekmeler), MusteriSms, MusterilerTekrar, Bekleme, BeklemeBos, Degerlendirmeler, DegerlendirmeYanit.
- **Parça 3 (tasarlandı):** MainSahip (Bugün'de sahip özeti), Raporlar, RaporlarBos, Abonelik, Kontor, GonderenAdi (gönderen adı başvurusu), BildirimAyarlariMarka (Menü'de "Müşteri bildirimleri"), Sadakat, PersonelYetkileri, PanelGerekli (webde kalan işler alt sayfası; Menü › Salon paneli). Profil (Menü) görüntüsü yeni satırlarla güncellendi. HavaleBildir, KontorAl ve KontorAlHavale mağaza R2 kararıyla (17 Aralık 2026) kaldırıldı; Abonelik, Kontor, MainSaltOkunur ve Profil buna göre güncellendi.

## Kabul kriterleri
1. **Telefonla kayıt:** Given kayıtlı olmayan `0532 418 77 05`, When uygulamada "İşletmenizi oluşturun" ile "Defne Kaya", "Kuaför Defne", "Kuaför" girilip kod doğrulanır, Then uygulama Bugün'ü kurulum kartıyla açar ve panelde de aynı marka görünür. Personel olarak eklenmesi beklenen kişi kayıt akışına düşmez, kendi seçeneğini görür.
2. **Telefonla kurulum:** Given yeni kayıtlı marka, When yalnız uygulamayla çalışma saatleri, bir hizmet, bir personel (veya "tek başıma çalışıyorum") ve IBAN girilir, Then `manageGetOnboarding` bütün adımları tamamlanmış döner. Rezervasyon bağlantısı paylaşılır ve müşteri o bağlantıdan randevu alabilir.
3. **Aynı kurallar:** örtüşen saat aralığı, aşama toplamıyla uyuşmayan hizmet süresi, IBAN'sız "Her zaman kapora", plan sınırını aşan personel uygulamada da backend'in hata kodu ve paneldeki Türkçe metinle reddedilir. İstemcide ayrı bir kural yazılmaz.
4. **Yetki:** Given Personel rolü, Then Menü'de yalnız kendi satırları (Primim, Profilim, Ayarlar ve markanın açtığı ek yetkiler) görünür; Kurulum ve Hesap bölümleri görünmez. Gizli bir ekrana derin bağlantıyla gidilirse ekran açılmaz ve uç 403 döner. Şube yöneticisi yalnız kendi şubesini görür.
5. **Kapora:** Given kapora bekleyen talep, When işletme sahibi "Kaporasız onayla" der, Then randevu Onaylandı olur ve kapora istenmez. Kapora geldikten sonra iptal edilen randevuda "Salon iade etti" tahsilatı iade olarak işaretler; Kasa'da beklenen nakit buna göre düşer.
6. **Kasa:** Given gün içinde nakit, kart ve havale tahsilatları, When Kasa açılır, Then yöntem kartları ve beklenen nakit panelle aynı tutarları gösterir. "Günü kapat" sayılan nakdi kaydeder. Kapanmış gün yeniden kapatılmaz.
7. **Paket:** paket satma, seans geri verme ve devretme uygulamada yapılır. Sonuç müşteri kartının Paketler sekmesinde ve panelde aynıdır.
8. **Eşitlik:** bu dilimde uygulamaya giren her işlem için panelde yapılan değişiklik uygulamada, uygulamada yapılan değişiklik panelde yenilemeden sonra görünür (aynı uç, aynı ETag kuralları).
9. **Webde kalan işler:** "Müşteri birleştir" ve CSV içe aktarma uygulamada yoktur. İlgili yerde "Bu işlem salon panelinden yapılır" notu ve bağlantısı görünür. Bağlantının açtığı panel sayfası 375 px genişlikte kullanılabilir.
10. **Görsel:** her yeni ekranın açık, koyu ve 1.3× yazı boyutunda golden testi vardır. Tasarımla yan yana karşılaştırma kaydı (`dilim-10-tasarim-karsilastirma.md`) tutulur. Boş, yükleniyor ve hata hâlleri tasarlanmıştır.
11. **Uçtan uca:** Flutter `integration_test` Prism'e karşı kayıt → kurulum → ilk randevu → tamamla ve ödeme al → Kasa akışını yürütür.

## İş planı
1. Bu belge, yol haritası A8, açık sorular S-29…S-32 → ürün sahibi onayı.
2. ✅ Tasarım, Parça 1: işletme uygulaması tuvali ve `design/ekranlar/isletme-uygulamasi/` (açık + koyu), envanter, `mobile/isletme/AGENTS.md` ekran listesi.
3. Uygulama, Parça 1: kayıt ve kurulum kartı (1, 2) → İşletme bilgileri, saatler, özel günler → Hizmetler → Personel → Rezervasyon sayfası, Kapora ve IBAN, Randevu kuralları (3, 4). Her biri ayrı PR (< 400 satır üretim kodu).
4. Tasarım ve uygulama, Parça 2 (5–8).
5. Tasarım ve uygulama, Parça 3, panelde webde kalan sayfaların 375 px kontrolü (9). 375 px: ✅ panelin telefon kırılımı (599 px ve altı: kenar menü çekmecede, üst bar eylemleri alt satırda, tablolar kutusunda kayar; `design/ekranlar/salon-paneli/Telefon*`). Denetim `web/salon-panel/e2e/telefon.e2e.ts`: Müşteriler (CSV), müşteri kartı (birleştir, KVKK silme), KVKK ve veri, Roller, Şubeler (şube ekle), Personel (Google Takvim; bağlantı Personel'deki kendi kaydınızdadır, Profil'de değil).
6. ✅ Karşılaştırma kaydı ([dilim-10-tasarim-karsilastirma.md](dilim-10-tasarim-karsilastirma.md)) ve uçtan uca test (10, 11).
