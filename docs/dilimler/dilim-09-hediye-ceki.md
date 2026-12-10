# Dilim 9: Hediye çeki (C4)

## Amaç
Salon, müşterisine belli bir tutarlık hediye çeki satar; tahsilat kasaya kaydedilir, çek bir koddan ve son kullanma gününden oluşur. Çeki taşıyan kişi (alan veya hediye ettiği kişi) randevusunun ödemesinde kodu verir, kasada "Hediye çeki" yöntemiyle kullanılır. **OMVILA para almaz, online satış ve online kullanım yoktur** (kural 1): çek yalnız salonda satılır ve yalnız salonda, "Tamamla ve ödeme al" içinde kullanılır. Çekle ilgili hiçbir SMS, push veya e-posta gönderilmez; kodu salon müşteriye kendisi verir. Karar: [yol-haritasi.md](../urun/yol-haritasi.md) C4, [KARAR-GUNLUGU.md](../urun/KARAR-GUNLUGU.md) § Faz C kararları ("Yalnız salonda satış ve kullanım"). Tek salona bağlı ön ödemeli araç olduğu için kısa hukuk teyidi bekler (H-06); iş onu beklemez, varsayımlar [T-174](../acik-sorular.md).

## Kapsam
- **Satış ("Hediye çeki sat"):** şube, tutar (`GiftVoucherMinAmountMinor`–`GiftVoucherMaxAmountMinor`, tam lira), geçerlilik (`GiftVoucherValidityOptionsDays` içinden; varsayılan `GiftVoucherDefaultValidityDays`), isteğe bağlı satın alan müşteri (marka müşteri kartı) ve tahsilat yöntemi (Nakit, Kart = salonun kendi POS'u, Havale). Satış tek işlemde çeki (`Active`) ve tutarın tamamı çeke tahsis edilmiş bir tahsilat kaydı (`Payment`) yazar. Satış primi yoktur. İzin `payment.collect`, şube kapsamıyla.
- **Kod:** 8 karakter, karışmayan harf ve rakamlardan (`0, O, 1, I` yok), `7K4M-Q2PX` biçiminde gösterilir; marka içinde benzersiz. Arama büyük/küçük harf, boşluk ve tireden bağımsızdır. Kod çekin tek anahtarıdır (hamiline): kimin kullandığı sorulmaz.
- **Geçerlilik:** son kullanma günü = satış günü + gün (satış şubesinin saat dilimi). O günün sonuna kadar kullanılır; geçince `ExpireGiftVouchers` işi çeki `Expired` yapar, kalan bakiye kullanılamaz.
- **Bakiye ve kısmi kullanım:** bakiye = tutar − kullanımlar. Çek birden çok randevuda parça parça kullanılabilir; bakiye 0 olunca `Redeemed` olur. Çek markanın bütün şubelerinde geçerlidir.
- **Kasada kullanım (Tamamla ve ödeme al):** ödeme yöntemlerine "Hediye çeki" eklenir: kod girilir, çekin bakiyesi ve son günü gösterilir, tutar varsayılan olarak min(bakiye, alınacak) olur. Kalan tutar "İkinci ödeme ekle" ile nakit/kart/havale satırıyla kapanır. Bir randevuda en çok `MaxGiftVoucherRedemptions` (2) çek. Kullanım tamamlamayla aynı işlemde yazılır: çek satırı kilitlenir, bakiye yetmiyorsa, çek `Active` değilse veya son günü geçmişse 409 `gift_voucher_unavailable` ve hiçbir şey yazılmaz.
- **Kasa ve raporlar:** satış, satıldığı gün kendi yöntemiyle tahsilattır (Kasa'da "Hediye çeki satışı · 7K4M-Q2PX"). Kullanım tahsilat değildir: Kasa tablosunda "Hediye çeki" rozetiyle tutarıyla görünür, ama "Bugün tahsil edilen", yöntem kartları, beklenen nakit ve raporlardaki net tahsilat toplamına girmez. Hizmet primi tabanında çekle ödenen tutar tahsil edilmiş sayılır (salonun parası satışta alındı). Müşterinin harcama sayacı randevu tutarıyla artar (değişmedi).
- **İptal ("Çeki iptal et"):** yalnız hiç kullanılmamış `Active` çekte, neden zorunlu. Çek `Cancelled` olur, satış tahsilatı "Salon iade etti" gibi tutarın tamamıyla iade işaretlenir (para iadesini salon kendisi yapar, W3: nakit iade o günün beklenen nakdinden düşer). Kısmen kullanılmış çek iptal edilmez (salon kalan bakiyeyi bilgi olarak görür; ayrıca iade işareti v1'de yok). İzin `payment.collect`, satış şubesi kapsamı.
- **Liste ve ayrıntı ("Hediye çekleri"):** Kasa sayfasının başlığındaki "Hediye çekleri" butonuyla açılan alt sayfa (Kasa › Hediye çekleri; kenar çubuğunda Kasa etkin kalır, yeni menü satırı yok), izin `payment.collect`. Üstte dört blok: aktif çek sayısı ve toplam bakiye, bu ay satılan (adet, tutar), `GiftVoucherExpiringSoonDays` (30) içinde süresi dolacak aktif çek, bu ay kullanılan tutar. Tablo: kod, tutar, kalan, satış günü, son gün, satın alan (varsa), durum; durum süzgeci (Aktif, Kullanıldı, Süresi doldu, İptal, Tümü; varsayılan Aktif) ve kod araması. Satıra tıklayınca yan panel: kod, durum, tutar ve kalan, satış (gün, şube, yöntem, satan kullanıcı, satın alan), kullanımlar (gün, müşteri, hizmetler, tutar), "Çeki iptal et". Şube yöneticisi kapsamındaki şubelerde satılanları görür; kasada kodla arama her şubenin çekini bulur (çek marka geneli geçerli).
- **Müşteri kartı:** satın alan müşterinin Ödemeler sekmesinde satış tahsilatı ("Hediye çeki satışı · 7K4M-Q2PX"), çekle ödeyen müşterinin randevu ödemesinde "Hediye çeki" satırı görünür. Ayrı sekme yok.
- **Birleştirme:** satın alan kartı hayatta kalan karta taşınır. **KVKK silmesi:** çekin satın alan bağlantısı boşaltılır; çek ve kullanımları (tahsilat kaydı) kalır, kod çalışmaya devam eder.
- **Demo verisi:** Kuaför Defne Kadıköy'de üç çek: biri 1.000 ₺ kullanılmamış (Selin Öztürk aldı), biri 1.500 ₺ ve 600 ₺'si bir randevuda kullanılmış, biri süresi geçmiş 500 ₺.

**Kapsam dışı:** online satış, rezervasyon sayfasında veya müşteri uygulamasında çek gösterimi ya da kullanımı (kural 1); çek kodunun SMS veya e-postayla gönderilmesi; basılı çek şablonu ve yazdırma; kısmen kullanılmış çekin kalanının iadesi; tutar yerine hizmet tanımlı çek ("1 fön hediye"; sadakat kartı ve paket bunu karşılar); paket satışında veya paket ödemesinde çek kullanımı; OMVILA İşletme uygulamasında satış ve kullanım (tasarımı yok); raporlarda ayrı hediye çeki göstergesi.

## Ekranlar
`salon-paneli/`: HediyeCekleri, HediyeCekleriBos, HediyeCekiSat, HediyeCekiOlustu, HediyeCekiDetay, OdemeAlHediyeCeki, KasaHediyeCeki; Kasa ve KasaBos başlığına "Hediye çekleri" butonu. Açık + koyu.

## Alan modeli (Sales modülü)
- `GiftVoucher`: `BranchId` (satış şubesi), `Code` (8 karakter, marka içinde benzersiz), `AmountMinor`, `CurrencyCode`, `SoldUtc`, `ExpiresOn` (yerel gün), `PurchaserBrandCustomerId?`, `SoldByUserId?`, `Status` (`Active`, `Redeemed`, `Expired`, `Cancelled`), `CancelledUtc?`, `CancelledByUserId?`, `CancelReason?`, `Version`.
- `GiftVoucherRedemption` (defter): `GiftVoucherId`, `AppointmentId`, `PaymentId`, `AmountMinor`, `BranchId`, `RedeemedUtc`, `ByUserId?`. Bakiye = `AmountMinor − Σ kullanım`.
- `Payment.Method` yeni değer `GiftVoucher` (çekle ödeme; tutar > 0, randevuya tahsis, `Reference` = kod). Tahsilat toplamlarına girmez (`IsCollection = false`).
- `PaymentAllocation.TargetType` yeni değer `GiftVoucher` (satış tahsilatı çeke tahsis edilir).

## Sözleşme
- `GET /manage/gift-vouchers` (`manageListGiftVouchers`; `payment.collect`): `status`, `q` (kod parçası), imleç; yanıtta `items` ve `summary` (dört blok).
- `POST /manage/gift-vouchers` (`manageSellGiftVoucher`; `payment.collect`, Idempotency-Key): `{ branchId, amount, validityDays, paymentMethod, purchaserCustomerId? }` → 201 `GiftVoucherDetail`.
- `GET /manage/gift-vouchers/{id}` (`manageGetGiftVoucher`): ayrıntı ve kullanımlar, ETag.
- `GET /manage/gift-vouchers/lookup?code=` (`manageLookupGiftVoucher`; `payment.collect`): kasada kodla arama; marka geneli, şube kapsamından bağımsız; bilinmeyen kod 404.
- `POST /manage/gift-vouchers/{id}/cancel` (`manageCancelGiftVoucher`; `payment.collect`, If-Match): `{ reason }`; kullanılmış veya `Active` olmayan çek 409 `invalid_state_transition`.
- `manageCompleteAppointment` gövdesine `giftVoucherRedemptions: [{ giftVoucherId, amount }]` (en çok 2); toplam = satırlar + çekler. Uymayan çek 409 `gift_voucher_unavailable` (yeni hata kodu).
- Ödeme yöntemi enum'larına (`PaymentView.method`, `CashPaymentView.method`, müşteri uygulaması ödeme satırı) `GiftVoucher`; `CashPaymentView.targetType`'a `GiftVoucher` ve satırda `giftVoucherCode`. Ekleme kırıcı değildir (C6'daki `LoyaltyReward` gibi).

## Kabul kriterleri
1. **Satış:** Given `payment.collect` izni, When `manageSellGiftVoucher` Kadıköy, 1.000 ₺, 365 gün, Kart, Then 201, durum `Active`, bakiye 1.000 ₺, son gün = bugün + 365 (şube günü), kod 8 karakter; Kasa'da o gün Kart 1.000 ₺ "Hediye çeki satışı" satırı ve "Bugün tahsil edilen" 1.000 ₺ artar. Aynı Idempotency-Key ikinci çek yazmaz.
2. **Doğrulama:** tutar sınır dışında veya kuruşlu → 400 `validation_failed`; geçerlilik seçeneklerde değil → 400; başka markanın müşterisi → 404; kapsam dışı şube → 404; Personel → 403.
3. **Kodla arama:** Given başka şubede satılmış çek, When şube yöneticisi `manageLookupGiftVoucher` kodu küçük harf ve tireli gönderir, Then 200 ve bakiye; bilinmeyen kod veya başka markanın kodu → 404.
4. **Kasada kullanım:** Given 1.500 ₺ çek ve Boya (1.250 ₺) + Fön (190 ₺) randevusu, 200 ₺ kapora, When `giftVoucherRedemptions` 1.040 ₺ ile tamamlanır, Then randevu `Completed`, çek bakiyesi 460 ₺ ve `Active`, `GiftVoucher` tahsilatı 1.040 ₺ randevuya tahsisli, Kasa toplamları değişmez, hizmet primi tabanı 1.240 ₺ üzerinden dağılır.
5. **Bölünmüş ödeme:** Given 300 ₺ bakiyeli çek ve 450 ₺ alınacak, When çek 300 ₺ + Nakit 150 ₺, Then çek `Redeemed`, nakit kartı 150 ₺. Toplam tutmazsa 409 `payment_total_mismatch` ve çek değişmez.
6. **Uymayan çek:** bakiyeden fazla tutar, `Expired`, `Cancelled`, `Redeemed`, son günü geçmiş ama işin henüz çalışmadığı çek, aynı çek iki satırda veya başka markanın çeki → 409 `gift_voucher_unavailable`, randevu ve çek değişmez. Üç çek → 400 `validation_failed`.
7. **İptal:** Given kullanılmamış çek, When `manageCancelGiftVoucher` "Yanlış tutar", Then `Cancelled`, satış tahsilatı `Refunded` (tutarın tamamı), nakitse o günün beklenen nakdinden düşer. Kullanılmış çek → 409 `invalid_state_transition`; neden boş → 400; If-Match tutmazsa 412.
8. **Süre dolumu:** Given son günü dün olan `Active` çek, When saat ilerletilip `ExpireGiftVouchers` çalışır, Then `Expired`; ikinci çalışma bir şey değiştirmez; `Redeemed` ve `Cancelled` çeke dokunmaz.
9. **Liste:** `manageListGiftVouchers` varsayılan Aktif süzgeciyle en yeni satış önde döner; `summary` aktif sayı ve bakiye, bu ay satılan, süresi yaklaşan ve bu ay kullanılan tutarı verir; şube yöneticisi yalnız kendi şubelerinde satılanları görür; başka markanın çeki görünmez (RLS).
10. **Birleştirme ve KVKK:** satın alan kart birleşince çek hayatta kalan karta bağlanır; KVKK silmesinde bağlantı boşalır, çek ve kullanımları kalır.
11. **Mesaj yok:** satış, kullanım, iptal ve süre dolumu hiçbir bildirim (SMS, push, e-posta, uygulama içi) üretmez; online yüzeylerde (public, me) çek alanı yoktur.
12. **Panel:** Hediye çekleri sayfası (bloklar, süzgeç, boş hâl), "Hediye çeki sat" penceresi ve oluşturuldu ekranı (kod, kopyala), yan panelde ayrıntı ve iptal; Tamamla ve ödeme al'da "Hediye çeki" yöntemi kodla bakiyeyi gösterir ve alınacak tutarı günceller; Kasa'da satış ve kullanım satırları.

## İş planı (PR'lar)
1. Bu belge ve alan belgeleri (alan-modeli, sözlük, roller-yetkiler menü satırı, sureler-ve-ayarlar, açık sorular T-174, H-06, yol haritası C4 "Yapılıyor").
2. Tasarım: salon paneli tuvali ve `design/ekranlar/salon-paneli/` (açık + koyu), envanter.
3. Sözleşme: yukarıdaki uçlar ve alanlar → lint → generate.
4. API: `GiftVoucher` ve defter tabloları, satış, liste, ayrıntı, arama, iptal (1–3, 7, 9).
5. API: tamamlamada kullanım, kasa ve net tahsilat, prim tabanı, süre dolumu işi, birleştirme ve KVKK katılımcıları, demo verisi (4–6, 8, 10, 11).
6. Salon paneli: Hediye çekleri sayfası, sat penceresi, ayrıntı (12).
7. Salon paneli: Tamamla ve ödeme al'da hediye çeki, Kasa satırları (12).
8. Uçtan uca testler, tasarım karşılaştırması (`dilim-09-tasarim-karsilastirma.md`), yol haritası C4 durumu.

## Uçtan uca ve tasarım
- `web/salon-panel/e2e/hediye-ceki.e2e.ts` (12), `ekranlar.e2e.ts`'e yedi ekran.
- API: `GiftVoucherTests` (alan; bakiye, durum, süre), `GiftVoucherEndpointTests` ve `GiftVoucherCompletionTests` (entegrasyon; 1–11).
- Tasarım karşılaştırması: `dilim-09-tasarim-karsilastirma.md`.

## Varsayımlar (T-174)
1. **Geçerlilik:** seçenekler 180, 365, 730 gün; varsayılan 365. Hukuk teyidi (H-06) farklı bir alt sınır gösterirse seçenekler `PlatformDefaults`'ta değişir.
2. **Kalan bakiye süresi dolunca** salonda kalır, iade işareti yok (kapsam dışı).
3. **Hamiline:** kod tek anahtar; kim kullanırsa randevunun müşterisi o olur. Satın alan müşteri yalnız bilgi.
4. **Çek kullanımı tahsilat değildir:** satış gününde tahsil edildi; kasada ve net tahsilatta iki kez sayılmaz. Hak edilen gelir (raporlar) değişmez, çünkü kalem tutarına dayanır.
5. **Prim:** satış primi yok; hizmet primi tabanında çekle ödenen tutar sayılır.
6. **Yetki:** satış, arama ve iptal `payment.collect` (Kasa ile aynı); yeni izin açılmadı.
7. **Kısmen kullanılmış çek iptal edilmez.** Gerekirse ayrı tasarım.
8. **Online yok:** rezervasyon sayfasında "hediye çekim var" seçeneği yok; müşteri kodu salonda verir.
