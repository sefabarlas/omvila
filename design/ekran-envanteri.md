# Ekran envanteri

Her tasarım ekranının dosyası, ne olduğu, hangi dilimde yapılacağı ve hangi API işlemlerini kullandığı. Ekran görüntüleri `design/ekranlar/<yüzey>/<Ekran>.png` (açık) ve `<Ekran>Koyu.png` (koyu). Sıra, tasarımdaki akış sırasıdır.

Bir ekranı yapan ajan: açık ve koyu görüntüyü açar, ilgili tasarım sistemi README'sini ve bileşen README'lerini okur, bittiğinde kendi ekran görüntüsünü yan yana koyar. İşlem adları `contracts/openapi.yaml` veya `contracts/yol-haritasi.md` içindedir.

Bu dosya `scripts/gen_inventory.py` ile üretildi; ekran eklenince betik güncellenir.

## Rezervasyon sayfası

Proje: `web/rezervasyon` · Klasör: `design/ekranlar/rezervasyon-sayfasi/`

| Ekran | Ne | Dilim | API işlemleri | Koyu |
|---|---|---|---|---|
| [Sube](ekranlar/rezervasyon-sayfasi/Sube.png) | Şube seçimi (çok şubeli salon); salon kartında galeri şeridi (T-165) | 2 / B3 | publicGetBrand | ✓ |
| [Main](ekranlar/rezervasyon-sayfasi/Main.png) | Salon kartı (galeri şeridi, T-165) + hizmet seçimi (adım 1) | 2 / B3 | publicGetBrand, publicGetBranchCatalog | ✓ |
| [Personel](ekranlar/rezervasyon-sayfasi/Personel.png) | Personel seçimi, "Fark etmez", "İki hizmet de aynı kişiden" | 2 | publicGetBranchCatalog | ✓ |
| [Saat](ekranlar/rezervasyon-sayfasi/Saat.png) | Gün şeridi + saat ızgarası | 2 | publicSearchDays, publicSearchSlots | ✓ |
| [DoluGun](ekranlar/rezervasyon-sayfasi/DoluGun.png) | Dolu gün + bekleme listesi formu | 2 (liste: 5) | publicSearchDays, publicJoinWaitlist | ✓ |
| [Telefon](ekranlar/rezervasyon-sayfasi/Telefon.png) | Ad, telefon, not, aydınlatma ve kampanya onayı; telefonun altında kanal bilgisi ve "SMS ile al" (H-07 K3) | 2 | publicRequestOtp | ✓ |
| [Aydinlatma](ekranlar/rezervasyon-sayfasi/Aydinlatma.png) | Salonun aydınlatma metni (Telefon'daki bağlantı, yeni sekme) | 2 | publicGetPrivacyNotice | ✓ |
| [Kod](ekranlar/rezervasyon-sayfasi/Kod.png) | Doğrulama kodu | 2 | publicVerifyOtp | ✓ |
| [Onay](ekranlar/rezervasyon-sayfasi/Onay.png) | Son kontrol: özet, paketten düşme, kapora kutusu | 2 (paket 5, kapora 4) | publicListMyPackages, publicCreateAppointment | ✓ |
| [Talep](ekranlar/rezervasyon-sayfasi/Talep.png) | "Talebiniz alındı" (onaylı salon) | 3 | publicCreateAppointment | ✓ |
| [Havale](ekranlar/rezervasyon-sayfasi/Havale.png) | Kapora havale bilgileri, geri sayım, "Havaleyi yaptım" | 4 | publicReportDepositTransfer | ✓ |
| [HavaleBildirildi](ekranlar/rezervasyon-sayfasi/HavaleBildirildi.png) | Havale bildirildi, salon onayı bekleniyor | 4 | publicGetAppointmentByCode | ✓ |
| [Basari](ekranlar/rezervasyon-sayfasi/Basari.png) | "Randevunuz onaylandı" | 2 | — | ✓ |
| [Randevum](ekranlar/rezervasyon-sayfasi/Randevum.png) | SMS bağlantısından randevu (sadakat ilerlemesi C6) | 2 | publicGetAppointmentByCode | ✓ |
| [RandevumOnayBekliyor](ekranlar/rezervasyon-sayfasi/RandevumOnayBekliyor.png) | Randevum: onay bekliyor | 3 | publicGetAppointmentByCode | ✓ |
| [RandevumTalepIptal](ekranlar/rezervasyon-sayfasi/RandevumTalepIptal.png) | Randevum: talep iptal edildi | 3 | publicGetAppointmentByCode | ✓ |
| [RandevumHavale](ekranlar/rezervasyon-sayfasi/RandevumHavale.png) | Randevum: kapora bekleniyor (havale) | 4 | publicGetAppointmentByCode, publicReportDepositTransfer | ✓ |
| [Ertele](ekranlar/rezervasyon-sayfasi/Ertele.png) | Saat değiştir | 2 | publicSearchRescheduleSlots, publicRescheduleAppointment | ✓ |
| [Iptal](ekranlar/rezervasyon-sayfasi/Iptal.png) | İptal, neden zorunlu, kapora uyarısı | 2 | publicCancelAppointment | ✓ |
| [BeklemeTeklif](ekranlar/rezervasyon-sayfasi/BeklemeTeklif.png) | Bekleme teklifi, 15 dk | 5 | publicGetWaitlistOffer, publicAcceptWaitlistOffer | ✓ |
| [BeklemeDoldu](ekranlar/rezervasyon-sayfasi/BeklemeDoldu.png) | Teklif süresi doldu | 5 | publicDeclineWaitlistOffer, publicLeaveWaitlist | ✓ |
| [BeklemeKatildi](ekranlar/rezervasyon-sayfasi/BeklemeKatildi.png) | Bekleme listesine katıldınız | 5 | publicJoinWaitlist | ✓ |
| [Degerlendir](ekranlar/rezervasyon-sayfasi/Degerlendir.png) | Değerlendirme (SMS bağlantısından) | 5 | publicGetReviewInvite, publicCreateReview | ✓ |
| [Masaustu](ekranlar/rezervasyon-sayfasi/Masaustu.png) | Masaüstü iki kolon düzeni | 2 | — | ✓ |
| [Durumlar](ekranlar/rezervasyon-sayfasi/Durumlar.png) | Durum desenleri | 2–4 | — | ✓ |

## Salon paneli

Proje: `web/salon-panel` · Klasör: `design/ekranlar/salon-paneli/`

| Ekran | Ne | Dilim | API işlemleri | Koyu |
|---|---|---|---|---|
| [Giris](ekranlar/salon-paneli/Giris.png) | Panele giriş (telefon) | 1 | manageRequestOtp | ✓ |
| [GirisKod](ekranlar/salon-paneli/GirisKod.png) | Kod + 30 gün hatırla | 1 | manageVerifyOtp | ✓ |
| [HesapAskida](ekranlar/salon-paneli/HesapAskida.png) | Hesabınız askıda (sahip): OMVILA notu, dışa aktarma | 13 | manageGetSession, manageRequestDataExport | ✓ |
| [HesapAskidaPersonel](ekranlar/salon-paneli/HesapAskidaPersonel.png) | İşletme hesabı askıda (diğer roller, notsuz) | 13 | manageGetSession | ✓ |
| [Kayit](ekranlar/salon-paneli/Kayit.png) | İşletmenizi oluşturun; "Kullanım koşullarını okudum, kabul ediyorum" (bağlantı yeni sekmede) ve altında aydınlatma bilgisi (T-156) | 1 | manageRequestOtp, manageSignup | ✓ |
| [KayitKurulum](ekranlar/salon-paneli/KayitKurulum.png) | İlk randevuya 4 adım | 1 | manageGetOnboarding | ✓ |
| [GenelBakis](ekranlar/salon-paneli/GenelBakis.png) | Genel bakış (bento, gün akışı, dikkat isteyenler ve tekrar zamanı satırı, doluluk) | 3 / 6 / C1 | manageGetOverview, manageListPendingApprovals | ✓ |
| [GenelBakisBos](ekranlar/salon-paneli/GenelBakisBos.png) | İlk hafta: bağlantıyı paylaş | 1 | manageGetBookingPageSettings, manageRecordOnboardingEvent | ✓ |
| [GenelBakisGecikti](ekranlar/salon-paneli/GenelBakisGecikti.png) | Ödeme gecikti şeridi | 6 | manageGetSession | ✓ |
| [Main](ekranlar/salon-paneli/Main.png) | Takvim, gün görünümü | 2 | manageGetCalendar | ✓ |
| [HaftaTakvim](ekranlar/salon-paneli/HaftaTakvim.png) | Takvim, hafta görünümü | 2 | manageGetCalendar | ✓ |
| [TakvimBos](ekranlar/salon-paneli/TakvimBos.png) | Boş gün | 2 | manageGetCalendar | ✓ |
| [TakvimKapali](ekranlar/salon-paneli/TakvimKapali.png) | Kapalı gün + "Yalnızca bu gün için aç" | 2 | manageCreateBranchOverride | ✓ |
| [TakvimSaltOkunur](ekranlar/salon-paneli/TakvimSaltOkunur.png) | Salt okunur abonelik | 6 | manageGetSession | ✓ |
| [TakvimSurukle](ekranlar/salon-paneli/TakvimSurukle.png) | Sürükle-bırak | 2 | manageRescheduleAppointment | ✓ |
| [YeniRandevu](ekranlar/salon-paneli/YeniRandevu.png) | Yeni randevu modalı (B4: "Kapora iste") | 2 | manageSearchSlots, manageCreateAppointment, manageListCustomers | ✓ |
| [RandevuPanel](ekranlar/salon-paneli/RandevuPanel.png) | Onay bekleyen randevu yan paneli | 3 | manageGetAppointment, manageApproveAppointment, manageDeclineAppointment | ✓ |
| [RandevuPanelKapora](ekranlar/salon-paneli/RandevuPanelKapora.png) | Kapora bekleyen talep yan paneli; müşteriye ulaşılamadı uyarısı (T-177) | 4 | manageGetAppointment, manageMarkDepositReceived, manageRemindDeposit | ✓ |
| [RandevuPanelHavale](ekranlar/salon-paneli/RandevuPanelHavale.png) | Havalesi bildirilen talep yan paneli | 4 | manageGetAppointment, manageMarkDepositReceived | ✓ |
| [RandevuPanelKaporaAlindi](ekranlar/salon-paneli/RandevuPanelKaporaAlindi.png) | Kaporası alınmış randevu yan paneli | 4 | manageGetAppointment, manageMarkDepositRefunded | ✓ |
| [RandevuPanelKaporaIade](ekranlar/salon-paneli/RandevuPanelKaporaIade.png) | Kapora iade edildi | 4 | manageMarkDepositRefunded | ✓ |
| [RandevuOnayli](ekranlar/salon-paneli/RandevuOnayli.png) | Onaylı randevu yan paneli, Geldi | 2 | manageGetAppointment, manageCheckInAppointment, manageCancelAppointment | ✓ |
| [TekrarIptal](ekranlar/salon-paneli/TekrarIptal.png) | Tekrarlayan randevu iptali | 2 | manageCancelAppointment | ✓ |
| [OdemeAl](ekranlar/salon-paneli/OdemeAl.png) | Tamamla ve ödeme al | 5 | manageCompleteAppointment | ✓ |
| [OdemeAlHediye](ekranlar/salon-paneli/OdemeAlHediye.png) | Tamamla ve ödeme al: sadakat hediyesi kullan, hediye satırı 0 ₺ (yol haritası C6) | C6 | — (sözleşme dilim 8 belgesiyle) | ✓ |
| [OdemeAlHediyeCeki](ekranlar/salon-paneli/OdemeAlHediyeCeki.png) | Tamamla ve ödeme al: hediye çekiyle öde (kod, kalan bakiye, son gün; C4) | 9 (C4) | manageLookupGiftVoucher, manageCompleteAppointment | ✓ |
| [OdemeAlUrun](ekranlar/salon-paneli/OdemeAlUrun.png) | Tamamla ve ödeme al: ürün kalemi ekle, satan personel (C3) | 11 (C3) | manageCompleteAppointment | ✓ |
| [KapidaSira](ekranlar/salon-paneli/KapidaSira.png) | Kapıda sıra | 5 | manageListWalkIns, manageStartWalkIn | ✓ |
| [KapidaSiraBos](ekranlar/salon-paneli/KapidaSiraBos.png) | Kapıda sıra boş | 5 | — | ✓ |
| [Musteriler](ekranlar/salon-paneli/Musteriler.png) | Müşteri listesi | 2 | manageListCustomers | ✓ |
| [MusterilerBos](ekranlar/salon-paneli/MusterilerBos.png) | Müşteri yok | 2 | — | ✓ |
| [MusterilerAramaYok](ekranlar/salon-paneli/MusterilerAramaYok.png) | Arama sonucu yok | 2 | manageListCustomers | ✓ |
| [MusterilerTekrar](ekranlar/salon-paneli/MusterilerTekrar.png) | Tekrar zamanı gelen müşteriler, "Arandı" (yol haritası C1) | C1 | — (sözleşme C1 dilim belgesiyle) | ✓ |
| [MusterilerTekrarBos](ekranlar/salon-paneli/MusterilerTekrarBos.png) | Tekrar zamanı gelen müşteri yok | C1 | — | ✓ |
| [MusteriEkle](ekranlar/salon-paneli/MusteriEkle.png) | Müşteri ekle, aynı numara uyarısı, salonun bilgilendirme notu (H-07 K3) | 2 | manageCreateCustomer | ✓ |
| [MusteriKarti](ekranlar/salon-paneli/MusteriKarti.png) | Müşteri kartı (sadakat kartı bloğu C6; mesaj tercihi H-07 K3; son bildirim kanalı T-176) | 2 (sekmeler 5) | manageGetCustomer | ✓ |
| [SadakatDuzelt](ekranlar/salon-paneli/SadakatDuzelt.png) | Müşteri kartı: sadakat damgasını düzelt (ekle / geri al, neden zorunlu; C6) | C6 | — (sözleşme dilim 8 belgesiyle) | ✓ |
| [MusteriKartiPaketler](ekranlar/salon-paneli/MusteriKartiPaketler.png) | Müşteri kartı: Paketler sekmesi | 5 | manageListCustomerPackages | ✓ |
| [MusteriKartiOdemeler](ekranlar/salon-paneli/MusteriKartiOdemeler.png) | Müşteri kartı: Ödemeler sekmesi | 5 | manageListCustomerPayments | ✓ |
| [MusteriKartiDegerlendirmeler](ekranlar/salon-paneli/MusteriKartiDegerlendirmeler.png) | Müşteri kartı: Değerlendirmeler sekmesi | 5 | manageListCustomerReviews | ✓ |
| [MusteriBirlestir](ekranlar/salon-paneli/MusteriBirlestir.png) | Kayıtları birleştir | 5 | manageMergeCustomers | ✓ |
| [MusteriIceAktar](ekranlar/salon-paneli/MusteriIceAktar.png) | CSV içe aktar | 5 | managePreviewImport, manageCommitImport | ✓ |
| [MusteriSil](ekranlar/salon-paneli/MusteriSil.png) | KVKK silme talebi | 5 | manageRequestCustomerDeletion | ✓ |
| [MusteriSms](ekranlar/salon-paneli/MusteriSms.png) | Müşteri kartı: SMS gönder (şablondan seçmeli); SMS açılınca (T-176) | 5 (T-140) | manageGetCustomerSmsOptions, manageSendCustomerSms | ✓ |
| [MusteriSmsKontorAz](ekranlar/salon-paneli/MusteriSmsKontorAz.png) | SMS gönder: kontör az, gönder pasif; SMS açılınca (T-176) | 5 (T-140) | manageGetCustomerSmsOptions | ✓ |
| [BeklemeListesi](ekranlar/salon-paneli/BeklemeListesi.png) | Bekleme listesi | 5 | manageListWaitlist, manageOfferSlot | ✓ |
| [BeklemeListesiBos](ekranlar/salon-paneli/BeklemeListesiBos.png) | Bekleme listesi boş | 5 | — | ✓ |
| [Kasa](ekranlar/salon-paneli/Kasa.png) | Kasa ve sayım (Ürünler düğmesi C3, Hediye çekleri düğmesi C4) | 5 | manageGetCashDay, manageCloseCashDay | ✓ |
| [KasaBos](ekranlar/salon-paneli/KasaBos.png) | Kasa boş | 5 | — | ✓ |
| [KasaHediyeCeki](ekranlar/salon-paneli/KasaHediyeCeki.png) | Kasa: hediye çeki satışı ve çekle ödenen randevu (tahsilata girmez; C4) | 9 (C4) | manageGetCashDay | ✓ |
| [HediyeCekleri](ekranlar/salon-paneli/HediyeCekleri.png) | Kasa › Hediye çekleri: özet, durum süzgeci, kod arama, liste (C4) | 9 (C4) | manageListGiftVouchers | ✓ |
| [HediyeCekleriBos](ekranlar/salon-paneli/HediyeCekleriBos.png) | Hediye çeki yok | 9 (C4) | — | ✓ |
| [HediyeCekiSat](ekranlar/salon-paneli/HediyeCekiSat.png) | Hediye çeki sat: tutar, geçerlilik, müşteri (isteğe bağlı), ödeme yöntemi (C4) | 9 (C4) | manageSellGiftVoucher | ✓ |
| [HediyeCekiOlustu](ekranlar/salon-paneli/HediyeCekiOlustu.png) | Hediye çeki hazır: kod, tutar, son gün, kodu kopyala (C4) | 9 (C4) | manageSellGiftVoucher | ✓ |
| [HediyeCekiDetay](ekranlar/salon-paneli/HediyeCekiDetay.png) | Hediye çeki ayrıntısı: bakiye, satış, kullanımlar, çeki iptal et (C4) | 9 (C4) | manageGetGiftVoucher, manageCancelGiftVoucher | ✓ |
| [Urunler](ekranlar/salon-paneli/Urunler.png) | Kasa › Ürünler: özet, Azalan/Tükendi süzgeci, arama, şube stoklu liste (C3) | 11 (C3) | manageListProducts | ✓ |
| [UrunlerBos](ekranlar/salon-paneli/UrunlerBos.png) | Ürün yok | 11 (C3) | — | ✓ |
| [UrunEkle](ekranlar/salon-paneli/UrunEkle.png) | Ürün ekle: ad, marka, barkod, fiyat, prim oranı, azalma eşiği, başlangıç stoku (C3) | 11 (C3) | manageCreateProduct | ✓ |
| [UrunDetay](ekranlar/salon-paneli/UrunDetay.png) | Ürün yan paneli: stok ve eşik, fiyat, prim, barkod, son hareketler, düzenle, arşivle (C3) | 11 (C3) | manageGetProduct, manageUpdateProduct | ✓ |
| [StokHareketi](ekranlar/salon-paneli/StokHareketi.png) | Stok girişi ve stoktan düş (salonda kullanıldı, fire) (C3) | 11 (C3) | manageRecordStockMovement | ✓ |
| [StokSayimi](ekranlar/salon-paneli/StokSayimi.png) | Stok sayımı: sayılan adet, fark, sayımı kaydet (C3) | 11 (C3) | manageRecordStockCount | ✓ |
| [UrunSat](ekranlar/salon-paneli/UrunSat.png) | Ürün sat (randevusuz): müşteri isteğe bağlı, kalemler, satan personel, ödeme yöntemi (C3) | 11 (C3) | manageSellProducts | ✓ |
| [KasaUrun](ekranlar/salon-paneli/KasaUrun.png) | Kasa: ürün satışı ve iade satırları (C3) | 11 (C3) | manageGetCashDay, manageGetProductSale | ✓ |
| [UrunIade](ekranlar/salon-paneli/UrunIade.png) | Ürün iadesi: adet, neden, stoka geri ekle (C3) | 11 (C3) | manageGetProductSale, manageReturnProducts | ✓ |
| [Degerlendirmeler](ekranlar/salon-paneli/Degerlendirmeler.png) | Değerlendirmeler, yanıt | 5 | manageListReviews, manageReplyReview | ✓ |
| [DegerlendirmelerTumu](ekranlar/salon-paneli/DegerlendirmelerTumu.png) | Değerlendirmeler: tümü (yanıtlananlar dahil) | 5 | manageListReviews | ✓ |
| [DegerlendirmelerBos](ekranlar/salon-paneli/DegerlendirmelerBos.png) | Değerlendirme yok | 5 | — | ✓ |
| [Hizmetler](ekranlar/salon-paneli/Hizmetler.png) | Hizmet listesi | 1 | manageListServices, manageListServiceCategories | ✓ |
| [HizmetlerBos](ekranlar/salon-paneli/HizmetlerBos.png) | Hizmet yok, hazır liste önerisi | 1 | manageListServiceTemplates | ✓ |
| [HizmetEkle](ekranlar/salon-paneli/HizmetEkle.png) | Hizmet ekle (aşama, kapora, gelişmiş) | 1 | manageCreateService, manageUpdateService | ✓ |
| [HizmetlerPasif](ekranlar/salon-paneli/HizmetlerPasif.png) | Hizmetler: pasif hizmetler, "Etkinleştir" (B8) | 1 | manageListServices, manageUpdateService | ✓ |
| [HizmetDuzenle](ekranlar/salon-paneli/HizmetDuzenle.png) | Hizmeti düzenle: altta "Hizmeti pasifleştir" (B8) | 1 | manageGetService, manageUpdateService | ✓ |
| [HizmetPasif](ekranlar/salon-paneli/HizmetPasif.png) | Hizmet: pasifleştir onayı (B8) | 1 | manageUpdateService | ✓ |
| [HizmetPasifEngel](ekranlar/salon-paneli/HizmetPasifEngel.png) | Hizmet: pakette veya sadakat kartında kullanılıyor, pasifleştirilemez (B8) | 1 | manageUpdateService | ✓ |
| [KategoriEkle](ekranlar/salon-paneli/KategoriEkle.png) | Kategori ekle | 1 | manageCreateServiceCategory | ✓ |
| [Personel](ekranlar/salon-paneli/Personel.png) | Personel listesi + saatler + hizmetler + prim; seçili kartta fotoğraf yükle ve kaldır (T-160), Düzenle (#489); Google Takvim kartı yalnız takvim sağlayıcısı açıkken (T-181) | 1 | manageListStaff, manageGetStaff, manageUploadStaffPhoto, manageDeleteStaffPhoto | ✓ |
| [PersonelHizmetBos](ekranlar/salon-paneli/PersonelHizmetBos.png) | Personel: verdiği hizmet yok | 1 | manageSetStaffServices | ✓ |
| [PersonelBos](ekranlar/salon-paneli/PersonelBos.png) | Personel yok | 1 | — | ✓ |
| [PersonelEkle](ekranlar/salon-paneli/PersonelEkle.png) | Personel ekle (yan panel) | 1 | manageCreateStaff, manageSetStaffServices | ✓ |
| [PersonelDuzenle](ekranlar/salon-paneli/PersonelDuzenle.png) | Personeli düzenle (yan panel): ad, telefon (değişince davet), unvan, rol, renk, prim, online, pasifleştir (#489) | 1 | manageGetStaff, manageUpdateStaff | ✓ |
| [PersonelRolu](ekranlar/salon-paneli/PersonelRolu.png) | Personel rolüyle panel görünümü | 1 / 2 | manageGetSession | ✓ |
| [Primim](ekranlar/salon-paneli/Primim.png) | Primim (personel) | 6 | manageGetMyCommissionSummary | ✓ |
| [IzinEkle](ekranlar/salon-paneli/IzinEkle.png) | İzin veya tatil ekle | 1 | manageCreateTimeOff | ✓ |
| [Paketler](ekranlar/salon-paneli/Paketler.png) | Paket tanımları, süresi yaklaşanlar | 5 | — | ✓ |
| [PaketlerBos](ekranlar/salon-paneli/PaketlerBos.png) | Paket yok | 5 | — | ✓ |
| [PaketOlustur](ekranlar/salon-paneli/PaketOlustur.png) | Paket oluştur | 5 | — | ✓ |
| [PaketSat](ekranlar/salon-paneli/PaketSat.png) | Müşteriye paket sat | 5 | manageSellPackage | ✓ |
| [PaketSeansGeriVer](ekranlar/salon-paneli/PaketSeansGeriVer.png) | Gelmedi randevuda yanan seansı geri ver (müşteri kartı Paketler; T-164) | B6 | manageRestorePackageSession | ✓ |
| [PaketDevret](ekranlar/salon-paneli/PaketDevret.png) | Paketi başka müşteriye devret (müşteri kartı Paketler; T-164) | B6 | manageTransferCustomerPackage | ✓ |
| [Raporlar](ekranlar/salon-paneli/Raporlar.png) | Raporlar ve prim | 6 | manageGetReportOverview, manageGetCommissionReport | ✓ |
| [RaporlarBos](ekranlar/salon-paneli/RaporlarBos.png) | Rapor yok | 6 | — | ✓ |
| [BildirimPaneli](ekranlar/salon-paneli/BildirimPaneli.png) | Bildirim paneli | 3 | manageListInAppNotifications | ✓ |
| [Ayarlar](ekranlar/salon-paneli/Ayarlar.png) | Randevu kuralları, kapora, iptal ve gelmeme, gizlilik | 1 (kapora 4) | manageGetBrandSettings, manageUpdateBrandSettings | ✓ |
| [AyarlarIsletme](ekranlar/salon-paneli/AyarlarIsletme.png) | İşletme bilgileri; logo, galeri (T-159, T-165) | 1 / B1 / B3 | manageGetBrand, manageUpdateBrand, manageUploadBrandLogo, manageAddBrandGalleryPhoto, manageDeleteBrandGalleryPhoto, manageReorderBrandGallery | ✓ |
| [AyarlarSube](ekranlar/salon-paneli/AyarlarSube.png) | Şube bilgileri (ad, adres, ilçe, il, telefon), şube saatleri, özel günler, takvim düzeni | 1 | manageSetBranchWorkingHours, manageCreateBranchOverride, manageUpdateBranch | ✓ |
| [SubeEkle](ekranlar/salon-paneli/SubeEkle.png) | Şube ekle | 1 | manageCreateBranch | ✓ |
| [AyarlarRezervasyon](ekranlar/salon-paneli/AyarlarRezervasyon.png) | Rezervasyon sayfası; QR kartı ve hikâye görseli indirme, sitenize randevu butonu (C5) | 1 / C5 | manageGetBookingPageSettings, manageUpdateBookingPageSettings | ✓ |
| [AyarlarOdeme](ekranlar/salon-paneli/AyarlarOdeme.png) | Kapora ve IBAN | 4 | manageGetBankAccount, manageUpdateBankAccount | ✓ |
| [AyarlarSadakat](ekranlar/salon-paneli/AyarlarSadakat.png) | Sadakat kartı: kural, hedef, hediye hizmet, geçerlilik (C6) | C6 | — (sözleşme dilim 8 belgesiyle) | ✓ |
| [AyarlarKaporaYok](ekranlar/salon-paneli/AyarlarKaporaYok.png) | Randevu kuralları: IBAN yok, kapora alınamaz | 4 | manageGetBrandSettings | ✓ |
| [AyarlarBildirim](ekranlar/salon-paneli/AyarlarBildirim.png) | Bildirimler ve SMS; WhatsApp anahtarı ve kontörü (T-176, H-07 K3) | 3 | manageGetNotificationSettings, manageGetSmsOverview | ✓ |
| [AyarlarRoller](ekranlar/salon-paneli/AyarlarRoller.png) | Roller ve yetkiler (B5: "Personele ek yetkiler") | 6 | — | ✓ |
| [AyarlarKvkk](ekranlar/salon-paneli/AyarlarKvkk.png) | KVKK ve veri | 5 / 6 | — | ✓ |
| [AyarlarAbonelik](ekranlar/salon-paneli/AyarlarAbonelik.png) | Abonelik ve fatura (etkin abonelik) | 6 | manageGetSubscription, manageNotifyTransfer | ✓ |
| [AyarlarAbonelikPlanYok](ekranlar/salon-paneli/AyarlarAbonelikPlanYok.png) | Abonelik: deneme, plan seçilmedi (T-192) | 6 | manageGetSubscription | ✓ |
| [AyarlarAbonelikPlanSecili](ekranlar/salon-paneli/AyarlarAbonelikPlanSecili.png) | Abonelik: deneme, plan seçili, ilk ödemeye kadar değiştirilebilir (T-192) | 6 | manageGetSubscription, manageNotifyTransfer | ✓ |
| [PlanSec](ekranlar/salon-paneli/PlanSec.png) | Plan seç: fatura dönemi, planlar, sınır aşımı (T-192) | 6 | manageListPlans, manageSelectPlan | ✓ |
| [AyarlarAbonelikTanimsiz](ekranlar/salon-paneli/AyarlarAbonelikTanimsiz.png) | Abonelik: ödeme yöntemi tanımsız | 6 | manageGetSubscription | ✓ |
| [HavaleBildir](ekranlar/salon-paneli/HavaleBildir.png) | Abonelik havalesini bildir | 6 | manageNotifyTransfer | ✓ |
| [KontorAl](ekranlar/salon-paneli/KontorAl.png) | Kontör al: paket seç | 6 | manageListCreditPackages, managePurchaseCredits | ✓ |
| [KontorAlHavale](ekranlar/salon-paneli/KontorAlHavale.png) | Kontör al: havale bilgisi | 6 | managePurchaseCredits, manageNotifyTransfer | ✓ |
| [ProfilMenu](ekranlar/salon-paneli/ProfilMenu.png) | Profil menüsü: Profilim, tema, oturumu kapat | 6 | manageLogout | ✓ |
| [Profilim](ekranlar/salon-paneli/Profilim.png) | Profilim: kendi fotoğrafı, adı; unvan (staff.manage) (T-160) | B2 | manageGetMyProfile, manageUpdateMyProfile, manageUploadStaffPhoto | ✓ |
| [FotografKirp](ekranlar/salon-paneli/FotografKirp.png) | Fotoğrafı kırp: kare çerçeve, yuvarlak önizleme (personel kartı, Profilim; T-159) | B2 | manageUploadStaffPhoto | ✓ |
| [LogoKirp](ekranlar/salon-paneli/LogoKirp.png) | Logoyu kırp: kare çerçeve, sığdırma ve saydam dolgu (T-159) | B1 | manageUploadBrandLogo | ✓ |
| [GaleriKirp](ekranlar/salon-paneli/GaleriKirp.png) | Galeri fotoğrafını kırp: 4:3 çerçeve; arkada boş galeri (T-165) | B3 | manageAddBrandGalleryPhoto | ✓ |
| [TabletGenel](ekranlar/salon-paneli/TabletGenel.png) | Tablet: genel bakış | 1 | — | ✓ |
| [TabletTakvim](ekranlar/salon-paneli/TabletTakvim.png) | Tablet: takvim | 2 | — | ✓ |
| [TabletDikeyTakvim](ekranlar/salon-paneli/TabletDikeyTakvim.png) | Tablet dikey: takvim | 2 | — | ✓ |
| [TabletDikeyMusteriler](ekranlar/salon-paneli/TabletDikeyMusteriler.png) | Tablet dikey: müşteriler | 2 | — | ✓ |
| [TelefonMenu](ekranlar/salon-paneli/TelefonMenu.png) | Telefon: kenar menü çekmecesi (599 px ve altı) | 10 | — | ✓ |
| [TelefonMusteriler](ekranlar/salon-paneli/TelefonMusteriler.png) | Telefon: müşteriler, CSV içe ve dışa aktarma | 10 | — | ✓ |
| [TelefonMusteriKarti](ekranlar/salon-paneli/TelefonMusteriKarti.png) | Telefon: müşteri kartı, birleştir ve KVKK silme talebi | 10 | — | ✓ |
| [TelefonAyarlarSube](ekranlar/salon-paneli/TelefonAyarlarSube.png) | Telefon: ayarlar, şube bilgileri, şubeler ve saatler, şube ekle | 10 | — | ✓ |
| [TelefonPersonel](ekranlar/salon-paneli/TelefonPersonel.png) | Telefon: personel, Google Takvim bağlantısı (yalnız takvim sağlayıcısı açıkken, T-181) | 10 | — | ✓ |
| [Durumlar](ekranlar/salon-paneli/Durumlar.png) | Durum desenleri | 1–6 | — | ✓ |

## Platform paneli

Proje: `web/platform-panel` · Klasör: `design/ekranlar/platform-paneli/`

| Ekran | Ne | Dilim | API işlemleri | Koyu |
|---|---|---|---|---|
| [Main](ekranlar/platform-paneli/Main.png) | Genel bakış, aktivasyon hunisi | 6 | adminGetOverview | ✓ |
| [PMarkalar](ekranlar/platform-paneli/PMarkalar.png) | Markalar; Dikkat sütunu (Dilim 12) | 6, 12 | adminListBrands | ✓ |
| [PMarkalarDikkat](ekranlar/platform-paneli/PMarkalarDikkat.png) | Markalar: "Dikkat isteyen" süzgeci | 12 | adminListBrands | ✓ |
| [PMarkaDetay](ekranlar/platform-paneli/PMarkaDetay.png) | Marka detayı: zaman çizelgesi, son giriş, kontör hareketleri | 6, 12 | adminGetBrand, adminGrantCredits | ✓ |
| [PMarkaDetayYonetici](ekranlar/platform-paneli/PMarkaDetayYonetici.png) | Marka detayı: Yönetici rolü | 6 | adminGetBrand | ✓ |
| [PMarkaDetayAskiyaAl](ekranlar/platform-paneli/PMarkaDetayAskiyaAl.png) | Markayı askıya al penceresi: bildirim, salona not, iç neden | 13 | adminChangeBrandStatus | ✓ |
| [PMarkaDetayAskida](ekranlar/platform-paneli/PMarkaDetayAskida.png) | Marka detayı: askıdaki marka, şerit ve Marka durumu kartı | 13 | adminGetBrand | ✓ |
| [PMarkaDetayYenidenAc](ekranlar/platform-paneli/PMarkaDetayYenidenAc.png) | Markayı yeniden aç penceresi | 13 | adminChangeBrandStatus | ✓ |
| [PMarkaDetayKontor](ekranlar/platform-paneli/PMarkaDetayKontor.png) | Marka detayı: Kontör sekmesi | 6 | adminListBrandCreditTransactions | ✓ |
| [PMarkaDetayKurulum](ekranlar/platform-paneli/PMarkaDetayKurulum.png) | Marka detayı: kurulumu bitmemiş marka, Kurulum kartı ve dikkat şeridi | 12 | adminGetBrand | ✓ |
| [PMarkaDetayEtkinlik](ekranlar/platform-paneli/PMarkaDetayEtkinlik.png) | Marka detayı: Etkinlik sekmesi (son 30 günün girişleri, uygulama cihazları) | 12 | adminListBrandSessions | ✓ |
| [PMarkaDetayEtkinlikBos](ekranlar/platform-paneli/PMarkaDetayEtkinlikBos.png) | Etkinlik: son 30 günde giriş yok | 12 | adminListBrandSessions | ✓ |
| [PMarkaDetayKullanim](ekranlar/platform-paneli/PMarkaDetayKullanim.png) | Marka detayı: Kullanım sekmesi (haftalık randevu, özellikler, iletilemeyen mesajlar) | 12 | adminGetBrandUsage | ✓ |
| [PMarkaDetayKullanimBos](ekranlar/platform-paneli/PMarkaDetayKullanimBos.png) | Kullanım: henüz randevu ve iletilemeyen mesaj yok | 12 | adminGetBrandUsage | ✓ |
| [PMarkaDetayKontorEkle](ekranlar/platform-paneli/PMarkaDetayKontorEkle.png) | Kontör ekle penceresi | 6 | adminGrantCredits | ✓ |
| [POnay](ekranlar/platform-paneli/POnay.png) | Onay kuyrukları | 6 | adminListApprovalQueue | ✓ |
| [POnaySms](ekranlar/platform-paneli/POnaySms.png) | Onay kuyrukları: SMS başlığı | 6 | adminApproveSmsSender, adminRejectSmsSender | ✓ |
| [POnayKapatma](ekranlar/platform-paneli/POnayKapatma.png) | Onay kuyrukları: kapatma talebi (R1; yalnız Yönetici rolü, e-posta yoksa uyarı) | D2 | adminListApprovalQueue | ✓ |
| [POnayKapatmaBos](ekranlar/platform-paneli/POnayKapatmaBos.png) | Bekleyen kapatma talebi yok | D2 | — | ✓ |
| [POnayKapatmaOnayla](ekranlar/platform-paneli/POnayKapatmaOnayla.png) | İşletmeyi kapat penceresi ("Kapatmayı onayla") | D2 | adminCompleteBrandClosure | ✓ |
| [POnayKapatmaReddet](ekranlar/platform-paneli/POnayKapatmaReddet.png) | Kapatma talebini reddet penceresi (neden zorunlu, sahibe e-postayla gider) | D2 | adminRejectBrandClosure | ✓ |
| [POnayBos](ekranlar/platform-paneli/POnayBos.png) | Bekleyen onay yok | 6 | — | ✓ |
| [POnayDetay](ekranlar/platform-paneli/POnayDetay.png) | Havale bildirimi eşleştirme | 6 | adminGetPaymentNotice, adminMatchPaymentNotice | ✓ |
| [POnayDetayKontrol](ekranlar/platform-paneli/POnayDetayKontrol.png) | Havale eşleştirme: uyuşmayan aday (Kontrol edin) | 6 | adminMarkPaymentNoticeNotFound, adminRejectPaymentNotice | ✓ |
| [PBankaHareketleri](ekranlar/platform-paneli/PBankaHareketleri.png) | Banka hareketleri | 6 | adminListBankTransactions, adminImportBankTransactions, adminCreateBankTransaction | ✓ |
| [PAbonelikler](ekranlar/platform-paneli/PAbonelikler.png) | Abonelikler | 6 | adminListSubscriptions | ✓ |
| [PDenetim](ekranlar/platform-paneli/PDenetim.png) | Denetim kaydı | 6 | adminListAuditLog | ✓ |
| [PPlanlar](ekranlar/platform-paneli/PPlanlar.png) | Planlar ve fiyat; Kampanyalar kartı (T-188) | 6 | adminListPlans, adminListCreditPackages, adminListTrialCampaigns | ✓ |
| [PPlanlarKampanyaBos](ekranlar/platform-paneli/PPlanlarKampanyaBos.png) | Planlar ve fiyat: kampanya yok | T-188 | adminListTrialCampaigns | ✓ |
| [PKampanyaEkle](ekranlar/platform-paneli/PKampanyaEkle.png) | Kampanya ekle ve düzenle penceresi (Yönetici, Finans) | T-188 | adminCreateTrialCampaign, adminUpdateTrialCampaign | ✓ |
| [PKampanyaBitir](ekranlar/platform-paneli/PKampanyaBitir.png) | Kampanyayı bitir penceresi | T-188 | adminEndTrialCampaign | ✓ |
| [PProfilMenu](ekranlar/platform-paneli/PProfilMenu.png) | Profil menüsü: tema, oturumu kapat | 6 | adminLogout | ✓ |
| [PSurumler](ekranlar/platform-paneli/PSurumler.png) | Uygulama sürümleri: uygulama ve platform başına en düşük ve önerilen sürüm (T-183) | T-183 | adminListAppVersionPolicies | ✓ |
| [PSurumDuzenle](ekranlar/platform-paneli/PSurumDuzenle.png) | Sürüm kuralını düzenle penceresi (yalnız Yönetici; en düşük yükselirken uyarı ve mağaza onayı) | T-183 | adminUpdateAppVersionPolicy | ✓ |

## Müşteri uygulaması

Proje: `mobile/musteri` · Klasör: `design/ekranlar/musteri-uygulamasi/`

| Ekran | Ne | Dilim | API işlemleri | Koyu |
|---|---|---|---|---|
| [Acilis](ekranlar/musteri-uygulamasi/Acilis.png) | Açılış | 5 | — | ✓ |
| [Giris](ekranlar/musteri-uygulamasi/Giris.png) | Giriş (telefon); OMVILA aydınlatma metni bağlantısı | 5 | meRequestOtp | ✓ |
| [GirisKod](ekranlar/musteri-uygulamasi/GirisKod.png) | Doğrulama kodu | 5 | meVerifyOtp | ✓ |
| [BildirimIzni](ekranlar/musteri-uygulamasi/BildirimIzni.png) | Bildirim izni (önce kendi ekranımız) | 5 | meRegisterDevice | ✓ |
| [Main](ekranlar/musteri-uygulamasi/Main.png) | Randevularım (yaklaşan kart) | 5 | meListAppointments | ✓ |
| [MainBos](ekranlar/musteri-uygulamasi/MainBos.png) | İlk giriş: QR / bağlantı | 5 | meSaveBrand | ✓ |
| [MainYaklasanYok](ekranlar/musteri-uygulamasi/MainYaklasanYok.png) | "Aynısını tekrar al" | 5 | meListAppointments | ✓ |
| [MainBildirimKapali](ekranlar/musteri-uygulamasi/MainBildirimKapali.png) | Bildirim kapalı şeridi | 5 | — | ✓ |
| [MainYukleniyor](ekranlar/musteri-uygulamasi/MainYukleniyor.png) | Randevularım yükleniyor | 5 | meListAppointments | ✓ |
| [Paketler](ekranlar/musteri-uygulamasi/Paketler.png) | Paketlerim (sadakat kartı C6) | 5 | meListPackages | ✓ |
| [PaketlerBos](ekranlar/musteri-uygulamasi/PaketlerBos.png) | Paket yok | 5 | — | ✓ |
| [Profil](ekranlar/musteri-uygulamasi/Profil.png) | Profil | 5 | meGetProfile | ✓ |
| [ProfilDuzenle](ekranlar/musteri-uygulamasi/ProfilDuzenle.png) | Profil düzenle | 5 | meUpdateProfile | ✓ |
| [YRSalon](ekranlar/musteri-uygulamasi/YRSalon.png) | Randevu al: salon seç | 5 | meListBrands | ✓ |
| [YRSalonBos](ekranlar/musteri-uygulamasi/YRSalonBos.png) | Salon yok | 5 | — | ✓ |
| [YRHizmet](ekranlar/musteri-uygulamasi/YRHizmet.png) | Hizmet | 5 | publicGetBranchCatalog | ✓ |
| [YRPersonel](ekranlar/musteri-uygulamasi/YRPersonel.png) | Personel | 5 | publicGetBranchCatalog | ✓ |
| [YRSaat](ekranlar/musteri-uygulamasi/YRSaat.png) | Saat | 5 | publicSearchDays, publicSearchSlots | ✓ |
| [YROnay](ekranlar/musteri-uygulamasi/YROnay.png) | Son kontrol; bildirim kanalı satırı ve "SMS ile al" (H-07 K3), salonun aydınlatma metni bağlantısı | 5 | publicCreateAppointment, publicGetPrivacyNotice | ✓ |
| [YRHavale](ekranlar/musteri-uygulamasi/YRHavale.png) | Kapora havale | 5 (4) | meReportDepositTransfer | ✓ |
| [YRBasari](ekranlar/musteri-uygulamasi/YRBasari.png) | Başarı | 5 | — | ✓ |
| [YRBasariOnayBekliyor](ekranlar/musteri-uygulamasi/YRBasariOnayBekliyor.png) | Talep alındı, onay bekliyor | 5 | — | ✓ |
| [BeklemeKatil](ekranlar/musteri-uygulamasi/BeklemeKatil.png) | Bekleme listesine katıl; salonun aydınlatma metni bağlantısı | 5 | publicJoinWaitlist, publicGetPrivacyNotice | ✓ |
| [BeklemeTeklif](ekranlar/musteri-uygulamasi/BeklemeTeklif.png) | Teklif | 5 | publicAcceptWaitlistOffer | ✓ |
| [BeklemeDoldu](ekranlar/musteri-uygulamasi/BeklemeDoldu.png) | Teklif süresi doldu | 5 | — | ✓ |
| [RandevuDetay](ekranlar/musteri-uygulamasi/RandevuDetay.png) | Randevu detayı | 5 | meGetAppointment | ✓ |
| [RandevuErtele](ekranlar/musteri-uygulamasi/RandevuErtele.png) | Saat değiştir | 5 | meRescheduleAppointment | ✓ |
| [ErteleKapali](ekranlar/musteri-uygulamasi/ErteleKapali.png) | Saat değişikliği için geç | 5 | — | ✓ |
| [Iptal](ekranlar/musteri-uygulamasi/Iptal.png) | İptal (neden zorunlu) | 5 | meCancelAppointment | ✓ |
| [Gecmis](ekranlar/musteri-uygulamasi/Gecmis.png) | Geçmiş | 5 | meListAppointments | ✓ |
| [GecmisBos](ekranlar/musteri-uygulamasi/GecmisBos.png) | Geçmiş yok | 5 | — | ✓ |
| [Degerlendir](ekranlar/musteri-uygulamasi/Degerlendir.png) | Değerlendirme | 5 | meCreateReview | ✓ |
| [Odemelerim](ekranlar/musteri-uygulamasi/Odemelerim.png) | Ödemelerim (salt okunur) | 5 | meListPayments | ✓ |
| [OdemelerimBos](ekranlar/musteri-uygulamasi/OdemelerimBos.png) | Ödeme yok | 5 | — | ✓ |
| [Izinler](ekranlar/musteri-uygulamasi/Izinler.png) | İzinlerim: salon başına randevu mesajı kanalı (H-07 K3), kampanya izni | 5 | meListConsents, meUpdateMarketingConsent | ✓ |
| [HesapSil](ekranlar/musteri-uygulamasi/HesapSil.png) | Hesabı sil | 5 | meRequestAccountDeletion | ✓ |
| [HesapSilindi](ekranlar/musteri-uygulamasi/HesapSilindi.png) | Hesap silindi | 5 | — | ✓ |
| [ProfilTema](ekranlar/musteri-uygulamasi/ProfilTema.png) | Tema seçimi (alt sayfa; yalnız cihazda) | — | — | ✓ |
| [Bildirimler](ekranlar/musteri-uygulamasi/Bildirimler.png) | Bildirimler | 5 | meListNotifications | ✓ |
| [BildirimlerBos](ekranlar/musteri-uygulamasi/BildirimlerBos.png) | Bildirim yok | 5 | — | ✓ |
| [Durumlar](ekranlar/musteri-uygulamasi/Durumlar.png) | Durum desenleri | 5 | — | ✓ |
| [BaglantiGecersiz](ekranlar/musteri-uygulamasi/BaglantiGecersiz.png) | Salon bağlantısı geçersiz | 5 | meSaveBrand | ✓ |
| [GuncellemeZorunlu](ekranlar/musteri-uygulamasi/GuncellemeZorunlu.png) | Güncelleme gerekli (tam ekran; en düşük sürümün altı veya 426) | T-183 | publicGetAppVersionPolicy | ✓ |
| [MainGuncellemeVar](ekranlar/musteri-uygulamasi/MainGuncellemeVar.png) | Randevularım: yeni sürüm şeridi (önerilen sürümün altı) | T-183 | publicGetAppVersionPolicy | ✓ |

## İşletme uygulaması

Proje: `mobile/isletme` · Klasör: `design/ekranlar/isletme-uygulamasi/`

| Ekran | Ne | Dilim | API işlemleri | Koyu |
|---|---|---|---|---|
| [Acilis](ekranlar/isletme-uygulamasi/Acilis.png) | Açılış | 5 | — | ✓ |
| [Giris](ekranlar/isletme-uygulamasi/Giris.png) | Giriş; yeni işletme için Kayıt bağlantısı (10) | 5 / 10 | manageRequestOtp | ✓ |
| [GirisKod](ekranlar/isletme-uygulamasi/GirisKod.png) | Doğrulama kodu (kayıtta da kullanılır) | 5 / 10 | manageVerifyOtp | ✓ |
| [Kayit](ekranlar/isletme-uygulamasi/Kayit.png) | Kayıt: işletmenizi oluşturun (ad, işletme adı, tür (7), telefon, koşullar) | 10 | manageSignup | ✓ |
| [MainKurulum](ekranlar/isletme-uygulamasi/MainKurulum.png) | Bugün: ilk randevuya 4 adım kurulum kartı | 10 | manageGetOnboarding, manageRecordOnboardingEvent | ✓ |
| [BildirimIzni](ekranlar/isletme-uygulamasi/BildirimIzni.png) | Bildirim izni | 5 | manageRegisterDevice | ✓ |
| [Main](ekranlar/isletme-uygulamasi/Main.png) | Bugün; birden çok şubede başlıktaki şube adına dokununca şube seçimi (#492) | 5 | manageGetToday | ✓ |
| [SubeSec](ekranlar/isletme-uygulamasi/SubeSec.png) | Şube seç (alt sayfa): erişilen şubeler, seçili şube işaretli, "Şube ekle" (settings.manage; #492) | 10 | manageGetSession | ✓ |
| [MainBos](ekranlar/isletme-uygulamasi/MainBos.png) | Bugün randevu yok | 5 | — | ✓ |
| [MainBildirimKapali](ekranlar/isletme-uygulamasi/MainBildirimKapali.png) | Bildirim kapalı şeridi | 5 | — | ✓ |
| [MainSaltOkunur](ekranlar/isletme-uygulamasi/MainSaltOkunur.png) | Salt okunur | 6 | manageGetSession | ✓ |
| [Takvim](ekranlar/isletme-uygulamasi/Takvim.png) | Takvim | 5 | manageGetCalendar | ✓ |
| [TakvimIpucu](ekranlar/isletme-uygulamasi/TakvimIpucu.png) | Takvim: ilk giriş ipucu (kaydırarak gün geçişi; T-184) | 5 | manageGetCalendar, manageMarkHintSeen | ✓ |
| [TakvimBos](ekranlar/isletme-uygulamasi/TakvimBos.png) | Boş gün | 5 | — | ✓ |
| [TakvimKapali](ekranlar/isletme-uygulamasi/TakvimKapali.png) | Kapalı gün | 5 | — | ✓ |
| [RandevuDetay](ekranlar/isletme-uygulamasi/RandevuDetay.png) | Randevu detayı | 5 | manageGetAppointment | ✓ |
| [RandevuIslem](ekranlar/isletme-uygulamasi/RandevuIslem.png) | Randevu işlemleri alt sayfası | 5 | manageRescheduleAppointment, manageCancelAppointment | ✓ |
| [KaporaOnay](ekranlar/isletme-uygulamasi/KaporaOnay.png) | Kapora geldi mi? (Kaporasız onayla, Dilim 10); müşteriye ulaşılamadı uyarısı (T-177) | 5 (4) | manageMarkDepositReceived, manageRemindDeposit, manageApproveAppointment | ✓ |
| [KaporaOnayIpucu](ekranlar/isletme-uygulamasi/KaporaOnayIpucu.png) | Kapora geldi mi?: ilk giriş ipucu (T-184) | 5 (4) | manageMarkHintSeen | ✓ |
| [OdemeAl](ekranlar/isletme-uygulamasi/OdemeAl.png) | Tamamla ve ödeme al | 5 | manageCompleteAppointment | ✓ |
| [OdemeAlIpucu](ekranlar/isletme-uygulamasi/OdemeAlIpucu.png) | Tamamla ve ödeme al: ilk giriş ipucu (T-184) | 5 | manageMarkHintSeen | ✓ |
| [YeniRandevu](ekranlar/isletme-uygulamasi/YeniRandevu.png) | Yeni randevu (B4: "Kapora iste") | 5 | manageSearchSlots, manageCreateAppointment, manageGetBrandSettings | ✓ |
| [Sira](ekranlar/isletme-uygulamasi/Sira.png) | Kapıda sıra | 5 | manageListWalkIns | ✓ |
| [SiraIpucu](ekranlar/isletme-uygulamasi/SiraIpucu.png) | Kapıda sıra: ilk giriş ipucu (T-184) | 5 | manageListWalkIns, manageMarkHintSeen | ✓ |
| [SiraEkle](ekranlar/isletme-uygulamasi/SiraEkle.png) | Sıraya ekle | 5 | manageCreateWalkIn | ✓ |
| [SiraBos](ekranlar/isletme-uygulamasi/SiraBos.png) | Sıra boş | 5 | — | ✓ |
| [Musteriler](ekranlar/isletme-uygulamasi/Musteriler.png) | Müşteriler | 5 | manageListCustomers | ✓ |
| [MusterilerAramaYok](ekranlar/isletme-uygulamasi/MusterilerAramaYok.png) | Arama sonucu yok | 5 | — | ✓ |
| [MusterilerBos](ekranlar/isletme-uygulamasi/MusterilerBos.png) | Müşteri yok | 5 | — | ✓ |
| [MusteriKarti](ekranlar/isletme-uygulamasi/MusteriKarti.png) | Müşteri kartı (sadakat kartı, sekmeler: Dilim 10) | 5 | manageGetCustomer, manageGetCustomerLoyaltyCard | ✓ |
| [MusteriKartiYeni](ekranlar/isletme-uygulamasi/MusteriKartiYeni.png) | Yeni müşteri kartı | 5 | manageGetCustomer | ✓ |
| [Bildirimler](ekranlar/isletme-uygulamasi/Bildirimler.png) | Bildirimler | 5 | manageListInAppNotifications | ✓ |
| [BildirimlerBos](ekranlar/isletme-uygulamasi/BildirimlerBos.png) | Bildirim yok | 5 | — | ✓ |
| [Profil](ekranlar/isletme-uygulamasi/Profil.png) | Menü sekmesi: profil + primim; İşletme (Ürünler dahil), Kurulum (Personel yetkileri dahil), Hesap (Müşteri bildirimleri, Salon paneli, Hesabı sil dahil) bölümleri (S-30, R1) | 5 / 10 | manageGetSession, manageGetCommissionReport | ✓ |
| [Profilim](ekranlar/isletme-uygulamasi/Profilim.png) | Profilim: kendi fotoğrafı, adı; unvan (staff.manage) (T-160) | B2 | manageGetMyProfile, manageUpdateMyProfile, manageUploadStaffPhoto | ✓ |
| [FotografKirp](ekranlar/isletme-uygulamasi/FotografKirp.png) | Profilim: fotoğrafı kare kırpma, yuvarlak önizleme (galeriden seçince) | B2 | manageUploadStaffPhoto | ✓ |
| [Ayarlar](ekranlar/isletme-uygulamasi/Ayarlar.png) | Ayarlar: bildirim ayarlarına geçiş, işletme logosu (settings.manage, T-159), tema (yalnız cihazda), Yasal › Aydınlatma metni (PRIVACY_NOTICE_URL, dış tarayıcı; yoksa gizli; R4) | — | manageGetBrand, manageUploadBrandLogo | ✓ |
| [LogoKirp](ekranlar/isletme-uygulamasi/LogoKirp.png) | Ayarlar: logoyu kare kırpma, uzaklaştırınca saydam dolgu (galeriden seçince) | B2 | manageUploadBrandLogo | ✓ |
| [HesapSil](ekranlar/isletme-uygulamasi/HesapSil.png) | Hesabı sil (personel): silinenler ve salonda kalanlar, "Kodla onayla ve sil" (R1, Apple 5.1.1(v)) | D2 | manageRequestAccountDeletionOtp | ✓ |
| [HesapSilKod](ekranlar/isletme-uygulamasi/HesapSilKod.png) | Hesabı sil: doğrulama kodu (personelde silme, sahipte "Talebi gönder") | D2 | manageDeleteAccount, manageRequestBrandClosure | ✓ |
| [HesapSilindi](ekranlar/isletme-uygulamasi/HesapSilindi.png) | Hesabınız silindi (personel; "Kapat" girişe döner) | D2 | — | ✓ |
| [IsletmeKapat](ekranlar/isletme-uygulamasi/IsletmeKapat.png) | Hesabı sil (sahip): işletmeyi kapatma talebi, kapatılınca ne olur | D2 | manageRequestAccountDeletionOtp | ✓ |
| [IsletmeKapatTalep](ekranlar/isletme-uygulamasi/IsletmeKapatTalep.png) | Kapatma talebi alındı (bekleyen talep varken Hesabı sil bu ekranı açar) | D2 | manageGetBrandClosureRequest | ✓ |
| [HesapAskida](ekranlar/isletme-uygulamasi/HesapAskida.png) | Hesabınız askıda (sahip): OMVILA notu, dışa aktarma, Hesabı sil | 13 | manageGetSession, manageRequestDataExport | ✓ |
| [HesapAskidaPersonel](ekranlar/isletme-uygulamasi/HesapAskidaPersonel.png) | İşletme hesabı askıda (diğer roller, notsuz) | 13 | manageGetSession | ✓ |
| [BildirimAyar](ekranlar/isletme-uygulamasi/BildirimAyar.png) | Bildirim ayarları | 5 | manageGetMyNotificationPreferences | ✓ |
| [IsletmeBilgileri](ekranlar/isletme-uygulamasi/IsletmeBilgileri.png) | İşletme bilgileri: ad, tür (7), seçili şubenin adı, adresi, ilçesi, ili, telefonu; "Şube ekle" (settings.manage; #492) | 10 | manageGetBrand, manageUpdateBrand, manageGetBranch, manageUpdateBranch | ✓ |
| [SubeEkle](ekranlar/isletme-uygulamasi/SubeEkle.png) | Şube ekle: ad, adres, ilçe, il, telefon; saatleri ve fiyatları seçili şubeden kopyala veya sonra gir (#492) | 10 | manageCreateBranch | ✓ |
| [SubeEkleSinir](ekranlar/isletme-uygulamasi/SubeEkleSinir.png) | Şube ekle: plan şube sınırında (403 planLimit) uyarı şeridi, buton pasif (#492) | 10 | manageCreateBranch | ✓ |
| [CalismaSaatleri](ekranlar/isletme-uygulamasi/CalismaSaatleri.png) | Çalışma saatleri: haftalık aralıklar, gece taşması, özel günler | 10 | manageGetBranchWorkingHours, manageSetBranchWorkingHours, manageListBranchOverrides, manageDeleteBranchOverride | ✓ |
| [CalismaSaatleriAralik](ekranlar/isletme-uygulamasi/CalismaSaatleriAralik.png) | Çalışma saatleri: aralığa dokununca menü (Saati değiştir, Aralığı kaldır) | 10 | — | ✓ |
| [OzelGunEkle](ekranlar/isletme-uygulamasi/OzelGunEkle.png) | Özel gün ekle (alt sayfa): kapalı gün, tek veya çok günlü | 10 | manageCreateBranchOverride | ✓ |
| [OzelGunEkleOzelSaat](ekranlar/isletme-uygulamasi/OzelGunEkleOzelSaat.png) | Özel gün ekle: özel saat (tek tarih, açılış ve kapanış) | 10 | manageCreateBranchOverride | ✓ |
| [RezervasyonSayfasi](ekranlar/isletme-uygulamasi/RezervasyonSayfasi.png) | Rezervasyon sayfası: bağlantı, QR, paylaşım, galeri, görünüm, müşteriye not | 10 | manageGetBookingPageSettings, manageUpdateBookingPageSettings, manageAddBrandGalleryPhoto, manageReorderBrandGallery, manageDeleteBrandGalleryPhoto | ✓ |
| [KaporaIban](ekranlar/isletme-uygulamasi/KaporaIban.png) | Kapora ve IBAN: hesap bilgisi, kapora kuralları | 10 | manageGetBankAccount, manageUpdateBankAccount, manageGetBrandSettings, manageUpdateBrandSettings | ✓ |
| [RandevuKurallari](ekranlar/isletme-uygulamasi/RandevuKurallari.png) | Randevu kuralları: onay, iptal, gelmedi, ön bildirim | 10 | manageGetBrandSettings, manageUpdateBrandSettings | ✓ |
| [Hizmetler](ekranlar/isletme-uygulamasi/Hizmetler.png) | Hizmetler: kategoriye göre liste | 10 | manageListServiceCategories, manageListServices | ✓ |
| [HizmetlerBos](ekranlar/isletme-uygulamasi/HizmetlerBos.png) | Hizmet yok: şablondan veya elle ekle | 10 | — | ✓ |
| [HizmetSablon](ekranlar/isletme-uygulamasi/HizmetSablon.png) | Hazır listeden hizmet seç (işletme türüne göre) | 10 | manageListServiceTemplates, manageCreateServicesFromTemplates | ✓ |
| [HizmetEkle](ekranlar/isletme-uygulamasi/HizmetEkle.png) | Hizmet ekle/düzenle: süre, fiyat, aşamalar, kapora, personel | 10 | manageCreateService, manageUpdateService, manageSetBranchServicePrice | ✓ |
| [HizmetEkleAsama](ekranlar/isletme-uygulamasi/HizmetEkleAsama.png) | Hizmet ekle: aşamaya dokununca menü (Aşamayı düzenle, Aşamayı kaldır) | 10 | — | ✓ |
| [HizmetEkleKapora](ekranlar/isletme-uygulamasi/HizmetEkleKapora.png) | Hizmet ekle: kapora seçimi (Genel ayara uy, Her zaman iste, İsteme) | 10 | — | ✓ |
| [HizmetlerPasif](ekranlar/isletme-uygulamasi/HizmetlerPasif.png) | Hizmetler: pasif hizmetler, "Etkinleştir" (B8) | 10 | manageListServices, manageUpdateService | ✓ |
| [HizmetDuzenle](ekranlar/isletme-uygulamasi/HizmetDuzenle.png) | Hizmeti düzenle: altta "Hizmeti pasifleştir" (B8) | 10 | manageGetService, manageUpdateService, manageSetBranchServicePrice | ✓ |
| [HizmetPasif](ekranlar/isletme-uygulamasi/HizmetPasif.png) | Hizmet: pasifleştir onayı (B8) | 10 | manageUpdateService | ✓ |
| [HizmetPasifEngel](ekranlar/isletme-uygulamasi/HizmetPasifEngel.png) | Hizmet: pakette veya sadakat kartında kullanılıyor, pasifleştirilemez (B8) | 10 | manageUpdateService | ✓ |
| [AsamaEkle](ekranlar/isletme-uygulamasi/AsamaEkle.png) | Aşama ekle (alt sayfa): ad, süre, personel boşta | 10 | — | ✓ |
| [KategoriEkle](ekranlar/isletme-uygulamasi/KategoriEkle.png) | Kategori ekle (alt sayfa) | 10 | manageCreateServiceCategory, manageUpdateServiceCategory | ✓ |
| [Personel](ekranlar/isletme-uygulamasi/Personel.png) | Personel listesi | 10 | manageListStaff | ✓ |
| [PersonelBos](ekranlar/isletme-uygulamasi/PersonelBos.png) | Personel yok: ilk personeli ekle | 10 | — | ✓ |
| [PersonelEkle](ekranlar/isletme-uygulamasi/PersonelEkle.png) | Personel ekle: telefon, rol, renk, hizmetler, çalışma, prim | 10 | manageCreateStaff, manageSetStaffServices | ✓ |
| [PersonelDetay](ekranlar/isletme-uygulamasi/PersonelDetay.png) | Personel detayı: hizmetler, saatler, izinler, kişi bilgileri, prim, rol, unvan | 10 | manageGetStaff, manageUpdateStaff, manageSetStaffWorkingHours, manageListTimeOff, manageDeleteTimeOff | ✓ |
| [IzinEkle](ekranlar/isletme-uygulamasi/IzinEkle.png) | İzin ekle (alt sayfa) | 10 | manageCreateTimeOff | ✓ |
| [IzinEkleSaatli](ekranlar/isletme-uygulamasi/IzinEkleSaatli.png) | İzin ekle: saatli (tek tarih, başlangıç ve bitiş saati) | 10 | manageCreateTimeOff | ✓ |
| [PersonelHizmetAyar](ekranlar/isletme-uygulamasi/PersonelHizmetAyar.png) | Personel: hizmete özel süre ve ek ücret (alt sayfa) | 10 | manageSetStaffServices | ✓ |
| [PersonelPrim](ekranlar/isletme-uygulamasi/PersonelPrim.png) | Personel: hizmet ve satış primi (alt sayfa) | 10 | manageUpdateStaff | ✓ |
| [PersonelSaatleri](ekranlar/isletme-uygulamasi/PersonelSaatleri.png) | Personel: kişinin haftalık saatleri, işletme saatlerini kopyala | 10 | manageSetStaffWorkingHours | ✓ |
| [PersonelHizmetler](ekranlar/isletme-uygulamasi/PersonelHizmetler.png) | Personel: verdiği hizmetler | 10 | manageSetStaffServices | ✓ |
| [PersonelRol](ekranlar/isletme-uygulamasi/PersonelRol.png) | Personel: rol seçimi (alt sayfa) | 10 | manageUpdateStaff | ✓ |
| [PersonelUnvan](ekranlar/isletme-uygulamasi/PersonelUnvan.png) | Personel: unvan (alt sayfa) | 10 | manageUpdateStaff | ✓ |
| [PersonelBilgi](ekranlar/isletme-uygulamasi/PersonelBilgi.png) | Personel: kişi bilgileri (alt sayfa): ad, telefon (değişince davet), takvim rengi (#489) | 10 | manageUpdateStaff | ✓ |
| [PersonelPasif](ekranlar/isletme-uygulamasi/PersonelPasif.png) | Personel: pasifleştir onayı | 10 | manageUpdateStaff | ✓ |
| [RezervasyonGaleriFoto](ekranlar/isletme-uygulamasi/RezervasyonGaleriFoto.png) | Rezervasyon sayfası: galeri fotoğrafı (sola, sağa taşı, kaldır; alt sayfa) | 10 | manageReorderBrandGallery, manageDeleteBrandGalleryPhoto | ✓ |
| [GaleriKirp](ekranlar/isletme-uygulamasi/GaleriKirp.png) | Rezervasyon sayfası: galeri fotoğrafını 4:3 kırpma (galeriden seçince) | 10 | manageAddBrandGalleryPhoto | ✓ |
| [RandevuDetayIade](ekranlar/isletme-uygulamasi/RandevuDetayIade.png) | Randevu: kapora alınmış iptal randevu, Salon iade etti | 10 | manageGetAppointment | ✓ |
| [KaporaIade](ekranlar/isletme-uygulamasi/KaporaIade.png) | Salon iade etti: iade tutarı ve not (alt sayfa) | 10 | manageMarkDepositRefunded | ✓ |
| [OdemeAlHediye](ekranlar/isletme-uygulamasi/OdemeAlHediye.png) | Tamamla ve ödeme al: sadakat hediyesi | 10 | manageCompleteAppointment, manageGetCustomerLoyaltyCard | ✓ |
| [OdemeAlHediyeCeki](ekranlar/isletme-uygulamasi/OdemeAlHediyeCeki.png) | Tamamla ve ödeme al: hediye çekiyle ödeme | 10 | manageCompleteAppointment, manageLookupGiftVoucher | ✓ |
| [Kasa](ekranlar/isletme-uygulamasi/Kasa.png) | Kasa: günün tahsilatları, yöntem kartları | 10 | manageGetCashDay | ✓ |
| [KasaBos](ekranlar/isletme-uygulamasi/KasaBos.png) | Kasa: tahsilat yok | 10 | manageGetCashDay | ✓ |
| [GunKapat](ekranlar/isletme-uygulamasi/GunKapat.png) | Günü kapat: kasa sayımı (alt sayfa) | 10 | manageCloseCashDay | ✓ |
| [Paketler](ekranlar/isletme-uygulamasi/Paketler.png) | Paket tanımları | 10 | manageListPackages | ✓ |
| [PaketlerBos](ekranlar/isletme-uygulamasi/PaketlerBos.png) | Paketler: tanım yok | 10 | manageListPackages | ✓ |
| [PaketOlustur](ekranlar/isletme-uygulamasi/PaketOlustur.png) | Paket oluştur ve düzenle | 10 | manageCreatePackage, manageUpdatePackage | ✓ |
| [PaketSat](ekranlar/isletme-uygulamasi/PaketSat.png) | Müşteriye paket sat | 10 | manageSellPackage | ✓ |
| [PaketSeansGeriVer](ekranlar/isletme-uygulamasi/PaketSeansGeriVer.png) | Seans geri ver (alt sayfa) | 10 | manageRestorePackageSession | ✓ |
| [PaketDevret](ekranlar/isletme-uygulamasi/PaketDevret.png) | Paketi devret (alt sayfa) | 10 | manageTransferCustomerPackage | ✓ |
| [HediyeCekleri](ekranlar/isletme-uygulamasi/HediyeCekleri.png) | Hediye çekleri: liste, süzgeç, kod arama | 10 | manageListGiftVouchers | ✓ |
| [HediyeCekiSat](ekranlar/isletme-uygulamasi/HediyeCekiSat.png) | Hediye çeki sat | 10 | manageSellGiftVoucher | ✓ |
| [MusteriKartiPaketler](ekranlar/isletme-uygulamasi/MusteriKartiPaketler.png) | Müşteri kartı: Paketler sekmesi | 10 | manageListCustomerPackages | ✓ |
| [MusteriKartiOdemeler](ekranlar/isletme-uygulamasi/MusteriKartiOdemeler.png) | Müşteri kartı: Ödemeler sekmesi | 10 | manageListCustomerPayments | ✓ |
| [MusteriKartiDegerlendirmeler](ekranlar/isletme-uygulamasi/MusteriKartiDegerlendirmeler.png) | Müşteri kartı: Değerlendirmeler sekmesi | 10 | manageListCustomerReviews | ✓ |
| [SadakatDuzelt](ekranlar/isletme-uygulamasi/SadakatDuzelt.png) | Damgayı düzelt (alt sayfa) | 10 | manageAdjustCustomerLoyaltyCard | ✓ |
| [MusteriSms](ekranlar/isletme-uygulamasi/MusteriSms.png) | Müşteriye SMS: şablon seçimi (alt sayfa); SMS açılınca (T-176) | 10 | manageGetCustomerSmsOptions, manageSendCustomerSms | ✓ |
| [MusterilerTekrar](ekranlar/isletme-uygulamasi/MusterilerTekrar.png) | Müşteriler › Tekrar zamanı: Ara, Arandı | 10 | manageListRebookDueCustomers, manageMarkCustomerCalled | ✓ |
| [MusterilerTekrarBos](ekranlar/isletme-uygulamasi/MusterilerTekrarBos.png) | Müşteriler › Tekrar zamanı: aranacak yok | 10 | manageListRebookDueCustomers | ✓ |
| [Bekleme](ekranlar/isletme-uygulamasi/Bekleme.png) | Bekleme listesi | 10 | manageListWaitlist, manageWithdrawWaitlistOffer | ✓ |
| [BeklemeIpucu](ekranlar/isletme-uygulamasi/BeklemeIpucu.png) | Bekleme listesi: ilk giriş ipucu (T-184) | 10 | manageListWaitlist, manageMarkHintSeen | ✓ |
| [BeklemeBos](ekranlar/isletme-uygulamasi/BeklemeBos.png) | Bekleme listesi: bekleyen yok | 10 | manageListWaitlist | ✓ |
| [BeklemeEkle](ekranlar/isletme-uygulamasi/BeklemeEkle.png) | Bekleme listesine ekle (alt sayfa) | 10 | manageAddToWaitlist | ✓ |
| [BeklemeEkleYeni](ekranlar/isletme-uygulamasi/BeklemeEkleYeni.png) | Bekleme listesine ekle, yeni müşteri (ad soyad + cep telefonu) | 10 | manageAddToWaitlist | ✓ |
| [BeklemeSaatOner](ekranlar/isletme-uygulamasi/BeklemeSaatOner.png) | Bekleme: saat öner (alt sayfa) | 10 | manageOfferSlot | ✓ |
| [Degerlendirmeler](ekranlar/isletme-uygulamasi/Degerlendirmeler.png) | Değerlendirmeler: liste ve süzgeç | 10 | manageListReviews | ✓ |
| [DegerlendirmeYanit](ekranlar/isletme-uygulamasi/DegerlendirmeYanit.png) | Değerlendirmeyi yanıtla (alt sayfa) | 10 | manageReplyReview | ✓ |
| [MainSahip](ekranlar/isletme-uygulamasi/MainSahip.png) | Bugün, işletme sahibi: ciro, doluluk, Dikkat isteyenler (report.view) | 10 | manageGetToday, manageGetOverview | ✓ |
| [Raporlar](ekranlar/isletme-uygulamasi/Raporlar.png) | Raporlar ve prim: dönem, hak edilen gelir, tahsilat, gelmedi, online pay, günlük tahsilat, personel primi | 10 | manageGetReportOverview, manageGetCommissionReport | ✓ |
| [RaporlarBos](ekranlar/isletme-uygulamasi/RaporlarBos.png) | Raporlar: veri yok | 10 | — | ✓ |
| [Abonelik](ekranlar/isletme-uygulamasi/Abonelik.png) | Abonelik ve fatura: şerit, plan, şube, personel, faturalar (PDF paylaş); satın alma ve havale bilgisi yok, "Kontör ve abonelik salon panelinden yönetilir." (mağaza R2) | 10 | manageGetSubscription, manageListInvoices, manageGetInvoicePdf | ✓ |
| [Kontor](ekranlar/isletme-uygulamasi/Kontor.png) | SMS ve kontör: mesaj kontörü bakiyesi, bu ay gönderilen, gönderen adı; "Kontör al" yok (mağaza R2) | 10 | manageGetSmsOverview | ✓ |
| [GonderenAdi](ekranlar/isletme-uygulamasi/GonderenAdi.png) | Gönderen adı başvurusu (alt sayfa) | 10 | manageRequestSmsSender | ✓ |
| [BildirimAyarlariMarka](ekranlar/isletme-uygulamasi/BildirimAyarlariMarka.png) | Müşteri bildirimleri: hatırlatma zamanları, değerlendirme daveti, haftalık özet, şablon listesi | 10 | manageGetNotificationSettings, manageUpdateNotificationSettings | ✓ |
| [Sadakat](ekranlar/isletme-uygulamasi/Sadakat.png) | Sadakat kartı: açık/kapalı, hedef, hediye hizmet, damga veren hizmetler, geçerlilik, önizleme | 10 | manageGetLoyaltyProgram, manageUpdateLoyaltyProgram | ✓ |
| [PersonelYetkileri](ekranlar/isletme-uygulamasi/PersonelYetkileri.png) | Personele ek yetkiler: kendi randevusunu iptal, kapora işaretleme | 10 | manageGetStaffPermissionSettings, manageUpdateStaffPermissionSettings | ✓ |
| [PanelGerekli](ekranlar/isletme-uygulamasi/PanelGerekli.png) | Salon panelinden yapılır (alt sayfa): webde kalan işler, panel bağlantısı (S-31); Google Takvim satırı yalnız takvim sağlayıcısı açıkken (T-181) | 10 | — | ✓ |
| [GuncellemeZorunlu](ekranlar/isletme-uygulamasi/GuncellemeZorunlu.png) | Güncelleme gerekli (tam ekran; en düşük sürümün altı veya 426), salon paneli bağlantısı | T-183 | publicGetAppVersionPolicy | ✓ |
| [MainGuncellemeVar](ekranlar/isletme-uygulamasi/MainGuncellemeVar.png) | Bugün: yeni sürüm şeridi (önerilen sürümün altı) | T-183 | publicGetAppVersionPolicy | ✓ |
| [Urunler](ekranlar/isletme-uygulamasi/Urunler.png) | Ürünler: bloklar, arama, Azalan/Tükendi/Arşiv süzgeci, şube stoklu liste, Ürün sat (C3) | 11 | manageListProducts | ✓ |
| [UrunlerBos](ekranlar/isletme-uygulamasi/UrunlerBos.png) | Ürün yok | 11 | — | ✓ |
| [UrunDetay](ekranlar/isletme-uygulamasi/UrunDetay.png) | Ürün ayrıntısı: stok ve eşik, fiyat, prim, son hareketler, stok girişi/düş, düzenle, arşivle | 11 | manageGetProduct, manageUpdateProduct | ✓ |
| [UrunEkle](ekranlar/isletme-uygulamasi/UrunEkle.png) | Ürün ekle ve düzenle: ad, marka, barkod, fiyat, prim, azalma eşiği, başlangıç stoku | 11 | manageCreateProduct, manageUpdateProduct | ✓ |
| [StokHareketi](ekranlar/isletme-uygulamasi/StokHareketi.png) | Stok girişi (alt sayfa) | 11 | manageRecordStockMovement | ✓ |
| [StokDus](ekranlar/isletme-uygulamasi/StokDus.png) | Stoktan düş: salonda kullanıldı, fire (alt sayfa) | 11 | manageRecordStockMovement | ✓ |
| [StokSayimi](ekranlar/isletme-uygulamasi/StokSayimi.png) | Stok sayımı: sayılan adet, fark, sayımı kaydet | 11 | manageListProducts, manageRecordStockCount | ✓ |
| [UrunSat](ekranlar/isletme-uygulamasi/UrunSat.png) | Ürün sat (randevusuz): müşteri isteğe bağlı, kalemler, satan personel, ödeme yöntemi | 11 | manageSellProducts | ✓ |
| [OdemeAlUrun](ekranlar/isletme-uygulamasi/OdemeAlUrun.png) | Tamamla ve ödeme al: ürün kalemi, satan personel | 11 | manageCompleteAppointment | ✓ |
| [KasaUrun](ekranlar/isletme-uygulamasi/KasaUrun.png) | Kasa: Ürünler düğmesi, ürün satışı satırları (dokununca iade) | 11 | manageGetCashDay | ✓ |
| [UrunIade](ekranlar/isletme-uygulamasi/UrunIade.png) | Ürün iadesi: adet, stoka geri ekle, neden (alt sayfa) | 11 | manageGetProductSale, manageReturnProducts | ✓ |

## Bildirim ve dağıtım

Proje: `api (Notifications) + mağaza` · Klasör: `design/ekranlar/bildirim-dagitim/`

| Ekran | Ne | Dilim | API işlemleri | Koyu |
|---|---|---|---|---|
| [Main](ekranlar/bildirim-dagitim/Main.png) | SMS şablonları (15 olay) | 3 | — | — |
| [SmsTelefon](ekranlar/bildirim-dagitim/SmsTelefon.png) | SMS telefonda görünüm | 3 | — | — |
| [PushMusteri](ekranlar/bildirim-dagitim/PushMusteri.png) | Müşteri push | 3 / 5 | — | — |
| [PushIsletme](ekranlar/bildirim-dagitim/PushIsletme.png) | İşletme push | 3 / 5 | — | — |
| [PushKatalog](ekranlar/bildirim-dagitim/PushKatalog.png) | Push şablonları | 3 | — | — |
| [WhatsAppKatalog](ekranlar/bildirim-dagitim/WhatsAppKatalog.png) | WhatsApp şablonları (11 Meta hizmet şablonu, T-176) | A10 | — | — |
| [EpostaOnay](ekranlar/bildirim-dagitim/EpostaOnay.png) | Randevu onayı e-postası | 3 | — | — |
| [EpostaDeneme](ekranlar/bildirim-dagitim/EpostaDeneme.png) | Deneme bitiyor | 6 | — | — |
| [EpostaKontor](ekranlar/bildirim-dagitim/EpostaKontor.png) | Kontör azaldı | 6 | — | — |
| [EpostaOdemeHata](ekranlar/bildirim-dagitim/EpostaOdemeHata.png) | Ödeme alınamadı | 6 | — | — |
| [EpostaAski](ekranlar/bildirim-dagitim/EpostaAski.png) | Hesap askıya alındı (OMVILA notuyla) | 13 | — | — |
| [EpostaAskiKalkti](ekranlar/bildirim-dagitim/EpostaAskiKalkti.png) | Hesap yeniden açıldı | 13 | — | — |
| [Ikonlar](ekranlar/bildirim-dagitim/Ikonlar.png) | Uygulama ikonları | 5 | — | — |
| [MagazaIsletme](ekranlar/bildirim-dagitim/MagazaIsletme.png) | Mağaza: İşletme (10 görsel) | 5 | — | — |
| [MagazaMusteri](ekranlar/bildirim-dagitim/MagazaMusteri.png) | Mağaza: müşteri (8 görsel) | 5 | — | — |
| [PlayOneCikanMusteri](ekranlar/bildirim-dagitim/PlayOneCikanMusteri.png) | Play öne çıkan görsel: müşteri (1024×500, mağaza varlığı) | 5 | — | — |
| [PlayOneCikanIsletme](ekranlar/bildirim-dagitim/PlayOneCikanIsletme.png) | Play öne çıkan görsel: İşletme (1024×500, mağaza varlığı) | 5 | — | — |
| [QrKart](ekranlar/bildirim-dagitim/QrKart.png) | QR masa kartı | 1 | — | — |
| [BaglantiKiti](ekranlar/bildirim-dagitim/BaglantiKiti.png) | Bağlantı paylaşım kiti | 1 | — | — |
| [Hikaye](ekranlar/bildirim-dagitim/Hikaye.png) | Hikâye görseli | 1 | — | — |
| [PaylasimOnizleme](ekranlar/bildirim-dagitim/PaylasimOnizleme.png) | Bağlantı önizlemesi (Open Graph) | 2 | publicGetBrand | — |
| [Hareket](ekranlar/bildirim-dagitim/Hareket.png) | Hareket kuralları | 1 | — | — |

## Tanıtım sitesi

Proje: `web/tanitim` · Klasör: `design/ekranlar/tanitim-sitesi/`

| Ekran | Ne | Dilim | API işlemleri | Koyu |
|---|---|---|---|---|
| [Main](ekranlar/tanitim-sitesi/Main.png) | Ana sayfa (masaüstü) | 6 | — | ✓ |
| [MainMobil](ekranlar/tanitim-sitesi/MainMobil.png) | Ana sayfa (mobil) | 6 | — | ✓ |
| [MainKampanya](ekranlar/tanitim-sitesi/MainKampanya.png) | Ana sayfa: deneme kampanyası sürerken (masaüstü) | T-188 | publicGetTrialOffer | ✓ |
| [MainKampanyaMobil](ekranlar/tanitim-sitesi/MainKampanyaMobil.png) | Ana sayfa: deneme kampanyası sürerken (mobil) | T-188 | publicGetTrialOffer | ✓ |
| [Fiyatlar](ekranlar/tanitim-sitesi/Fiyatlar.png) | Fiyatlar (masaüstü) | 6 | — | ✓ |
| [FiyatlarMobil](ekranlar/tanitim-sitesi/FiyatlarMobil.png) | Fiyatlar (mobil) | 6 | — | ✓ |
| [TemaMenu](ekranlar/tanitim-sitesi/TemaMenu.png) | Tema menüsü açık | 6 | — | ✓ |
| [Kapora](ekranlar/tanitim-sitesi/Kapora.png) | Kapora (masaüstü) | — | — | ✓ |
| [KaporaMobil](ekranlar/tanitim-sitesi/KaporaMobil.png) | Kapora (mobil) | — | — | ✓ |
| [Kuafor](ekranlar/tanitim-sitesi/Kuafor.png) | İşletme türü: Kuaför (masaüstü) | — | — | ✓ |
| [KuaforMobil](ekranlar/tanitim-sitesi/KuaforMobil.png) | İşletme türü: Kuaför (mobil) | — | — | ✓ |
| [Berber](ekranlar/tanitim-sitesi/Berber.png) | İşletme türü: Berber (masaüstü) | — | — | ✓ |
| [BerberMobil](ekranlar/tanitim-sitesi/BerberMobil.png) | İşletme türü: Berber (mobil) | — | — | ✓ |
| [GuzellikMerkezi](ekranlar/tanitim-sitesi/GuzellikMerkezi.png) | İşletme türü: Güzellik salonu (masaüstü) | — | — | ✓ |
| [GuzellikMerkeziMobil](ekranlar/tanitim-sitesi/GuzellikMerkeziMobil.png) | İşletme türü: Güzellik salonu (mobil) | — | — | ✓ |
| [SpaMasaj](ekranlar/tanitim-sitesi/SpaMasaj.png) | İşletme türü: Spa ve masaj (masaüstü) | — | — | ✓ |
| [SpaMasajMobil](ekranlar/tanitim-sitesi/SpaMasajMobil.png) | İşletme türü: Spa ve masaj (mobil) | — | — | ✓ |
| [Diyetisyen](ekranlar/tanitim-sitesi/Diyetisyen.png) | İşletme türü: Diyetisyen (masaüstü) | — | — | ✓ |
| [DiyetisyenMobil](ekranlar/tanitim-sitesi/DiyetisyenMobil.png) | İşletme türü: Diyetisyen (mobil) | — | — | ✓ |
| [DovmePiercing](ekranlar/tanitim-sitesi/DovmePiercing.png) | İşletme türü: Dövme ve piercing (masaüstü) | 14 | — | ✓ |
| [DovmePiercingMobil](ekranlar/tanitim-sitesi/DovmePiercingMobil.png) | İşletme türü: Dövme ve piercing (mobil) | 14 | — | ✓ |
| [PetKuaforu](ekranlar/tanitim-sitesi/PetKuaforu.png) | İşletme türü: Pet kuaförü (masaüstü) | 14 | — | ✓ |
| [PetKuaforuMobil](ekranlar/tanitim-sitesi/PetKuaforuMobil.png) | İşletme türü: Pet kuaförü (mobil) | 14 | — | ✓ |
| [KisiselAntrenor](ekranlar/tanitim-sitesi/KisiselAntrenor.png) | İşletme türü: Kişisel antrenör (masaüstü) | 14 | — | ✓ |
| [KisiselAntrenorMobil](ekranlar/tanitim-sitesi/KisiselAntrenorMobil.png) | İşletme türü: Kişisel antrenör (mobil) | 14 | — | ✓ |
| [OzelDers](ekranlar/tanitim-sitesi/OzelDers.png) | İşletme türü: Özel ders (masaüstü) | 14 | — | ✓ |
| [OzelDersMobil](ekranlar/tanitim-sitesi/OzelDersMobil.png) | İşletme türü: Özel ders (mobil) | 14 | — | ✓ |
| [FotografStudyosu](ekranlar/tanitim-sitesi/FotografStudyosu.png) | İşletme türü: Fotoğraf stüdyosu (masaüstü) | 14 | — | ✓ |
| [FotografStudyosuMobil](ekranlar/tanitim-sitesi/FotografStudyosuMobil.png) | İşletme türü: Fotoğraf stüdyosu (mobil) | 14 | — | ✓ |
| [Danismanlik](ekranlar/tanitim-sitesi/Danismanlik.png) | İşletme türü: Danışmanlık ve koçluk (masaüstü) | 14 | — | ✓ |
| [DanismanlikMobil](ekranlar/tanitim-sitesi/DanismanlikMobil.png) | İşletme türü: Danışmanlık ve koçluk (mobil) | 14 | — | ✓ |
| [Rehber](ekranlar/tanitim-sitesi/Rehber.png) | Rehber: liste (masaüstü) | — | — | ✓ |
| [RehberMobil](ekranlar/tanitim-sitesi/RehberMobil.png) | Rehber: liste (mobil) | — | — | ✓ |
| [RehberMesaj](ekranlar/tanitim-sitesi/RehberMesaj.png) | Rehber: Randevu mesajı örnekleri (masaüstü) | — | — | ✓ |
| [RehberMesajMobil](ekranlar/tanitim-sitesi/RehberMesajMobil.png) | Rehber: Randevu mesajı örnekleri (mobil) | — | — | ✓ |
| [RehberKapora](ekranlar/tanitim-sitesi/RehberKapora.png) | Rehber: Kuaförde kapora (masaüstü) | — | — | ✓ |
| [RehberKaporaMobil](ekranlar/tanitim-sitesi/RehberKaporaMobil.png) | Rehber: Kuaförde kapora (mobil) | — | — | ✓ |
| [RehberDefter](ekranlar/tanitim-sitesi/RehberDefter.png) | Rehber: Randevu defteri ve Excel şablonu (masaüstü) | — | — | ✓ |
| [RehberDefterMobil](ekranlar/tanitim-sitesi/RehberDefterMobil.png) | Rehber: Randevu defteri ve Excel şablonu (mobil) | — | — | ✓ |
| [RehberTakip](ekranlar/tanitim-sitesi/RehberTakip.png) | Rehber: Müşteri ve seans takip formu (masaüstü) | — | — | ✓ |
| [RehberTakipMobil](ekranlar/tanitim-sitesi/RehberTakipMobil.png) | Rehber: Müşteri ve seans takip formu (mobil) | — | — | ✓ |
| [RehberFiyat](ekranlar/tanitim-sitesi/RehberFiyat.png) | Rehber: Kuaför ve berber fiyat listesi (masaüstü) | — | — | ✓ |
| [RehberFiyatMobil](ekranlar/tanitim-sitesi/RehberFiyatMobil.png) | Rehber: Kuaför ve berber fiyat listesi (mobil) | — | — | ✓ |
| [RehberGelmeyen](ekranlar/tanitim-sitesi/RehberGelmeyen.png) | Rehber: Randevuya gelmeyen müşteri (masaüstü) | — | — | ✓ |
| [RehberGelmeyenMobil](ekranlar/tanitim-sitesi/RehberGelmeyenMobil.png) | Rehber: Randevuya gelmeyen müşteri (mobil) | — | — | ✓ |
| [RehberKuaforAcmak](ekranlar/tanitim-sitesi/RehberKuaforAcmak.png) | Rehber: Kuaför ve berber salonu açmak (masaüstü) | — | — | ✓ |
| [RehberKuaforAcmakMobil](ekranlar/tanitim-sitesi/RehberKuaforAcmakMobil.png) | Rehber: Kuaför ve berber salonu açmak (mobil) | — | — | ✓ |
| [RehberGuzellikAcmak](ekranlar/tanitim-sitesi/RehberGuzellikAcmak.png) | Rehber: Güzellik salonu açmak (masaüstü) | — | — | ✓ |
| [RehberGuzellikAcmakMobil](ekranlar/tanitim-sitesi/RehberGuzellikAcmakMobil.png) | Rehber: Güzellik salonu açmak (mobil) | — | — | ✓ |
| [RehberPaketIptal](ekranlar/tanitim-sitesi/RehberPaketIptal.png) | Rehber: Paket iptali ve iade (masaüstü) | — | — | ✓ |
| [RehberPaketIptalMobil](ekranlar/tanitim-sitesi/RehberPaketIptalMobil.png) | Rehber: Paket iptali ve iade (mobil) | — | — | ✓ |
| [RehberIys](ekranlar/tanitim-sitesi/RehberIys.png) | Rehber: Kampanya mesajı ve İYS (masaüstü) | — | — | ✓ |
| [RehberIysMobil](ekranlar/tanitim-sitesi/RehberIysMobil.png) | Rehber: Kampanya mesajı ve İYS (mobil) | — | — | ✓ |
| [RehberKasa](ekranlar/tanitim-sitesi/RehberKasa.png) | Rehber: Günlük kasa defteri (masaüstü) | — | — | ✓ |
| [RehberKasaMobil](ekranlar/tanitim-sitesi/RehberKasaMobil.png) | Rehber: Günlük kasa defteri (mobil) | — | — | ✓ |
| [RehberYorum](ekranlar/tanitim-sitesi/RehberYorum.png) | Rehber: Google’da yorum istemek (masaüstü) | — | — | ✓ |
| [RehberYorumMobil](ekranlar/tanitim-sitesi/RehberYorumMobil.png) | Rehber: Google’da yorum istemek (mobil) | — | — | ✓ |
| [RehberMasaj](ekranlar/tanitim-sitesi/RehberMasaj.png) | Rehber: Masaj salonu ve spa açmak (masaüstü) | — | — | ✓ |
| [RehberMasajMobil](ekranlar/tanitim-sitesi/RehberMasajMobil.png) | Rehber: Masaj salonu ve spa açmak (mobil) | — | — | ✓ |
| [RehberDiyetisyen](ekranlar/tanitim-sitesi/RehberDiyetisyen.png) | Rehber: Diyetisyen ofisi açmak (masaüstü) | — | — | ✓ |
| [RehberDiyetisyenMobil](ekranlar/tanitim-sitesi/RehberDiyetisyenMobil.png) | Rehber: Diyetisyen ofisi açmak (mobil) | — | — | ✓ |
| [Yakinda](ekranlar/tanitim-sitesi/Yakinda.png) | Yakında yayında (masaüstü) | — | publicCreateLaunchNotification | ✓ |
| [YakindaMobil](ekranlar/tanitim-sitesi/YakindaMobil.png) | Yakında yayında (mobil) | — | publicCreateLaunchNotification | ✓ |
| [YakindaTamam](ekranlar/tanitim-sitesi/YakindaTamam.png) | Yakında yayında, kayıt alındı (masaüstü) | — | publicCreateLaunchNotification | ✓ |
| [YakindaTamamMobil](ekranlar/tanitim-sitesi/YakindaTamamMobil.png) | Yakında yayında, kayıt alındı (mobil) | — | publicCreateLaunchNotification | ✓ |
| [Kvkk](ekranlar/tanitim-sitesi/Kvkk.png) | KVKK aydınlatma metni (masaüstü) | — | — | ✓ |
| [KvkkMobil](ekranlar/tanitim-sitesi/KvkkMobil.png) | KVKK aydınlatma metni (mobil) | — | — | ✓ |
| [KullanimKosullari](ekranlar/tanitim-sitesi/KullanimKosullari.png) | Kullanım koşulları (masaüstü) | — | — | ✓ |
| [KullanimKosullariMobil](ekranlar/tanitim-sitesi/KullanimKosullariMobil.png) | Kullanım koşulları (mobil) | — | — | ✓ |
| [Iletisim](ekranlar/tanitim-sitesi/Iletisim.png) | İletişim (masaüstü) | — | — | ✓ |
| [IletisimMobil](ekranlar/tanitim-sitesi/IletisimMobil.png) | İletişim (mobil) | — | — | ✓ |
| [HesapSilme](ekranlar/tanitim-sitesi/HesapSilme.png) | Hesap silme (masaüstü) | — | — | ✓ |
| [HesapSilmeMobil](ekranlar/tanitim-sitesi/HesapSilmeMobil.png) | Hesap silme (mobil) | — | — | ✓ |
| [VeriIslemeEki](ekranlar/tanitim-sitesi/VeriIslemeEki.png) | Veri işleme eki (masaüstü) | — | — | ✓ |
| [VeriIslemeEkiMobil](ekranlar/tanitim-sitesi/VeriIslemeEkiMobil.png) | Veri işleme eki (mobil) | — | — | ✓ |
