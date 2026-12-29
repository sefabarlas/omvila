# Alan modeli

Bu belge OMVILA'nın varlıklarını, ilişkilerini ve değişmezlerini (invariant) tanımlar. Kod, veritabanı ve `contracts/openapi.yaml` bu belgeyle uyumlu olmak zorundadır. Bir alan eklemek veya anlamını değiştirmek için önce bu belge güncellenir (bkz. `docs/standartlar/tanim-bitti.md`).

İlgili belgeler:
- Durumlar ve geçişler: [durum-makinesi.md](durum-makinesi.md)
- Ayarlar, süreler, varsayılanlar: [sureler-ve-ayarlar.md](sureler-ve-ayarlar.md)
- Roller ve yetkiler: [roller-yetkiler.md](roller-yetkiler.md)
- Müsaitlik hesabı ve çakışma: [musaitlik.md](musaitlik.md)
- Ekran adı ↔ kod adı: [sozluk.md](sozluk.md)

## Kaynak ve öncelik

Bu model eski backend'in şemasından (`docs/referans/eski-veritabani-semasi.md`, 64 tablo) ve kurallarından (`docs/referans/eski-teknik-kurallar.md`) türetildi. Sonra Kasım 2026 kararlarıyla ve tasarım ekranlarıyla düzeltildi. Çelişkide öncelik sırası şöyledir:

1. `docs/urun/KARAR-GUNLUGU.md` ve `docs/urun/teslim-notlari.md`
2. Tasarım ekranları (`design/ekranlar/`)
3. Bu belge
4. Eski referans belgeler (yalnız iş kuralı ve alan adı fikri için; teknik tercihleri bağlayıcı değil)

Eski şemadan **bilerek ayrılan** noktalar bölüm sonundaki "Eski şemadan farklar" tablosundadır.

## Ortak kurallar (her varlık için)

| Konu | Kural |
|---|---|
| Kimlik | `Id: uuid`, uygulamada UUID v7 (`Guid.CreateVersion7()`) ile üretilir; zamana göre sıralıdır. |
| Kiracı | Markaya ait her tabloda `BrandId` vardır (başka tablodan türetilebilse bile). Bkz. ADR-0006. |
| Zaman damgası | Anlık zaman `Instant` → PostgreSQL `timestamptz`, adı `...Utc` ile biter (`StartUtc`, `CreatedUtc`). |
| Yerel takvim | Çalışma saatleri ve özel günler yerel saattir: `LocalTime` → `time`, `LocalDate` → `date`. Saat dilimi şubededir (`Branch.TimeZoneId`, varsayılan `Europe/Istanbul`). |
| Para | Kuruş cinsinden tamsayı: `...Minor: long` → `bigint`; yanında `CurrencyCode` (`TRY`). `decimal`/`money` para için kullanılmaz. Yüzde `decimal(5,2)`. |
| Denetim alanları | `CreatedUtc`, `CreatedByUserId?`, `UpdatedUtc?`, `UpdatedByUserId?`. Tabloda yazılmadıkça bu belgede tekrar edilmez. |
| Eşzamanlılık | Düzenlenebilir varlıklarda iyimser kilit: PostgreSQL `xmin` sütunu EF'de `IsRowVersion()` olarak eşlenir; API'de `ETag` / `If-Match`. |
| Silme | Fiziksel silme yoktur. `IsActive` veya `Status` kullanılır. Tek istisna KVKK anonimleştirmesidir (`Customer.AnonymizedUtc`). |
| Telefon | E.164 biçiminde saklanır (`+905321234567`). Tek bir `PhoneNumber` değer nesnesi normalleştirir; "0532 123 45 67", "5321234567", "+90 532 123 4567" aynı numaradır. |
| Enum | Veritabanında metin (`varchar` + CHECK) olarak saklanır, sayı olarak değil. API'de PascalCase metin. |

## Modüller

Backend modüler monolittir. Her modül kendi PostgreSQL şemasına (schema) sahiptir. Modüller birbirinin tablolarına doğrudan erişmez; yalnız diğer modülün `Contracts` projesindeki arayüzler ve olaylar üzerinden konuşur (bkz. `docs/mimari/mimari.md`).

| Modül | DB şeması | Sahip olduğu varlıklar |
|---|---|---|
| Identity | `identity` | User, Role, Permission, RolePermission, UserMembership, TermsAcceptance, OtpChallenge, RefreshToken, CustomerSession, TrustedDevice |
| Tenancy | `tenancy` | Brand, BrandSettings, Branch, BranchWorkingHours, WorkingHoursOverride, PublicHoliday, BranchTransferTime, Staff, StaffBranch, StaffWorkingHours, TimeOff, BrandBankAccount, BookingPageSettings |
| Catalog | `catalog` | Industry, ServiceTemplate, ServiceCategory, Service, ServiceStage, ServiceStaff, BranchServicePrice, ResourceType, Resource, ResourceDowntime, ServiceResourceRule |
| Customers | `customers` | Customer, BrandCustomer, Tag, BrandCustomerTag, ConsentRecord, CustomerSavedBrand, DataDeletionRequest, CustomerImport |
| Scheduling | `scheduling` | Appointment, AppointmentItem, AppointmentItemSegment, AppointmentItemResource, AppointmentSeries, AppointmentAccessCode, WaitlistEntry, WaitlistOffer, WalkInTicket, BranchQueueCounter |
| Sales | `sales` | Payment, PaymentAllocation, Package, PackageItem, CustomerPackage, CustomerPackageItem, PackageSessionUsage, CommissionEntry, CashDayClose, LoyaltyProgram, LoyaltyStampEntry, LoyaltyReward, GiftVoucher, GiftVoucherRedemption, Product, ProductStockMovement, StockCount, StockCountLine, ProductSale, ProductSaleLine, ProductReturn, ProductReturnLine |
| Reviews | `reviews` | Review, ReviewInvitation |
| Notifications | `notifications` | NotificationOutbox, InAppNotification, NotificationTemplate, BrandSmsSender, CreditTransaction, NotificationPreference, Device |
| Integrations | `integrations` | CalendarLink, AppointmentCalendarSync |
| Platform | `platform` | Plan, CreditPackage, Subscription, SubscriptionInvoice, PaymentNotice, PlatformBankTransaction, AuditLog, LaunchNotification, AppVersionPolicy, TrialCampaign |

Ortak altyapı tabloları (modül değil): `infra.job_runs` (zamanlanmış iş kayıtları), `infra.idempotency_keys`, `infra.outbox_events` (modüller arası olaylar).

```mermaid
erDiagram
  Brand ||--|| BrandSettings : has
  Brand ||--o{ Branch : has
  Brand ||--o{ Staff : employs
  Staff ||--o{ StaffBranch : "works at"
  Branch ||--o{ StaffBranch : ""
  Brand ||--o{ Service : offers
  Service ||--o{ ServiceStage : "split into"
  Service ||--o{ ServiceStaff : "performed by"
  Customer ||--o{ BrandCustomer : "is customer of"
  Brand ||--o{ BrandCustomer : ""
  Appointment ||--|{ AppointmentItem : contains
  AppointmentItem ||--|{ AppointmentItemSegment : "occupies"
  AppointmentItem ||--o{ AppointmentItemResource : "uses"
  Customer ||--o{ Appointment : books
  Payment ||--|{ PaymentAllocation : "split into"
  CustomerPackage ||--|{ CustomerPackageItem : ""
  CustomerPackageItem ||--o{ PackageSessionUsage : "consumed by"
  Brand ||--o| Subscription : ""
```

---

## Identity

Üç tür oturum vardır ve birbirine karışmaz: **salon kullanıcısı** (`User` + markadaki rolleri), **platform kullanıcısı** (`User.PlatformRole` dolu) ve **müşteri** (`Customer`, User değildir). Her birinin JWT'si ayrı `aud` (audience) taşır: `manage`, `admin`, `me`. Rezervasyon sayfasının kısa ömürlü doğrulama jetonu `public-booking` audience'ıdır.

### User
Salon çalışanı veya OMVILA ekibi. Giriş yalnız telefon + SMS koduyla yapılır; şifre yoktur.

| Alan | Tip | Not |
|---|---|---|
| PhoneE164 | string | UNIQUE |
| FullName | string(120)? | Görünen ad (kenar menü, hesap menüsü, avatar baş harfleri). İşletme sahibinde kaynak kayıt ekranındaki "Adınız soyadınız" (`ownerFullName`, zorunlu), personelde davetteki ad. Kurallar aşağıda. T-130'dan önce açılmış sahip hesaplarında boş olabilir (o zaman kenar menüde marka adı görünür) |
| Email | string(160)? | |
| LanguageCode | string(5) | `tr` |
| PlatformRole | enum? | `PlatformAdmin`, `PlatformSupport`, `PlatformFinance`; doluysa platform kullanıcısıdır; aynı kullanıcı marka üyesi de olabilir, oturumlar ayrı audience'tır (T-128) |
| IsActive | bool | |
| LastLoginUtc | Instant? | |

**Ad soyad kuralları (T-130, kayıt):** tek alan ve tek değerdir, ad ve soyad ayrı saklanmaz. Baştaki ve sondaki boşluk kırpılır, aradaki çoklu boşluk teke iner (NFC); sınırlar bu hâle uygulanır: 2–120 karakter; Latin harfleri (Türkçe harfler dahil), kesme işareti (`'`, `’`), tire ve boşluk; harfle başlar; rakam ve başka işaret kabul edilmez. Kural sözleşmede (`SignupRequest.ownerFullName`: `minLength`, `maxLength`, `pattern`), sunucuda (`PersonName`) ve panelde (`personNameError`) aynıdır. Ad, SMS kodu doğrulanana kadar yalnız kayıt formunda bekler (sunucuda bekleyen kayıt satırı yoktur; `signupToken` yalnız doğrulanmış telefonu taşır); hesap kayıt isteğiyle oluşurken aynı transaction'da `User.FullName`'e ve sahibin `Staff.FullName`'ine yazılır. Sonradan personel kaydından değişen ad `Staff.FullName`'dir; `User.FullName` kayıttaki değerde kalır. Ad kişisel veridir: günlüğe ve hata izine yazılmaz ([guvenlik-kvkk.md](../standartlar/guvenlik-kvkk.md)).

