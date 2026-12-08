# Dilim 8: Sadakat kartı (C6)

## Amaç
Salon "her N tamamlanan randevuda bir hizmet hediye" kuralı tanımlar. Müşteri her tamamlanan randevuda bir damga alır; hedefe ulaşınca seçilen hizmet bir kez hediye olur ve kasada 0 ₺ kalem olarak kullanılır. **Ödeme işlemi yoktur** (kural 1). İlerleme rezervasyon sayfasında, müşteri uygulamasında ve salon panelinin müşteri kartında görünür; **SMS, push veya e-postayla ilerleme bildirilmez** ("1 randevu kaldı" kampanya iletisi sayılır, İYS). Karar: [yol-haritasi.md](../urun/yol-haritasi.md) C6, [KARAR-GUNLUGU.md](../urun/KARAR-GUNLUGU.md) § Faz C kararları; kurallar ve tasarım ürün sahibince 8 Aralık 2026'da onaylandı.

## Kapsam
- **Kural (marka başına bir, bütün şubelerde geçerli):** açık/kapalı, **hedef** N (2–50 tamamlanan randevu), **hediye hizmet** (markanın aktif bir hizmeti), **damga veren hizmetler** (Tüm hizmetler / Seçili hizmetler), **hediyenin geçerliliği** (Süresiz, 90, 180, 365 gün; varsayılan Süresiz). Ayar ekranı Ayarlar › Sadakat kartı, izin `settings.manage`.
- **Damga:** randevu `Completed` olunca en çok bir damga. Gelmedi ve iptal edilen randevu damga vermez. Yalnız hediye kalemiyle tamamlanan randevu damga vermez. "Seçili hizmetler"de randevuda hediye kalemi dışında seçili hizmetlerden en az biri olmalıdır. Paketten düşülen kalem sayılır (hizmet alınmıştır).
- **Hediye hakkı:** damga sayısı hedefe ulaşınca bir hak doğar ve sayaç hedef kadar azalır (aynı işlemde). Haklar birikir. Hak, doğduğu andaki hediye hizmete bağlıdır (kural sonradan değişse de). Geçerlilik seçiliyse son kullanma günü = doğduğu gün + gün (markanın saat dilimi); geçen hak `Expired` olur (günlük iş).
- **Kasada kullanım (Tamamla ve ödeme al):** "Sadakat hediyesini kullan" kutusu, hakkın hizmetiyle aynı hizmetteki kaleme uygulanır; kalem 0 ₺ "Hediye" olur, alınacak tutardan düşer. Bir randevuda en çok bir hak. Paketten düşülen kaleme uygulanmaz. Hediye kaleminde **prim yok**. Kullanan: `appointment.complete` izni olan herkes.
- **Damgayı düzelt:** müşteri kartında "Düzelt" → Damga ekle / Damga geri al, sayı (1–hedef), **neden zorunlu**; kâğıt karttan geçiş de buradan. Düzeltme kullanıcının adı ve saatiyle saklanır; müşteriye bildirim gitmez. Geri almada sayaç 0'ın altına inmez; doğmuş hak geri alınmaz. Yeni izin `loyalty.adjust` (İşletme sahibi ✔, Şube yöneticisi ✔; Personel —).
- **Gösterim:**
  - Panel müşteri kartı: "Sadakat kartı 7/10 · damga · 3 randevu sonra Fön hediye", damga dizisi, varsa "1 hediye hakkı · Fön" kutusu. Kural kapalıyken blok yoktur.
  - Rezervasyon sayfası Randevum: "Sadakat kartınız 7/10 · 3 randevu sonra Fön hediye. Damga, randevunuz tamamlanınca eklenir." Yalnız kural açıkken gösterilir; müşterinin hiç damgası yoksa "0/10".
  - Müşteri uygulaması Paketlerim: "Sadakat kartı" kartı (salon adı, N/hedef, varsa "1 hediye hakkınız var · Fön · Randevunuzda salonda kullanılır"); üst satır "2 aktif paket · 1 sadakat kartı".
- **Kural değişirse veya kapanırsa** toplanan damgalar ve doğmuş haklar korunur. Kapalıyken damga düşmez, kasada hediye önerilmez, gösterim yoktur; yeniden açılınca kaldığı yerden devam eder. Hedef düşürülürse kayıtta sayaç yeni hedefi aşan kartlar için haklar o anda doğar.
- **Birleştirme:** damgalar ve haklar hayatta kalan karta taşınır, toplam hedefi aşıyorsa haklar doğar. **KVKK silmesi:** kartın damga defteri ve hakları silinir.
- **Demo verisi:** Kuaför Defne'de kural açık (hedef 10, hediye Fön, Tüm hizmetler, Süresiz); bir müşteride 7/10, birinde 3/10 + 1 hediye hakkı, birinde kâğıt karttan geçiş düzeltmesi.

**Kapsam dışı:** ilerleme veya hak bildirimi (SMS, push, e-posta; D5 İYS); şube bazında farklı kural; tutar indirimi, yüzde indirim veya puan; OMVILA İşletme uygulamasında gösterim ve kullanım (tasarımı yok); hediyenin rezervasyon sırasında online seçilmesi; raporlarda sadakat göstergesi.

## Ekranlar
`salon-paneli/`: AyarlarSadakat, MusteriKarti (sadakat bloğu), SadakatDuzelt, OdemeAlHediye; Ayarlar gezinmesinde "Sadakat kartı". `rezervasyon-sayfasi/`: Randevum. `musteri-uygulamasi/`: Paketler. Tasarım PR'ı #364.

## Alan modeli (Sales modülü)
- `LoyaltyProgram` (marka başına bir satır): `IsEnabled`, `StampTarget`, `RewardServiceId`, `EligibleScope` (`AllServices`, `SelectedServices`), `EligibleServiceIds`, `RewardValidityDays?`, `UpdatedByUserId`.
- `LoyaltyStampEntry` (defter): `BrandCustomerId`, `Kind` (`Earned`, `Adjusted`, `Converted`), `Delta` (+1, ±n, −hedef), `AppointmentId?`, `Reason?`, `ByUserId?`, `OccurredUtc`. Sayaç = Σ `Delta`. Bir randevuya en çok bir `Earned` (benzersiz indeks).
- `LoyaltyReward`: `BrandCustomerId`, `ServiceId`, `EarnedUtc`, `ExpiresOn?`, `Status` (`Available`, `Redeemed`, `Expired`), `RedeemedAppointmentItemId?`, `RedeemedUtc?`, `RedeemedByUserId?`.
- Hediye kalemi tahsilatta 0 ₺'lik `Payment(LoyaltyReward)` + randevu tahsisi olarak görünür (paketteki `PackageRedemption` gibi); kasa tablosunda "Hediye · 0 ₺", toplamlara tutar katmaz.

## Sözleşme
- `GET/PUT /manage/loyalty-program` (`manageGetLoyaltyProgram`, `manageUpdateLoyaltyProgram`; `settings.manage`).
- `GET /manage/customers/{id}/loyalty-card` (`manageGetCustomerLoyaltyCard`; `customer.view`): sayaç, hedef, hediye hizmet adı, kullanılabilir haklar. Kural hiç tanımlanmamışsa veya kapalıysa 200 ve `program: null`.
- `POST /manage/customers/{id}/loyalty-card/adjustments` (`manageAdjustCustomerLoyaltyCard`; `loyalty.adjust`): `{ direction: Add|Remove, count, reason }`.
- `manageCompleteAppointment` gövdesine `loyaltyRewardRedemption: { appointmentItemId, loyaltyRewardId }`; uymazsa 409 `loyalty_reward_unavailable`.
- `publicGetAppointmentByCode` yanıtına `loyaltyCard` (null olabilir); `meListPackages` yanıtına `loyaltyCards` (müşteri uygulaması Paketlerim, kayıtlı salonlardaki açık kartlar).

## Kabul kriterleri
1. **Kural:** Given `settings.manage` izni, When `manageUpdateLoyaltyProgram` hedef 10, hediye Fön, Tüm hizmetler, Süresiz, Then 200 ve `manageGetLoyaltyProgram` aynısını döner. Hedef 1 veya 51 → 400 `validation_failed`; başka markanın veya pasif hizmet → 400 `validation_failed`; "Seçili hizmetler" boş liste → 400 `validation_failed`. Şube yöneticisi ve personel → 403.
2. **Damga:** Given kural açık, When `CheckedIn` randevu tamamlanır, Then kartın sayacı 1 artar. Aynı randevu için ikinci damga yazılmaz. Gelmedi veya iptal edilen randevu damga vermez.
3. **Seçili hizmetler:** Given damga veren yalnız Boya, When yalnız Saç kesimi olan randevu tamamlanır, Then damga yok; Boya + Fön olan randevu → 1 damga.
4. **Hak doğumu:** Given hedef 10 ve sayaç 9, When randevu tamamlanır, Then sayaç 0 ve bir `Available` hak (hizmet Fön) doğar. Haklar birikir.
5. **Kasada kullanım:** Given Fön hakkı olan müşterinin Boya (1.250 ₺) + Fön (190 ₺) randevusu ve 200 ₺ kapora, When `loyaltyRewardRedemption` Fön kalemiyle tamamlanır, Then alınacak 1.050 ₺, Fön kalemi için prim kaydı yok, hak `Redeemed`, randevu 1 damga verir. Payments toplamı 1.240 ₺ ise 409 `payment_total_mismatch`.
6. **Uymayan hak:** hakkın hizmeti kalemle uyuşmuyorsa, hak başka müşterininse, `Redeemed` veya `Expired` ise, kalem paketten düşülüyorsa veya kural kapalıysa 409 `loyalty_reward_unavailable` ve hiçbir şey yazılmaz.
7. **Yalnız hediye:** Given tek kalemi Fön olan randevu hediyeyle tamamlanır, Then alınacak 0, payments boş, damga yok.
8. **Düzeltme:** When `manageAdjustCustomerLoyaltyCard` Add 3 "Kâğıt kart", Then sayaç 3 artar, kayıtta kullanıcı ve neden vardır, outbox'a satır düşmez. Remove sayaçtan fazla → 400 `validation_failed`; neden boş → 400 `validation_failed`; Personel → 403. Add ile hedef aşılırsa hak doğar.
9. **Kural değişikliği:** Given sayacı 7 olan kart, When hedef 6'ya düşürülür, Then kartta 1 hak ve sayaç 1; kural kapatılınca damga düşmez ve kart `program: null` döner, yeniden açılınca sayaç ve haklar yerindedir.
10. **Geçerlilik:** Given geçerlilik 90 gün, When hak doğar, Then `ExpiresOn` = gün + 90; saat ilerletilip iş çalışınca `Expired`.
11. **Birleştirme ve KVKK:** 5 + 7 damgalı iki kart (hedef 10) birleşince hayatta kalan kartta 1 hak ve sayaç 2; KVKK silmesinde defter ve haklar silinir.
12. **Müşteri yüzleri:** `publicGetAppointmentByCode` ve `meListPackages.loyaltyCards` sayaç, hedef, kalan randevu, hediye adı ve hakları döner; kural kapalıysa kart yoktur. Başka markanın kartı görünmez.
13. **Panel:** Ayarlar › Sadakat kartı kaydedilir; müşteri kartında blok ve "Düzelt" penceresi, düzeltme sonrası "Düzeltmeden sonra 9/10 damga" önizlemesi; OdemeAl'da hediye kutusu Fön satırını "Hediye · 0 ₺" yapar ve alınacak tutarı günceller.
14. **Mesaj yok:** damga, hak doğumu, düzeltme ve kullanım hiçbir bildirim (SMS, push, e-posta, uygulama içi) üretmez.