### Role, Permission, RolePermission
- `Role`: sistem rolleri `Owner`, `BranchManager`, `Staff` (`IsSystem = true`, `BrandId = null`). v1'de markaya özel rol yoktur.
- `Permission`: `Code` (ör. `appointment.approve`), `Category`. Tam liste ve matris: [roller-yetkiler.md](roller-yetkiler.md).

### UserMembership
Kullanıcının bir markadaki rolü. (Eski adı `UserRole`.)

| Alan | Tip | Not |
|---|---|---|
| UserId, BrandId, RoleId | uuid | |
| BranchIds | uuid[] | Boş = tüm şubeler (Owner her zaman boş). BranchManager ve Staff için şube kapsamı (bir veya birden çok şube; sözleşme `membership.branchIds`) |
| StaffId | uuid? | Bağlı personel kaydı (jeton iddiası `staff_id`) |
| Status | enum | `Invited`, `Active`, `Disabled` ("Davet gönderildi" rozeti) |

Değişmezler: bir kullanıcının bir markada en fazla bir `Owner` üyeliği vardır. Her markada en az bir aktif `Owner` bulunur.
**Hesabı sil (R1):** sahip olmayan kullanıcı OMVILA İşletme'den kendi hesabını doğrulama koduyla siler: üyelik `Disabled` olur, bütün oturumları ve uygulama cihazları kapanır; platform rolü yoksa `User` anonimleşir (`PhoneE164` → `+000…{id hash}`, `FullName` boş, `IsActive = false`), böylece aynı numara sonradan yeni hesap açabilir. Personel kaydı (`Staff`) ve iş kayıtları salona aittir, değişmez. Sahip bu yolu kullanamaz (son sahip kuralı); işletmeyi kapatma talebi gönderir (`BrandClosureRequest`). v1'de bir kullanıcı yalnız bir markaya üye olabilir (çoklu marka hesabı v2).

### OtpChallenge
SMS doğrulama kodu. (Eski adı `OtpCode`.)

| Alan | Tip | Not |
|---|---|---|
| PhoneE164 | string | |
| Purpose | enum | `ManageLogin`, `ManageSignup`, `CustomerLogin`, `PublicBooking`, `AccountDeletion` (müşterinin hesabı silmesi; salon kullanıcısının Hesabı sil'i ve sahibin kapatma talebi de bu amacı kullanır) |
| CodeHash | string | Kod düz metin saklanmaz (HMAC-SHA256) |
| ExpiresUtc | Instant | |
| AttemptCount | int | Sınır aşılınca kilitlenir (bkz. süreler) |
| ConsumedUtc | Instant? | Tek kullanımlık |
| Delivered | bool | SMS gönderildi mi; platform girişinde platform kullanıcısı olmayan numarada false. Telefonun saatlik sınırına yalnız true olanlar sayılır |

### RefreshToken / CustomerSession
Yenileme jetonu; yalnız hash'i saklanır. Her kullanımda döndürülür (rotation). Eski jeton yeniden kullanılırsa o zincirdeki tüm jetonlar iptal edilir. `RefreshToken.UserId` salon/platform içindir, `CustomerSession.CustomerId` müşteri içindir (uygulamada ikisi aynı `identity.refresh_tokens` tablosunda, `Audience` = `manage`/`me` ile ayrılır; me satırında `UserId` müşteri kimliğidir, T-103). Ortak alanlar: `TokenHash` (UNIQUE), `FamilyId`, `ExpiresUtc`, `RevokedUtc?`, `DeviceLabel?`, `RememberDevice: bool` (panelde "Bu bilgisayarda 30 gün hatırla").

### TermsAcceptance
Salon kullanıcısının kullanım koşulları ve aydınlatma metni onayı: `UserId`, `DocumentType` (`TermsOfUse`, `PrivacyNotice`), `DocumentVersion`, `AcceptedUtc`, `IpAddress?`. Kayıtta zorunludur; yeni sürüm yayınlanınca girişte yeniden istenir.

### TrustedDevice
Rezervasyon sayfasında bir telefon bir kez doğrulandıktan sonra aynı tarayıcıdan tekrar randevuda kod istenmez. Alanlar: `PhoneE164`, `TokenHash` (çerezde saklanan rastgele değerin hash'i), `ExpiresUtc`, `LastUsedUtc`.

### Device
Push bildirimi için cihaz kaydı. Hem müşteri hem işletme uygulaması kullanır. Notifications modülündedir (gönderim işi cihazları okur; T-66). İşletme cihazı kaydedildiği markanın kiracı bağlamındadır (`BrandId`, RLS); müşteri cihazı markasızdır (`BrandId` boş) ve müşterinin kendi bağlamında görünür (T-103); ayrıca `AppVersion`, `CreatedUtc`.

| Alan | Tip | Not |
|---|---|---|
| OwnerType | enum | `Customer`, `User` |
| OwnerId | uuid | |
| App | enum | `Customer`, `Business` |
| Platform | enum | `iOS`, `Android` |
| PushToken | string | Aktif kayıtlar arasında UNIQUE |
| IsActive | bool | Sağlayıcı "geçersiz jeton" derse `false` |
| LastSeenUtc | Instant | |

---

## Tenancy

### Brand (Marka)
Kiracı (tenant). Platform panelinde "Marka", salon tarafında "İşletme" diye görünür.

| Alan | Tip | Not |
|---|---|---|
| Name | string(160) | "Kuaför Defne" |
| Slug | string(120) | UNIQUE; rezervasyon adresi `omvila.com.tr/{slug}` |
| IndustryId | uuid | Kayıt ekranındaki "Ne tür bir işletme?" |
| Status | enum | `Onboarding`, `Active`, `Suspended`, `Archived` ([durum-makinesi.md § 10](durum-makinesi.md)) |
| SuspendedUtc | Instant? | Askıya alındığı an; yalnız `Suspended`'da dolu (T-189) |
| StatusBeforeSuspension | enum? | `Onboarding` / `Active`; yeniden açılınca dönülecek durum |
| MessageToBrand | string(300)? | Salona yazılan not; salon tarafında yalnız Owner görür. İç neden, askıya alan ve bildirim seçimi burada değil `AuditLog`'dadır |
| ShortDescription | string(160)? | Rezervasyon sayfasında görünür |
| About | string(2000)? | |
| LogoUrl | string? | En az 400×400 |
| Gallery | `GalleryPhoto[]` (jsonb) | Salon galerisi, gösterim sırasıyla; her biri `Id` + `Url`. En fazla `GalleryMaxPhotos` (T-165) |
| Phone, Email, Instagram, Website | string? | İletişim |
| LegalName, TaxOffice, TaxNumber | string? | OMVILA'nın keseceği abonelik faturası için |
| DefaultCurrencyCode | char(3) | `TRY` |

Değişmez: `Slug` küçük harf, `[a-z0-9-]`, 3–60 karakter. Değiştirilirse eski bağlantı 30 gün yönlendirilir (`BrandSlugHistory`, Tenancy içinde küçük tablo).

### BrandSuspension
Markanın her askı süresi (T-189). Marka açılınca `Brand.SuspendedUtc` boşaldığı için geçmiş süreler burada kalır; `MarkNoShows` ve abonelik süresi bunu okur. Not ve iç neden burada tutulmaz.

| Alan | Tip | Not |
|---|---|---|
| Id | uuid v7 | |
| BrandId | uuid | FK; markada tek süren askı (kısmi UNIQUE) |
| SuspendedUtc | Instant | Askıya alındığı an |
| EndedUtc | Instant? | Yeniden açıldığı veya arşivlendiği an; süren askıda null |

### BrandSettings
Markanın davranış ayarları. Her alanın anlamı, varsayılanı ve ekrandaki yeri: [sureler-ve-ayarlar.md](sureler-ve-ayarlar.md). Ayarlar tek satırdır (`BrandId` PK) ve `xmin` ile korunur.

### BookingPageSettings
Rezervasyon sayfası görünümü ("Ayarlar → Rezervasyon sayfası"): `CoverColorToken` (`petrol`/`mercan`/`kum`), `ShowReviews`, `ShowPrices`, `PreAppointmentNote` (onay ekranında ve onay SMS'i altında gösterilir).

### BrandBankAccount
Kaporanın gönderileceği salon hesabı ("Ayarlar → Kapora ve IBAN"). **OMVILA bu hesaba para göndermez veya hesaptan para çekmez; yalnız müşteriye gösterir.**

| Alan | Tip | Not |
|---|---|---|
| AccountHolderName | string(120) | Müşterinin bankasında görünecek ad; salon sahibi veya şirket |
| BankName | string(80) | |
| IbanEncrypted | bytes | Uygulama düzeyinde şifreli (bkz. güvenlik) |
| IbanLast4 | string(4) | Listelerde maskeli gösterim için |
| TransferCodePrefix | string(5) | Varsayılan `OMV` |
| TransferWindowMinutes | int | 60 / 120 / 240; varsayılan 120 |
| IsActive | bool | |

Değişmez: aktif `BrandBankAccount` yoksa hiçbir hizmete kapora konamaz ve kapora politikası `None` olarak davranır ("Kapora alınamaz" durum deseni).

### Branch (Şube)

| Alan | Tip | Not |
|---|---|---|
| Name | string(120) | "Kadıköy" |
| Slug | string(120) | Marka içinde UNIQUE |
| AddressLine, District, City, PostalCode, CountryCode | string | |
| Latitude, Longitude | decimal(9,6)? | "Yol tarifi" |
| Phone, Email | string? | "Salonu ara" |
| TimeZoneId | string | IANA; varsayılan `Europe/Istanbul` |
| SlotIntervalMinutes | int? | `null` → `BrandSettings.SlotIntervalMinutes` |
| IsActive | bool | |

### BranchWorkingHours
Şubenin haftalık saatleri; günde birden çok aralık olabilir (öğle arası).
Alanlar: `BranchId`, `DayOfWeek` (ISO 1=Pazartesi … 7=Pazar), `StartTime`, `EndTime` (yerel), `EffectiveFrom?`, `EffectiveTo?`.
Değişmez: aynı gün içindeki aralıklar örtüşmez; `StartTime ≠ EndTime`. `EndTime ≤ StartTime` aralığın gece yarısını aşıp ertesi gün `EndTime`'da bittiğini gösterir; ertesi gün bitişi en geç `OvernightLatestEnd` ve taşan kısım ertesi günün aralıklarıyla örtüşmez ([musaitlik.md § Gece yarısını aşan aralık](musaitlik.md), T-163). Aynı kural `StaffWorkingHours` ve `WorkingHoursOverride` aralıkları için geçerlidir.

### WorkingHoursOverride (Özel gün)
Belirli bir tarih için şube **veya** personel saatini ezer: kapalı gün, kısa gün, "Yalnızca bu gün için aç".
Alanlar: `Date`, `BranchId?` XOR `StaffBranchId?`, `IsClosed`, `StartTime?`, `EndTime?`, `Note?`, `Kind` (`Holiday`, `Closure`, `ExtraOpening`, `ShortDay`).
Ekranda "Kapalı günler" listesi: "Her pazar · Haftalık" haftalık saatlerden, "1 Ocak · Tek gün" ve "Ramazan Bayramı · 3 gün" bu tablodan gelir.

### PublicHoliday
Ülke tatilleri (`CountryCode`, `Date`, `IsHalfDay`, `Name`). Platform yönetir. Şube "Resmi tatil · kapalı" önerisini kabul ederse `WorkingHoursOverride` üretilir; tatil kendiliğinden kapatmaz.

### BranchTransferTime
Personelin iki şube arasında geçiş süresi (`FromBranchId`, `ToBranchId`, `Minutes`). Tanımlı değilse `BrandSettings.DefaultBranchTransferMinutes` (30) kullanılır.

### Staff (Personel)

| Alan | Tip | Not |
|---|---|---|
| UserId | uuid? | Uygulamaya giriş yapacaksa; UNIQUE |
| FullName | string(120) | |
| DisplayName | string(120)? | Rezervasyon sayfasında görünen ad |
| Title | string(60)? | "Renk uzmanı", "Kurucu · kuaför" |
| Bio | string(1000)? | |
| PhotoUrl | string? | |
| CalendarColor | string(7) | Tasarımdaki 7 renkten biri; yalnız takvim başlığındaki avatar halkasında kullanılır |
| ServiceCommissionPercent | decimal(5,2) | "Hizmet primi" |
| SaleCommissionPercent | decimal(5,2) | "Paket satış primi" |
| IsBookableOnline | bool | "Online randevuya açık" |
| EmploymentStartOn, EmploymentEndOn | LocalDate? | |
| IsActive | bool | |

### StaffBranch
Personelin çalıştığı şubeler (`StaffId`, `BranchId`, `IsPrimary`, `IsActive`). UNIQUE (`StaffId`, `BranchId`).

### StaffWorkingHours
Personelin bir şubedeki haftalık saatleri (`StaffBranchId`, `DayOfWeek`, `StartTime`, `EndTime`, `EffectiveFrom?`, `EffectiveTo?`). "Mola 13:00–13:45" ayrı aralık olarak değil, iki çalışma aralığı olarak saklanır (10:00–13:00, 13:45–19:00). Arayüz molayı ikisinin arasından türetir.
Değişmez: bir personelin farklı şubelerdeki aralıkları aynı anda örtüşemez.

### TimeOff (İzin)
`StaffId`, `StartUtc`, `EndUtc`, `Type` (`Leave`, `Break`, `Training`, `Sick`, `Other`), `IsAllDay`, `Note?`.
İzin tüm şubelerde geçerlidir. Var olan randevuların üstüne izin eklenebilir; arayüz etkilenen randevu sayısını gösterir ("Bu tarihlerde Defne'nin 5 randevusu var") ve izni kaydettikten sonra o randevulara yönlendirir. İzin randevuları otomatik iptal **etmez**.

---

## Catalog

### Industry, ServiceTemplate
`Industry` platformun sektör listesidir (`Code`: `barber`, `hair_salon`, `beauty`, `spa`, `nail`, `dietitian`, `tattoo`, `pet_grooming`, `personal_training`, `tutoring`, `photography`, `consulting`, `other`). `ServiceTemplate` sektöre göre hazır hizmet listesidir ("Hizmetler sektör hazır listesiyle başlamayı önerir"). Şablondan hizmet kopyalanır; kopyadan sonra bağı yoktur.

### ServiceCategory
Rezervasyon sayfasındaki sekmeler ve panel listesindeki gruplar (Saç, Renk, Bakım, Tırnak). Alanlar: `Name`, `SortOrder`, `IsActive`. Marka içinde ad UNIQUE.

### Service (Hizmet)

| Alan | Tip | Not |
|---|---|---|
| CategoryId | uuid | |
| Name | string(120) | Marka içinde aktifler arasında UNIQUE |
| Description | string(1000)? | "Uzunluğa göre değişir, prova dahil" |
| DurationMinutes | int | Aşamalar varsa aşama sürelerinin toplamı (türetilmiş, saklanır) |
| BasePriceMinor | long | |
| PriceDisplay | enum | `Fixed` ("450 ₺"), `StartingFrom` ("1.800 ₺'den") |
| BufferBeforeMinutes, BufferAfterMinutes | int | "Tampon süre"; personel meşgul sayılır |
| DepositMode | enum | `Inherit` (marka politikası), `Always`, `Never` |
| DepositAmountMinor | long? | `DepositPercent` ile XOR |
| DepositPercent | decimal(5,2)? | |
| RequiresApproval | bool? | `null` = marka ayarı |
| IsOnlineBookable | bool | "Online randevuya açık" |
| MinNoticeMinutes | int? | `null` = marka ayarı |
| MaxAdvanceDays | int? | `null` = marka ayarı |
| MinDaysBetweenSessions | int? | Paketli seanslar için |
| SortOrder | int | |
| IsActive | bool | |

Değişmezler: `DepositMode = Always` ise tutar veya yüzde dolu olmalıdır. Kapora tutarı hizmet fiyatını aşamaz. Fiyatı `StartingFrom` olan hizmette yüzde kapora en düşük fiyattan hesaplanır.

Geçmiş: hizmet, fiyat ve paket değişiklikleri randevuya fiyat kopyalandığı için geçmişi bozmaz. Ayrıca "kim neyi ne zaman değiştirdi" `AuditLog`'a yazılır. Eski şemadaki temporal tablolar yoktur.

**Pasifleştirme (B8, T-193):** yalnız `BranchScope.All` yetkisi hizmeti pasifleştirir (`IsActive = false`) ve etkinleştirir; silme yoktur.
- **Görünürlük:** pasif hizmet yeni randevuda, kapıda sırada, yeni bekleme kaydında ve rezervasyon sayfasında görünmez. Geçmiş randevular, tahsilat ve primler değişmez.
- **Var olan randevu** yerinde kalır; saatini salon da müşteri de değiştirebilir. Çakışma ve çalışma saati denetimi aynıdır.
- **Tekrarlayan randevu** serisine yeni tarih eklenmez, eklenmiş olanlar kalır. Bekleme listesinde bu hizmet için saat önerilmez; kayıt adıyla durur. Daha önce gönderilmiş teklif hizmetin adı ve fiyatıyla görünür, kabul edilemez.
- **Engel:** hizmet satıştaki bir pakette, müşterilerin kullanılabilir paketlerindeki kalan seanslarda veya açık sadakat kartının hediyesinde (hediye hizmeti ya da kullanılmamış hediye hakkı) kullanılıyorsa pasifleştirilemez: 409 `service_in_use`. Süresi geçmiş paket ve hak sayılmaz. Yalnız damga veren hizmet engel değildir.
- **Etkinleştirme** fiyat, şube fiyatları, personel (özel süre, ek ücret, prim) ve aşamaları geri getirir. Aynı adlı etkin hizmet varsa `name: already_exists`; "Her zaman iste" kaporası IBAN ister.
- Pasif hizmet personelin hizmet listesinde görünmez; liste kaydedilince bağı korunur. Hizmetin personelinden biri sonradan pasifleştirildiyse hizmet yine kaydedilir.

### ServiceStage (Aşama)
Bekleme dilimli hizmetler için ("Uygulama 45 dk · Bekleme 40 dk · Yıkama ve fön 35 dk").
Alanlar: `ServiceId`, `SeqNo`, `Name`, `DurationMinutes`, `StaffBusy` (bekleme aşamasında `false`).
Aşaması olmayan hizmet tek örtük aşamalıdır (`StaffBusy = true`, süre = `DurationMinutes`).

### ServiceStaff
Hizmeti kim veriyor ("Kimler veriyor?") ve personele özel fark: `ServiceId`, `StaffId`, `DurationOverrideMinutes?` ("75 dk (özel)"), `SurchargeMinor` ("+200 ₺"), `CommissionPercentOverride?`, `IsActive`.
Değişmez: hizmeti veren aktif personel yoksa hizmet online seçilemez.

### BranchServicePrice
Şubeye özel fiyat veya süre ("Fiyatlar Kadıköy şubesi için. Nişantaşı'nda farklı fiyat tanımlıysa o şubeyi seçince görünür"): `BranchId`, `ServiceId`, `PriceMinor`, `DurationOverrideMinutes?`, `IsAvailable` (hizmet bu şubede verilmiyorsa `false`).

**Fiyat ve süre çözümü** (randevu oluşurken bir kez hesaplanır ve kaleme kopyalanır):
- Fiyat = `BranchServicePrice.PriceMinor` ?? `Service.BasePriceMinor`, + `ServiceStaff.SurchargeMinor`
- Süre = `ServiceStaff.DurationOverrideMinutes` ?? `BranchServicePrice.DurationOverrideMinutes` ?? `Service.DurationMinutes`. Aşamalı hizmette süre farkı **son personel-meşgul aşamaya** eklenir veya çıkarılır.

### ResourceType, Resource, ResourceDowntime, ServiceResourceRule
Oda ve cihaz ("Oda veya cihaz: Boya odası").
- `ResourceType`: `Name`, `IsExclusive` (aynı anda tek kullanım).
- `Resource`: `BranchId`, `ResourceTypeId`, `Name`, `Capacity` (≥1), `IsActive`.
- `ResourceDowntime`: `ResourceId`, `StartUtc`, `EndUtc`, `Note`.
- `ServiceResourceRule`: hizmet hangi aşamalarda hangi kaynak türünden kaç adet ister (`ServiceId`, `ResourceTypeId`, `Quantity`, `StageSeqFrom?`, `StageSeqTo?`). `null` = tüm aşamalar.

### Package, PackageItem (Paket tanımı)
`Package`: `Name`, `PriceMinor`, `ValidityDays` (geçerlilik), `IsAvailableAllBranches` ("Bütün şubelerde kullanılabilir"), `IsTransferable`, `IsActive`.
`PackageItem`: `PackageId`, `ServiceId`, `SessionCount`.
Paket satış primi personelin `SaleCommissionPercent`'inden gelir. "Paket oluştur" ekranındaki "Satış primi %10" pakete özel bir ezme değeridir: `Package.SaleCommissionPercentOverride?`.
Paket tanımı Sales modülündedir (`sales.packages`, `sales.package_items`): tanım, satış, seans defteri ve üst kartlar tek modülde; hizmet adları Catalog'dan okunur (T-95). `IsTransferable` ("Başka müşteriye devredilebilir", varsayılan kapalı) satışta müşteri paketine kopyalanır; tanım sonradan değişse satılmış paket değişmez (T-164).

---

## Customers

### Customer (global kişi)
Telefonla tanınan gerçek kişi. Bir markaya ait **değildir**. Markalar bu kaydın tamamını görmez; yalnız kendi `BrandCustomer` kaydını ve randevu için gereken ad/telefonu görür.

| Alan | Tip | Not |
|---|---|---|
| PhoneE164 | string | UNIQUE |
| FullName | string(120) | Müşterinin kendi verdiği ad |
| Email | string(160)? | |
| BirthYear | int? | Yalnız yıl; tam doğum tarihi tutulmaz |
| Gender | enum? | `Female`, `Male`, `Unspecified` |
| LanguageCode | string(5) | |
| IsVerified | bool | En az bir kez OTP ile doğrulandı |
| HasAppAccount | bool | Müşteri uygulamasına giriş yaptı |
| MergedIntoId | uuid? | Birleştirildiyse hedef kayıt |
| AnonymizedUtc | Instant? | KVKK silmesi yapıldıysa |

### BrandCustomer (markanın müşterisi)
Salon panelindeki "Müşteri". Not, etiket ve sayaçlar buradadır; başka marka görmez.

| Alan | Tip | Not |
|---|---|---|
| BrandId, CustomerId | uuid | UNIQUE (BrandId, CustomerId) |
| DisplayName | string(120)? | Salonun kendi yazdığı ad (müşterinin adından farklı olabilir) |
| Notes | string? | Serbest metin; **sağlık bilgisi yazılmaz** (arayüz uyarır) |
| Source | enum | `Online`, `Panel`, `Phone`, `WalkIn`, `Import` ("İlk kanal") |
| PreferredStaffId | uuid? | "Tercih ettiği" |
| FirstVisitOn, LastVisitOn | LocalDate? | Türetilmiş, saklanır |
| VisitCount, CancelCount, NoShowCount | int | Türetilmiş sayaçlar; olaylarla güncellenir |
| TotalSpentMinor | long | Tamamlanan randevulardan |
| UsualVisitIntervalDays | int? | Türetilmiş, saklanır: "olağan aralık" (C1; sureler-ve-ayarlar.md § Tekrar randevu). Olaylarla yeniden hesaplanır |
| RebookCalledUtc, RebookCalledByUserId | Instant?, uuid? | Salonun "Arandı" işareti (C1) |
| IsBlocked | bool | Engellenen müşteri online randevu alamaz |
| BlockReason | string? | |

"Riskli müşteri" bir alan değil, türetilmiş bir durumdur: `NoShowCount >= BrandSettings.RiskyCustomerNoShowThreshold`.
Panel filtreleri ("Düzenli", "Yeni", "Paketi olan", "Gelmeme riski", "Tekrar zamanı", "60+ gündür gelmeyen") sorgu kurallarıdır; tanımları [sozluk.md](sozluk.md) içindedir.

### Tag, BrandCustomerTag
Markaya özel etiketler ("Düzenli", "Ürün tercihi var"). Sistem etiketleri (Düzenli, Yeni, Paketli, 2 kez gelmedi) saklanmaz, hesaplanır; sıra bu sıradır. "Paketli": Active ve kalan seansı olan en az bir paket (Sales'ten, T-137). `Tag` yalnız salonun elle eklediği etiketlerdir.

### ConsentRecord (Rıza kaydı)
Her rıza veya geri çekme bir satırdır; güncellenmez, yeni satır eklenir.

| Alan | Tip | Not |
|---|---|---|
| CustomerId | uuid | |
| BrandId | uuid? | Kampanya izni markaya özeldir; aydınlatma metni okundu bilgisi marka bazlıdır |
| ConsentType | enum | `PrivacyNoticeAcknowledged` (aydınlatma metni okundu), `MarketingSms`, `MarketingEmail`, `MarketingPush`, `WhatsAppMessages` (randevu mesajı kanal tercihi, K3: verildi = WhatsApp, verilmedi = SMS; kayıt yoksa WhatsApp; açık rıza değildir) |
| IsGranted | bool | |
| DocumentVersion | string(20) | Aydınlatma metni sürümü |
| Channel | enum | `Web`, `CustomerApp`, `BusinessApp`, `Panel`, `Import` |
| IpAddress | string? | |
| OccurredUtc | Instant | |

Kural: randevu bildirimleri (onay, hatırlatma, değişiklik) işlem mesajıdır, rızaya bağlı değildir ve müşteri tarafından kapatılamaz. Kampanya mesajı göndermeden önce son `Marketing*` kaydı `IsGranted = true` olmalı **ve** İYS kontrolü geçmelidir.
Salon panelden müşteri eklerken kampanya iznini işaretleyemez ("Kampanya mesajı izni müşteriden alınır").

### CustomerSavedBrand
Müşteri uygulamasında QR veya bağlantıyla eklenen salon. `BrandCustomer` **oluşturmaz**; salon, randevu almamış birini müşteri listesinde görmez. Alanlar: `CustomerId`, `BrandId`, `AddedUtc`, `Source` (`Qr`, `Link`, `Booking`).

### DataDeletionRequest (KVKK silme talebi)
`CustomerId`, `BrandId?` (`null` = müşterinin kendi hesabını tümden silmesi), `RequestedVia` (`CustomerApp`, `Panel`), `Status` (`Pending`, `Completed`, `Rejected`), `DueOn` (30 gün), `CompletedUtc?`.
Anonimleştirme kuralı: ad, telefon, e-posta, notlar maskelenir veya silinir. Randevu, ödeme ve prim kayıtları anonim olarak kalır (yasal saklama). Yaklaşan randevular iptal edilir (iptal nedeni `AccountDeleted`). Aktif paket varsa arayüz önce uyarır.

### CustomerImport
CSV içe aktarma işi: `FileName`, `TotalRows`, `ToCreate`, `ToMerge`, `InvalidRows`, `Status` (`Previewed`, `Committed`, `Failed`), `SendInfoSms` (içe aktarılanlara randevu bilgilendirme SMS'leri gönderilsin mi), hata raporu.

### Birleştirme
"Kayıtları birleştir" marka içinde iki `BrandCustomer`'ı birleştirir (randevular, paketler, ödemeler ve isteğe bağlı notlar hedefe taşınır). Kaynak kayıt arşivlenir. İki farklı telefon iki farklı `Customer` ise global kayıtlar birleştirilmez; yalnız markadaki görünüm birleşir (`BrandCustomer.MergedIntoId`). Global `Customer.MergedIntoId` yalnız platform desteğiyle kullanılır.

---

## Scheduling

### Appointment (Randevu, kap)

| Alan | Tip | Not |
|---|---|---|
| BranchId | uuid | |
| CustomerId | uuid | Global `Customer`; marka görünümü `BrandCustomer` üzerinden |
| BrandCustomerId | uuid | Randevu oluşunca yoksa oluşturulur |
| Status | enum | Bkz. [durum-makinesi.md](durum-makinesi.md) |
| Channel | enum | `Online`, `Panel`, `Phone`, `WalkIn` ("Nasıl geldi?") |
| ClientApp | enum? | `BookingPage`, `CustomerApp`, `BusinessApp`, `Panel` (analitik) |
| StartUtc, EndUtc | Instant | Kalemlerden türetilen özet; kalem değişince güncellenir |
| TotalAmountMinor | long | Kalem fiyatları − indirim |
| CurrencyCode | char(3) | |
| CustomerNote | string(500)? | "Salona notunuz" |
| StaffNote | string(1000)? | Yalnız salon görür |
| HoldExpiresUtc | Instant? | Yalnız `PendingApproval`'da dolu |
| HoldReason | enum? | `Approval`, `Deposit`, `ApprovalAndDeposit` |
| SeriesId | uuid? | Tekrarlayan randevu |
| RemindersSent | int[] | Gönderilen hatırlatma ofsetleri (dakika) |
| ConfirmedUtc, CheckedInUtc, CompletedUtc, NoShowUtc | Instant? | |
| CancelledUtc | Instant? | |
| CancelledBy | enum? | `Customer`, `Salon`, `System` |
| CancelledByUserId | uuid? | |
| CancellationReason | enum? | Bkz. aşağıda |
| CancellationNote | string(300)? | Müşterinin "Diğer" açıklaması |

**Kapora alanları** (kapora istenen randevuda):

| Alan | Tip | Not |
|---|---|---|
| DepositRequiredMinor | long? | İstenen tutar; `null` = kapora yok |
| DepositTransferCode | string(12)? | `OMV-7K2X`; marka içinde UNIQUE, karışmayan harflerle (0/O, 1/I yok) |
| DepositCustomerReportedUtc | Instant? | Müşteri "Havaleyi yaptım, salona bildir" dedi |
| DepositReceivedUtc | Instant? | Salon "Kapora geldi" dedi |
| DepositReceivedByUserId | uuid? | |
| DepositPaymentId | uuid? | Kapora geldi denince oluşan `Payment` |
| DepositWaivedUtc | Instant? | Salon "Kaporasız onayla" dedi (A2); kapora istenmiyor olarak kaydedilir, `Payment` oluşmaz |
| DepositWaivedByUserId | uuid? | |

"Kapora bekleniyor" bir durum değildir: `Status = PendingApproval AND DepositRequiredMinor IS NOT NULL AND DepositReceivedUtc IS NULL`. API bunu `displayStatus = DepositPending` olarak hesaplayıp verir.

**İptal nedenleri** (`CancellationReason`):
- Müşteri: `PlanChanged` (Planım değişti), `Sick` (Hastayım), `WantsDifferentTime` (Başka saat istiyorum), `Other` (Diğer; not zorunlu)
- Salon: `CustomerRequested` (Müşteri istedi), `StaffUnavailable`, `DeclinedBySalon` (onay bekleyen talep reddedildi), `Other`
- Sistem: `ApprovalExpired`, `DepositNotReceived`, `AccountDeleted`, `BrandReadOnly`

Müşteriye gösterilen metin her durumda "iptal"dir; "reddedildi" yazılmaz.

### AppointmentItem (Kalem)
Randevudaki her hizmet bir kalemdir ve kendi personeli, saati ve fiyatı vardır.

| Alan | Tip | Not |
|---|---|---|
| AppointmentId | uuid | |
| SeqNo | int | |
| ServiceId | uuid | |
| StaffId | uuid? | Kalem bazında; `null` yalnız personelsiz hizmette (ör. yalnız cihaz) |
| StartUtc, EndUtc | Instant | |
| PriceMinor | long | Oluşturma anında kopyalanan fiyat (şube fiyatı dahil) |
| StaffSurchargeMinor | long | Kopya |
| DiscountMinor | long | |
| CustomerPackageItemId | uuid? | Paketten düşülüyorsa |
| Status | enum | `Active`, `Completed`, `Cancelled` |
| ServiceNameSnapshot | string | Hizmet adı sonradan değişse de geçmişte doğru görünsün |

Değişmezler:
- Kalemler zaman sırasına göredir; ardışık kalemler arasında boşluk olabilir (farklı personel) ama bir randevunun kalemleri aynı şubededir.
- Paketten düşülen kalemde `PriceMinor` yine yazılır, tahsil edilecek tutar 0 olur ("Paketten").

### AppointmentItemSegment (Meşguliyet dilimi)
Kalemin gerçek zaman çizelgesi. Aşamalardan ve tamponlardan üretilir. **Çakışma kısıtı bu tabloya konur** (bkz. [musaitlik.md](musaitlik.md), ADR-0004).

| Alan | Tip | Not |
|---|---|---|
| AppointmentItemId | uuid | |
| SeqNo | int | |
| Kind | enum | `BufferBefore`, `Stage`, `BufferAfter` |
| StaffId | uuid? | Kalemden kopya |
| During | tstzrange | `[Start, End)` yarı açık |
| StaffBusy | bool | Bekleme aşamasında `false` |
| IsActive | bool | Randevu `Cancelled` veya `NoShow` olunca `false` (kısıt yalnız aktifleri kapsar) |

### AppointmentItemResource
Kalemin kullandığı kaynak: `AppointmentItemId`, `ResourceId`, `During`, `IsActive`, `IsExclusive` (kopya). Tek kapasiteli kaynaklar exclusion constraint ile korunur. Kapasitesi birden fazla olan kaynaklar uygulama içinde, kilit altında sayılır.

### AppointmentSeries (Tekrarlayan randevu)
`BranchId`, `CustomerId`, şablon kalemleri (JSON: hizmet, personel, göreli başlangıç), `RecurrenceRule` (RFC 5545 RRULE; v1 arayüzü yalnız `WEEKLY;INTERVAL=1|2|4` üretir), `StartsOn`, `LocalStartTime`, `EndsOn?`, `Status` (`Active`, `Paused`, `Ended`), `GeneratedUntil` (LocalDate).
Kural: ilk 3 aylık randevular somut satır olarak üretilir; günlük iş ufku ileri kaydırır. Çakışan tekrar atlanır ve salona bildirilir. "Yalnızca bu" değişikliği tek randevuyu seriden koparmaz, yalnız o randevuyu değiştirir. "Bu ve sonrakiler" seriyi o tarihten böler. Geçmiş randevular etkilenmez.

### AppointmentAccessCode
SMS'teki `omvila.com.tr/r/{code}` bağlantısı. Bağlantıyı açan kişi o randevu için kimliği doğrulanmış sayılır ("Bu sayfa yalnızca bu bağlantıyı açan kişiye görünür").

| Alan | Tip | Not |
|---|---|---|
| Code | string(10) | Base62, kriptografik rastgele; UNIQUE |
| AppointmentId | uuid | |
| Purpose | enum | `Manage` (`/r/`), `WaitlistOffer` (`/b/`), `Review` (`/d/`) |
| ExpiresUtc | Instant | Randevu bitişinden 7 gün sonra |
| RevokedUtc | Instant? | |

### WaitlistEntry, WaitlistOffer (Bekleme listesi)
`WaitlistEntry`: `BranchId`, `CustomerId`, `ServiceIds`, `PreferredStaffId?` (`null` = fark etmez), `AcceptOtherStaff`, `Dates` (LocalDate listesi) veya tarih aralığı, `TimeWindows` (`Morning`, `Afternoon`, `Evening`), `Priority`, `Status` (`Waiting`, `Converted`, `Cancelled`, `Expired`).
`WaitlistOffer`: boşalan bir saatin bir kişiye teklifi. `WaitlistEntryId`, `OfferedStartUtc`, `OfferedEndUtc`, `OfferedStaffId`, `HoldExpiresUtc` (15 dk), `Status` (`Pending`, `Accepted`, `Declined`, `Expired`, `Withdrawn` = salon "Teklifi geri al"), `AppointmentId?`.
Kural: bir saat boşalınca uygun bekleyenler öncelik ve kayıt sırasına göre sıralanır, yalnız ilk kişiye teklif gider. Teklif süresince saat başka online müşteriye gösterilmez (geçici tutma). Teklif reddedilir veya süresi dolarsa sıradakine geçer. Kişi listede kalır ("Listede kalmaya devam ediyorsunuz").

### WalkInTicket (Kapıda sıra)
`BranchId`, `QueueDate` (yerel), `QueueNumber` (şube + gün bazında 1'den), `BrandCustomerId?` (var olan müşteri seçildiyse veya Başlat'ta), `CustomerName`, `PhoneE164?` (isteğe bağlı; sıra yaklaşınca SMS için), `ServiceId?`, `ServiceName?` ve `ServiceMinutes?` (katılımda kopya; tahmini bekleme), `PreferredStaffId?`, `Status` (`Waiting`, `Called`, `Served`, `Left`), `JoinedUtc`, `CalledUtc?`, `ClosedUtc?`, `AppointmentId?`, `AlmostTurnNotifiedUtc?` (`walkin.almost_turn` bir kez). Ayrıntı: `docs/acik-sorular.md` T-91.
"Başlat / Randevuya çevir" → `Channel = WalkIn` ve `Status = CheckedIn` olan bir randevu oluşturur. Bilet `Served` olur. Müşteri kaydı bilet oluşurken değil, "Başlat"ta açılır: telefon varsa numarayla bulunur veya açılır; telefonsuz bilette adla, telefonsuz bir müşteri kaydı açılır (`Customer.PhoneE164` yalnız bu durumda boş olabilir; benzersizlik dolu değerler içindir). Ayrıntı: `docs/acik-sorular.md` T-86.
`BranchQueueCounter` (`BranchId`, `Date`, `LastNumber`) numarayı atomik olarak verir (`UPDATE … RETURNING`).

---

## Sales

### Payment (Tahsilat kaydı)
OMVILA para almaz. Bu tablo salonun kendi tahsilatlarının **kaydıdır**.

| Alan | Tip | Not |
|---|---|---|
| BranchId | uuid | |
| BrandCustomerId | uuid? | |
| CurrencyCode | char(3) | |
| Method | enum | `Cash`, `Card` (salonun kendi POS'u), `Transfer` (havale/EFT), `PackageRedemption`, `LoyaltyReward` (sadakat hediyesi, 0 ₺), `GiftVoucher` (hediye çekiyle ödeme; tutar > 0, tahsilat toplamlarına girmez). Ürün satışı ayrı yöntem değildir: Nakit/Kart/Havale tahsilatı `ProductSale`'e tahsis edilir |
| AmountMinor | long | |
| IsDeposit | bool | Kapora havalesi |
| Status | enum | `Recorded`, `Refunded`, `PartiallyRefunded`, `Voided` |
| RefundedAmountMinor | long | Salon iadeyi kendisi yapar, burada yalnız işaretler ("Salon iade etti") |
| PaidUtc | Instant | |
| CollectedByUserId | uuid? | |
| Reference | string(100)? | Havale açıklama kodu vb. |

### PaymentAllocation
Bir tahsilatın hedeflere bölünmesi: `PaymentId`, `TargetType` (`Appointment`, `CustomerPackage`, `GiftVoucher`: hediye çeki satışı, `ProductSale`: ürün satışı), `TargetId`, `AmountMinor`. Bir randevu birden çok tahsilatla kapanabilir (kapora havalesi + salonda nakit + "İkinci ödeme ekle").

### CustomerPackage, CustomerPackageItem, PackageSessionUsage
- `CustomerPackage`: `BrandCustomerId`, `PackageId`, `PackageNameSnapshot`, `PricePaidMinor`, `PurchasedUtc`, `ExpiresOn`, `SoldByStaffId?`, `Status` (`Active`, `Expired`, `Refunded`, `Transferred`), `IsTransferable`, `TransferredToBrandCustomerId?` (devreden pakette), `TransferredFromCustomerPackageId?` (devralan pakette), `TransferredSessionCount?`, `TransferredUtc?`, `TransferredByUserId?`.
- `CustomerPackageItem`: `CustomerPackageId`, `ServiceId`, `TotalSessions`.
- `PackageSessionUsage`: `CustomerPackageItemId`, `AppointmentItemId`, `UsedUtc`, `RevertedUtc?`, `RestoredBySalon` (geri dönüş salonun "Seans geri ver"iyle), `RestoredByUserId?`.

Kurallar:
- Kalan seans bir sayaç değil, defterden hesaplanır: `TotalSessions − count(usage WHERE RevertedUtc IS NULL)`.
- Seans randevu **oluşurken** ayrılır (kullanım satırı yazılır), randevu iptal olursa geri döner (`RevertedUtc`).
- Süresi geçmiş paketin seansı geri dönse de kullanılamaz.
- Gelmedi'de yanan seans dönmez; salon Active pakette elle geri verebilir ("Seans geri ver": `RevertedUtc` + `RestoredBySalon`, kim ve ne zaman denetim kaydında; S-09, T-164).
- Devir (`IsTransferable`): kalan seanslar aynı markadaki başka müşteriye yeni bir Active paket olarak geçer (aynı ad, son kullanma ve şube kuralı; `PricePaidMinor` = seans payı × devredilen seans, tahsilat ve prim yok); devreden paket `Transferred` olur, ayrılmış seanslı randevular onda kalır (T-164).
- Paket marka geneli geçerlidir; `IsAvailableAllBranches = false` ise yalnız satıldığı şubede.

### CommissionEntry (Prim)
`StaffId`, `BranchId`, `Type` (`Service`, `Sale`), `AppointmentItemId?`, `CustomerPackageId?`, `ProductSaleLineId?` (ürün satış primi, C3), `BasisMinor`, `Percent` (kopya), `AmountMinor`, `PeriodYearMonth` (ör. 202611, şubenin yerel takvimine göre), `Status` (`Accrued`, `Approved`, `Paid`, `Reversed`), `ReversesEntryId?`.
Kurallar: hizmet primi randevu `Completed` olunca kalem başına doğar. Taban, kalemin tahsil edilen tutarıdır (paketten düşülen kalemde taban, paket fiyatının seans başına payıdır). Satış primi paket veya ürün satılınca doğar (ürün: satır tutarı × ürüne özel oran ?? personelin `SaleCommissionPercent`'i). İptal veya iadede kayıt silinmez; eksi tutarlı `Reversed` ters kayıt açılır.

### LoyaltyProgram, LoyaltyStampEntry, LoyaltyReward (Sadakat kartı, C6)
- `LoyaltyProgram` (marka başına bir): `IsEnabled`, `StampTarget`, `RewardServiceId`, `EligibleScope` (`AllServices`, `SelectedServices`), `EligibleServiceIds`, `RewardValidityDays?`, `UpdatedByUserId`.
- `LoyaltyStampEntry` (defter): `BrandCustomerId`, `Kind` (`Earned`, `Adjusted`, `Converted`), `Delta`, `AppointmentId?`, `Reason?`, `ByUserId?`, `OccurredUtc`.
- `LoyaltyReward`: `BrandCustomerId`, `ServiceId`, `EarnedUtc`, `ExpiresOn?`, `Status` (`Available`, `Redeemed`, `Expired`), `RedeemedAppointmentItemId?`, `RedeemedUtc?`, `RedeemedByUserId?`.

Kurallar:
- Sayaç bir alan değil, defterden hesaplanır: `Σ Delta`. Sayaç hedefe ulaşınca aynı işlemde `Converted (−hedef)` yazılır ve bir `LoyaltyReward` doğar; haklar birikir.
- Damga randevu `Completed` olunca düşer (randevu başına en çok bir `Earned`, benzersiz). Gelmedi, iptal ve yalnız hediye kalemiyle tamamlanan randevu damga vermez.
- Hediye kasada aynı hizmetteki kaleme uygulanır: kalem 0 ₺, 0 ₺'lik `Payment(LoyaltyReward)` + randevu tahsisi, prim yok. Bir randevuda en çok bir hak; paketten düşülen kaleme uygulanmaz.
- "Damgayı düzelt" `Adjusted` (±n, neden zorunlu, `ByUserId`); sayaç 0'ın altına inmez, doğmuş hak geri alınmaz. Müşteriye bildirim gitmez.
- Kural değişikliği veya kapanış damgaları ve hakları silmez. Birleştirmede defter ve haklar hayatta kalan karta taşınır; KVKK silmesinde silinir.
- Ayrıntı ve kabul kriterleri: [dilim-08](../dilimler/dilim-08-sadakat-karti.md).

### GiftVoucher, GiftVoucherRedemption (Hediye çeki, C4)
- `GiftVoucher`: `BranchId` (satış şubesi), `Code` (8 karakter, marka içinde benzersiz), `AmountMinor`, `CurrencyCode`, `SoldUtc`, `ExpiresOn` (satış şubesinin yerel günü), `PurchaserBrandCustomerId?`, `SoldByUserId?`, `Status` (`Active`, `Redeemed`, `Expired`, `Cancelled`), `CancelledUtc?`, `CancelledByUserId?`, `CancelReason?`.
- `GiftVoucherRedemption` (defter): `GiftVoucherId`, `AppointmentId`, `PaymentId`, `BranchId`, `AmountMinor`, `RedeemedUtc`, `ByUserId?`.

Kurallar:
- OMVILA para almaz; çek yalnız salonda satılır ve kullanılır (kural 1). Satış tutarı `Payment(Cash|Card|Transfer)` + `GiftVoucher` tahsisidir; satış primi yoktur.
- Bakiye bir alan değil, defterden hesaplanır: `AmountMinor − Σ kullanım`. Bakiye 0 olunca `Redeemed`. Kısmi kullanım serbest, çek markanın bütün şubelerinde geçerli.
- Kullanım tamamlamayla aynı işlemde yazılır (çek satırı kilitli): `Payment(GiftVoucher)` + randevu tahsisi + defter satırı. Bu kayıt tahsilat toplamlarına (kasa, net tahsilat) girmez; hizmet primi tabanında tahsil edilmiş sayılır.
- Son kullanma günü geçen `Active` çek `Expired` olur (`ExpireGiftVouchers`); kalan bakiye kullanılamaz.
- İptal yalnız hiç kullanılmamış `Active` çekte: `Cancelled` + satış tahsilatı tutarın tamamıyla iade işaretlenir.
- Birleştirmede satın alan kart taşınır; KVKK silmesinde satın alan bağlantısı boşalır, çek ve kullanımları kalır.
- Ayrıntı ve kabul kriterleri: [dilim-09](../dilimler/dilim-09-hediye-ceki.md).

### Product, ProductStockMovement, StockCount, ProductSale, ProductReturn (Ürün satışı ve stok, C3)
- `Product` (marka geneli): `Name`, `Manufacturer?` ("Ürün markası"), `Barcode?` (marka içinde benzersiz), `PriceMinor`, `CurrencyCode`, `SaleCommissionPercentOverride?`, `LowStockThreshold`, `IsActive` (arşiv).
- `ProductStockMovement` (defter): `ProductId`, `BranchId`, `Kind` (`Received`, `Sold`, `Returned`, `Consumed`, `Damaged`, `Counted`), `Delta`, `ProductSaleLineId?`, `StockCountId?`, `Note?`, `ByUserId?`, `OccurredUtc`.
- `StockCount` (`BranchId`, `CountedUtc`, `ByUserId`, `Note?`) ve `StockCountLine` (`ProductId`, `ExpectedQuantity`, `CountedQuantity`).
- `ProductSale`: `BranchId`, `BrandCustomerId?`, `AppointmentId?`, `SellerStaffId?`, `SoldUtc`, `SoldByUserId?`, `TotalMinor`, `CurrencyCode`, `Status` (`Recorded`, `PartiallyReturned`, `Returned`); `ProductSaleLine`: `ProductId`, `NameSnapshot`, `UnitPriceMinor`, `Quantity`, `ReturnedQuantity`.
- `ProductReturn`: `ProductSaleId`, `AmountMinor`, `Restock`, `Reason`, `ByUserId`, `ReturnedUtc`; `ProductReturnLine`: `ProductSaleLineId`, `Quantity`.

Kurallar:
- OMVILA para almaz; ürün yalnız salonda satılır (kural 1). Satış tutarı `Payment(Cash|Card|Transfer)` + `ProductSale` tahsisidir ve tahsilat toplamlarına girer. Hediye çeki, paket ve sadakat hediyesi ürünü ödemez.
- Stok bir alan değil, defterden hesaplanır: ürün × şube için `Σ Delta`. Satış `Sold` (−adet), iade isteğe bağlı `Returned` (+adet) yazar; aynı işlemde. Stok eksiye düşebilir; satış engellenmez.
- Durum türetilir: stok ≤ 0 "Tükendi", stok ≤ `LowStockThreshold` "Azaldı". Bildirim yok.
- Sayım yalnız farklı satırlar için `Counted` düzeltmesi yazar.
- Ürün silinmez, arşivlenir; satış satırı adı ve fiyatı kopyalar.
- Birleştirmede satışlar taşınır; KVKK silmesinde müşteri bağlantısı boşalır, satış ve hareketler kalır.
- Ayrıntı ve kabul kriterleri: [dilim-11](../dilimler/dilim-11-urun-satisi-stok.md).

### CashDayClose (Gün kapatma)
`BranchId`, `BusinessDate`, `ExpectedCashMinor`, `CountedCashMinor`, `DifferenceMinor`, `DifferenceNote?`, `ClosedByUserId`, `ClosedUtc`. Kapanmış güne yeni tahsilat yazılabilir ama raporda "kapanıştan sonra" diye işaretlenir.

---

## Reviews

### Review
`AppointmentId` (UNIQUE: bir randevu bir kez değerlendirilir), `BranchId`, `CustomerId`, `StaffId?`, `Rating` (1–5), `Comment?` (1000), `IsPublished`, `ReplyText?`, `RepliedUtc?`, `RepliedByUserId?`. Uygulamada ayrıca `ServiceNames` (randevudan kopya), `RepliedByName?` (yanıt anındaki personel adı) ve `CreatedUtc` tutulur; `CustomerId` markadaki müşteri kartıdır (`BrandCustomerId`). Çok kalemli randevuda `StaffId` = personeli olan ilk kalemin personeli (T-89).
`ReviewInvitation`: `AppointmentId` (UNIQUE), `BranchId`, `SendAtUtc` (tamamlanma + `ReviewInviteDelayMinutes`), `CreatedUtc`. Davet oranı ("davet edilenlerin %38'i") bu kayıtlardan hesaplanır; gönderimin kendisi `NotificationOutbox`'tadır.
Kural: yalnız `Completed` randevu değerlendirilebilir. Etiket ("Neler iyiydi?") yoktur. Rezervasyon sayfasında puan, yalnız yayınlanmış değerlendirme sayısı eşiği geçince gösterilir (bkz. ayarlar). Yorumda müşterinin yalnız adı ve soyadının baş harfi görünür.

---

## Notifications

### NotificationOutbox
Gönderilecek her mesaj bir satırdır. Randevu işlemiyle **aynı transaction'da** yazılır.

| Alan | Tip | Not |
|---|---|---|
| BrandId | uuid? | Platform mesajında `null` |
| EventCode | string(50) | Olay kataloğundaki kod (bkz. `docs/standartlar/bildirimler.md`) |
| Category | enum | `Transactional`, `Marketing` |
| RecipientType | enum | `Customer`, `User`, `Phone` |
| RecipientId | uuid? | |
| RecipientPhone | string(16)? | `RecipientType = Phone` ise alıcı (E.164); ör. OTP, personel daveti |
| ChannelPlan | enum[] | Örn. `[Push, WhatsApp, Sms]`: sırayla denenir |
| ChannelUsed | enum? | Gerçekte gönderildiği kanal |
| Payload | jsonb | Şablon değişkenleri |
| RenderedBody | text? | Gönderilen metin (denetim) |
| ScheduledUtc | Instant | Sessiz saat kaydırması burada uygulanır |
| Status | enum | `Pending`, `Sending`, `Sent`, `Failed`, `Cancelled`, `Skipped` |
| AttemptCount | int | |
| CreditsConsumed | int | Düşülen kontör (SMS parça sayısı; WhatsApp 1) |
| ProviderMessageId | string? | |
| ReferenceType, ReferenceId | string, uuid | Örn. `Appointment` |
| TemplateVariant | string(30)? | Aynı olay kodunun ikinci metni (ör. `same_day` hatırlatma); boşsa temel metin (T-53) |
| FailureReason | string? | Örn. `insufficient_credits` (Skipped) |
| DeliveredUtc | Instant? | Teslim raporu "teslim edildi" anı (T-64) |

Bir randevu iptal olunca onun için bekleyen hatırlatmalar `Cancelled` yapılır.

### InAppNotification (bildirim paneli)
Paneldeki zil ve BildirimPaneli satırı (T-71). İşletme kullanıcısı başına bir satır: `BrandId`, `UserId`, `EventCode` (işletme olay kodu, ör. `staff.approval_needed`, `owner.credits_low`), `Title` (≤ 80), `Body` (≤ 200; olay anındaki push metni, müşteri adı "Ad Soyad"), `BranchId?` (marka düzeyindeki olayda boş), `TargetType` (sözleşme `NotificationTarget.type`), `TargetId?`, `HoldExpiresUtc?` (yalnız onay talebinde; talep yanıtlanınca boşalır), `CreatedUtc`, `ReadUtc?`. Push tercihlerinden bağımsız yazılır; alıcıyı olay işleyicisi rol ve şube kapsamına göre seçer.
Müşteri uygulamasının bildirim listesi (`meListNotifications`) aynı kaydın müşteri karşılığıdır: `CustomerId` (`UserId` yerine), `BrandId?`, `EventCode` (push metni olan müşteri olayları, sözleşme `MeNotificationEvent`), `Title`, `Body`, `TargetType` (`MeNotificationTarget.type`), `TargetAppointmentId?`, `TargetAccessCode?` (bekleme teklifi), `CreatedUtc`, `ReadUtc?`. Olay outbox'a yazılırken, cihaz ve teslimden bağımsız yazılır; hesap silinince silinir (T-101).

### NotificationTemplate
`BrandId?` (`null` = sistem şablonu), `EventCode`, `Channel`, `LanguageCode`, `Subject?`, `Body`, `IsActive`. Salon yalnız izin verilen şablonları ezebilir ("Salon metniniz" / "Sistem şablonu").

### BrandSmsSender (Gönderen adı)
Marka başına tek satır. `Name` (son başvuru, 3–11 büyük harf/rakam, ör. `KUAFORDEFNE`), `Status` (`Pending`, `Approved`, `Rejected`; satır yoksa `None`), `ApprovedName?` (şu an kullanılan onaylı ad; yeni başvuru beklerken veya reddedilince sürer), `SubmittedUtc`, `DecidedUtc?`, `RejectionReason?`. Onaylı ad yoksa mesajlar `OMVILA` adıyla gider (T-64).

### CreditTransaction (SMS kontör defteri)
`Type` (`Purchase`, `Consume`, `Refund`, `Grant`, `Expire`), `Amount` (+/−), `BalanceAfter`, `ReferenceType?`, `ReferenceId?`, `UnitPriceMinor?`.
Değişmez: bakiye negatif olamaz. Yetersiz bakiyede SMS gönderilmez (`Skipped`, neden `insufficient_credits`), push denenir ve salona uyarı üretilir. Bakiye eşik altına inince "Kontör azaldı" bildirimi gider.

### NotificationPreference
İşletme uygulaması kullanıcılarının kendi bildirim tercihleri ("Bildirim ayarları": yeni online randevu, iptal ve saat değişikliği, müşteri geldi, kapıda sıra, yeni değerlendirme, gün sonu özeti, sessiz saatler). Müşteri tarafında yalnız kampanya rızası vardır; randevu mesajları kapatılamaz.

---

## Integrations

### CalendarLink, AppointmentCalendarSync
Google Takvim'e **tek yönlü** aktarım (OMVILA → Google). `CalendarLink`: `StaffId`, `Provider` (`Google`), `ExternalCalendarId`, `AccountEmail` (tam adres, yalnız personelin kendisine; bağlantı kesilince silinir, T-138) ve `AccountEmailMasked`, şifreli `AccessToken`/`RefreshToken`, `TokenExpiresUtc`, `Status` (`Active`, `TokenExpired`, `Revoked`). `AppointmentCalendarSync`: `AppointmentId`, `CalendarLinkId`, `ExternalEventId`, `SyncStatus` (`Synced`, `Deleted`, `Failed`), `LastSyncedUtc`. Google'daki değişiklikler OMVILA'ya geri gelmez.

---

## Platform

### Plan, CreditPackage
`Plan`: `Code` (`solo`, `salon`, `salon_plus`; ekranda Tekil, Salon, Salon Plus), `Name`, `MonthlyPriceMinor`, `YearlyPriceMinor?`, `IncludedBranchCount`, `ExtraBranchPriceMinor`, `StaffLimit?`, `IncludedSmsCredits`, `Features` (jsonb bayraklar: `walkInQueue`, `waitlist`, `packages`, `crossBranchReports`, `prioritySupport`), `IsPublic`, `IsActive`.
`CreditPackage`: `Code`, `Name` (Başlangıç, Orta, Büyük), `Credits` (1.000 / 5.000 / 20.000), `PriceMinor?`, `IsActive`. `Plan` ayrıca `Description?` ("Küçük ve orta salonlar") taşır.
Fiyat değerleri yer tutucudur (`[AYLIK FİYAT]`, `[FİYAT]`); kod sabit değer içermez, veriden okur.

### Subscription
`BrandId`, `PlanId`, `BillingCycle` (`Monthly`, `Yearly`), `Status` (bkz. durum makinesi), `TrialEndsOn?`, `CurrentPeriodStart`, `CurrentPeriodEnd`, `PastDueSince?`, `ReadOnlySince?`, `CancelAtPeriodEnd`, `CancelledUtc?`, `PaymentMethod` (`Card`, `BankTransfer`), `BranchCount`, `StaffCount`, `TransferCode` (`ABN-KD-1125` biçiminde sabit marka kodu), `CreditTransferCode` (`KNT-…` biçiminde sabit kontör havale kodu; kontör siparişi kaydı yoktur, paket havale bildiriminde seçilir, T-116), `PausedOn?` (marka askıya alınınca sürenin durduğu gün; yeniden açılınca tarihler aradaki gün kadar kayar ve alan boşalır, T-189).
Kartla ödeme için kart bilgisi OMVILA'da tutulmaz; ödeme sağlayıcısının saklı kart referansı tutulur (sağlayıcı kararı açık soru).

`PlanSelectedUtc?`: planın seçildiği an (salon `manageSelectPlan`, platform `adminChangePlan` veya eşleşen abonelik ödemesi; T-192). Boşken `PlanId` deneme planıdır ve fatura kesilmez.

### SubscriptionInvoice
`PlanName?`, `BillingCycle?`: kesildiği andaki plan adı ve dönem türü (T-192; öncesinde kesilen faturada boş).
`SubscriptionId`, `InvoiceNumber` (boşluksuz sıra: yıl başına kilitli sayaç satırı + yıl öneki, `OMV-2026-000184`; `SEQUENCE` boşluk bırakabildiği için kullanılmaz), `PeriodStart`, `PeriodEnd`, `AmountMinor`, `TaxMinor`, `Status` (`Issued`, `Paid`, `Failed`, `Void`), `PaidUtc?`, `PaidVia` (`Card`, `BankTransfer`), `PdfUrl?`. e-Fatura v1'de yoktur.

### PaymentNotice (Havale bildirimi)
Salonun "Havaleyi bildir" ile yaptığı abonelik veya kontör ödemesi bildirimi.
`BrandId`, `Purpose` (`Subscription`, `Credits`), `CreditPackageId?` (kontörde), `PeriodStart?` (abonelikte ödenen dönem), `ExpectedAmountMinor?` (fiyat tanımlı değilse boş), `Channel` (`Panel`, `App`), `TransferCode` (`ABN-…` / `KNT-…`), `SenderName?`, `ReceiptFileUrl?` (dekont, isteğe bağlı; adı ve boyutu da saklanır), `NotifiedUtc`, `Status` (`Pending`, `Matched`, `NotFound`, `Rejected`), `MatchedBankTransactionId?`, `ResolvedByUserId?`, `ResolvedUtc?`, `ResolutionMessage?` (NotFound/Rejected'de markaya not; T-124).

### PlatformBankTransaction
OMVILA hesabına gelen havaleler: banka dökümünden CSV ile içe aktarılır veya elle girilir. `ValueDate`, `ReceivedUtc?`, `AmountMinor`, `SenderName`, `Description?`, `BankReference` (UNIQUE), `Source` (`Import`, `Manual`), `MatchedNoticeId?`.

### BrandClosureRequest (İşletmeyi kapatma talebi)
İşletme sahibinin OMVILA İşletme'de "Hesabı sil" ile gönderdiği talep (R1, [magaza-yayini.md](../mimari/magaza-yayini.md) § 8; Apple 5.1.1(v)). Sahibin hesabı anında silinmez: abonelik, yasal saklama süreleri ve müşteri verisinin salona ait olması nedeniyle talep platform ekibine düşer.
`BrandId`, `RequestedByUserId`, `NotifyEmail?` (talep anındaki işletme e-postası; yoksa e-posta gitmez), `Status` (`Pending`, `Completed`, `Rejected`), `RequestedUtc`, `ResolvedUtc?`, `ResolvedByUserId?`, `Message?` (ret nedeni, sahibe gider). Markada aynı anda tek `Pending` talep olur (kısmi UNIQUE).
Kurallar: talep sahibin kendi numarasına giden doğrulama koduyla onaylanır (`OtpPurpose.AccountDeletion`); talep sonuçlanana kadar işletmede hiçbir şey değişmez. Platform ekibi onay kuyruğunda "Kapatmayı onayla" derse abonelik hemen `Cancelled` olur (durum-makinesi.md § 8: salt okunur, dışa aktarma açık, `CancelledArchiveDays` sonra arşiv). "Reddet" işletmeye dokunmaz. Her adımda sahibe işletme e-postası gider (alındı, kapatıldı, reddedildi). Denetime yazılır.

### BrandDataExport
"Tüm verileri dışa aktar" isteği (AyarlarKvkk): `BrandId`, `RequestedByUserId`, `Email`, `Status` (`Queued`, `Processing`, `Sent`, `Failed`), `RequestedUtc`, `CompletedUtc?`. Müşteriler, randevular ve ödemeler CSV olarak hazırlanır; indirme bağlantısı e-postayla gider. Markada aynı anda tek açık istek olur.
Eşleştirme sonucu: abonelikte fatura `Paid` olur, durum `Active`'e döner; kontörde `CreditTransaction(Purchase)` yazılır. Markaya bildirim gider, denetime yazılır.

### AuditLog
`Id: bigint`, `ActorType` (`User`, `PlatformUser`, `Customer`, `System`), `ActorId?`, `BrandId?`, `Action` (`Create`, `Update`, `Delete`, `View`, `Approve`, `Match`, `Export`, `Anonymize`), `EntityType`, `EntityId?`, `Changes` (jsonb; telefon ve ad maskeli), `IpAddress?`, `UserAgent?`, `OccurredUtc`.
Kurallar: platform kullanıcısının marka verisini her görüntülemesi `View` olarak yazılır. Kayıt değiştirilemez ve silinemez (yalnız `INSERT` izni). Saklama 2 yıl.

### TrialCampaign (Deneme kampanyası, T-188)
Platform verisi, marka yok: `Name`, `StartsOn`, `EndsOn` (ikisi dahil, Europe/Istanbul), `TrialDays`, `TrialCredits`, `SiteText`, `EndedUtc?`, `CreatedUtc`, `xmin`. Durum türetilir: `EndedUtc` dolu veya `EndsOn` geçti → `Ended`, `StartsOn` gelmedi → `Planned`, yoksa `Active`.
Kurallar: bitirilmemiş kampanyaların tarihleri çakışamaz (`ex_trial_campaigns_dates`, 409 `trial_campaign_overlap`); yalnız `Planned` düzenlenir. Kayıtta süren kampanya varsa abonelik onun koşullarıyla açılır ve `Subscription.TrialCampaignId` yazılır; sonraki değişiklik aboneliği etkilemez.

### AppVersionPolicy (Uygulama sürüm kuralı, T-183)
Platform verisi, marka yok: `App` (`Customer` = OMVILA, `Business` = OMVILA İşletme), `Platform` (`iOS`, `Android`), `MinimumVersion`, `RecommendedVersion` (`MAJOR.MINOR.PATCH`, karşılaştırma sayısal), `UpdatedByUserId?`, `UpdatedUtc?`, `xmin`. (`App`, `Platform`) tekil; satır panelde ilk kayıtta açılır, o zamana kadar değerler `Platform:AppVersions` varsayılanıdır (sureler-ve-ayarlar.md § Abonelik ve platform). Mağaza adresi yapılandırmadandır.
Kurallar: önerilen en düşükten eski olamaz; en düşük yükselirken "mağazada herkese açık" onayı gerekir; her kayıt denetime yazılır (`Update`, `AppVersionPolicy`). `X-App-Version` en düşükten eski olan mobil istek 426 `app_update_required` alır (api-kurallari.md § Mobil sürüm denetimi). "Önerilenin altında" sayısı `Device.AppVersion` ve `Device.LastSeenUtc`'den türetilir, saklanmaz.

---

## Eski şemadan farklar

| Eski | Yeni | Neden |
|---|---|---|
| SQL Server, `rowversion`, `NEWSEQUENTIALID()`, RLS `SESSION_CONTEXT` | PostgreSQL, `xmin`, UUID v7, RLS `current_setting('app.…')` | Yeni yığın kararı (ADR-0001) |
| `sp_getapplock` ile çakışma engeli | `tstzrange` + exclusion constraint (+ ek kontroller için advisory lock) | ADR-0004 |
| `BrandPaymentAccount` (iyzico/PayTR alt üye işyeri) | `BrandBankAccount` (IBAN, yalnız gösterim) | Online ödeme kaldırıldı (Kasım 2026) |
| `Payment.Method = Online`, `ProviderName` | Kaldırıldı | Aynı neden |
| Randevuda kapora durumu belirsizdi (🔴) | `Deposit*` alanları + türetilmiş `DepositPending` | Havale akışı |
| `UserRole` | `UserMembership` (+ `Status: Invited`) | Davet akışı ekranda var |
| `OtpCode` | `OtpChallenge` (+ `Purpose`) | Aynı numaraya farklı amaçlarla kod |
| `CustomerDevice` | `Device` (müşteri + işletme uygulaması) | İşletme uygulamasına da push gidiyor |
| `Waitlist` (tek tablo, teklif alanları içinde) | `WaitlistEntry` + `WaitlistOffer` | Teklif süresi dolunca kişi listede kalıyor; teklif geçmişi gerekiyor |
| `WalkInQueue` | `WalkInTicket` | Ad |
| `Staff.CommissionPercent` | `ServiceCommissionPercent` + `SaleCommissionPercent` | Personel ekranında iki ayrı oran var |
| Hizmet kategorisi yoktu | `ServiceCategory` | Hizmetler ekranı ve rezervasyon sekmeleri |
| `Service.DepositMinor/Percent` + marka `DepositPolicy` | + `Service.DepositMode`, `PriceDisplay` | Hizmet ekle ekranı ("Her zaman iste", "Sabit / En az") |
| `BrandCustomer.MarketingConsent: bit` | Yalnız `ConsentRecord` defteri | Rıza izi tek yerde |
| Temporal tablolar | Kaldırıldı; fiyat kopyası + `AuditLog` | PostgreSQL'de yerleşik değil, ihtiyaç karşılanıyor |
| Salon panelinde "keşif" alanı (`GeoPoint`, `PhotoUrls`) | `GeoPoint` yok; enlem/boylam yeter | Salon keşfi yok |
| Yok | `CustomerSavedBrand`, `AppointmentAccessCode`, `TrustedDevice`, `PaymentNotice`, `PlatformBankTransaction`, `CashDayClose`, `BookingPageSettings`, `DataDeletionRequest`, `CustomerImport`, `NotificationPreference` | Ekranlarda var, eski şemada yoktu |