## İş planı (PR'lar)
1. Tasarım (#364).
2. Bu belge ve alan belgeleri (alan-modeli, sözlük, roller-yetkiler, sureler-ve-ayarlar, açık sorular).
3. Sözleşme: yukarıdaki uçlar ve alanlar → lint → generate.
4. API: `LoyaltyProgram` ve ayar uçları, `loyalty.adjust` izni (kriter 1).
5. API: defter, tamamlamada damga ve hak, kasada kullanım, prim muafiyeti (2–7).
6. API: kart okuma, düzeltme, kural değişikliğinde dönüşüm, geçerlilik işi, birleştirme ve KVKK katılımcıları, public ve me alanları, demo verisi (8–12, 14).
7. Salon paneli: Ayarlar › Sadakat kartı, müşteri kartı bloğu, Damgayı düzelt (13).
8. Salon paneli: OdemeAl hediye (13).
9. Rezervasyon sayfası Randevum; müşteri uygulaması Paketlerim (12).
10. Uçtan uca testler, tasarım karşılaştırması (açık + koyu), test sunucusuna dağıtım, yol haritası C6 durumu.

## Uçtan uca ve tasarım
- `web/salon-panel/e2e/sadakat.e2e.ts` (13), `ekranlar.e2e.ts`'e AyarlarSadakat, SadakatDuzelt, OdemeAlHediye; rezervasyon `randevum` testine sadakat kartı; Flutter `integration_test` Paketlerim.
- API: `LoyaltyCardTests` (alan; 2–4, 7, 9, 10), `LoyaltyProgramTests` ve `LoyaltyCompletionTests` (entegrasyon; 1, 5, 6, 8, 11, 12, 14).
- Tasarım karşılaştırması: `dilim-08-tasarim-karsilastirma.md`.

## Varsayımlar
1. **Tahsilat iptali:** tasarımdaki "Tamamlanan randevunun tahsilatı iptal edilirse damga geri alınır" kuralı için v1'de tetik yok: `Completed` son durumdur ve tahsilat iptali (`Voided`) ucu yoktur (durum-makinesi.md). Uç eklendiğinde damga aynı işlemde geri alınır; o zamana kadar yanlış tamamlama "Damgayı düzelt" ile düzeltilir.
2. **Hak geri alınmaz:** "Damga geri al" yalnız sayacı azaltır; doğmuş hak elle silinmez (yanlış doğan hak kullanılmadan bırakılır, geçerlilik seçiliyse düşer). Gerekirse ayrı tasarım.
3. **Kapalı kural:** kapalıyken hak kasada önerilmez (müşteri kartında da blok yok); haklar silinmez, yeniden açılınca kullanılabilir. Geçerlilik süresi kapalıyken de işler.
4. **Hedef sınırı:** 2–50 (`LoyaltyStampTargetMin`, `LoyaltyStampTargetMax`, platform varsayılanı); tasarımda sınır yok.
5. **Gün:** geçerlilik markanın saat dilimindeki güne göre hesaplanır (kural marka geneli; şube saat dilimleri v1'de aynı).
