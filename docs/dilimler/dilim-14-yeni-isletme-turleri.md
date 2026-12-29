# Dilim 14: Yeni işletme türleri, ilk dalga (E1)

> Kapsam, PR planı ve K1–K3 ürün sahibince onaylandı (28 Aralık 2026). Kayıt ve müşteri ekranlarının tasarımı da onaylandı; tanıtım sayfaları da onaylandı. Bildirim metinleri, randevu kartındaki cümle ve hazır hizmet listeleri 29 Aralık 2026'da onaylandı; "kapora gelmedi" SMS'i, aydınlatma metni, giriş ve galeri cümleleri ile sayfa adresleri de aynı gün karara bağlandı. Kalan varsayımlar: [T-191](../acik-sorular.md).

## Amaç
Randevuyla çalışan altı işletme türü daha OMVILA'ya kendi adıyla kaydolur, kendi hazır hizmet listesiyle başlar ve müşterisi "salon" sözüyle karşılaşmaz. Müsaitlik motoru değişmez: bir uzman, bir müşteri, işletmenin yerinde. Yol haritası: [Faz E](../urun/yol-haritasi.md).

## Türler

| Ad | `IndustryCode` | Tanıtım sayfası |
|---|---|---|
| Dövme ve piercing | `tattoo` | `/dovme-piercing/` |
| Pet kuaförü | `pet_grooming` | `/pet-kuaforu/` |
| Kişisel antrenör (birebir pilates ve yoga dahil) | `personal_training` | `/kisisel-antrenor/` |
| Özel ders | `tutoring` | `/ozel-ders/` |
| Fotoğraf stüdyosu | `photography` | `/fotograf-studyosu/` |
| Danışmanlık ve koçluk | `consulting` | `/danismanlik/` |

Listede yeni türler var olanlardan sonra, "Diğer"den önce gelir. "Diğer" kalır.

## Kapsam
- Türün seçilmesi: kayıt ve işletme bilgileri (salon paneli, OMVILA İşletme).
- Hazır hizmet listeleri: [hazir-hizmet-listeleri.md](../urun/hazir-hizmet-listeleri.md).
- Türün adı: rezervasyon sayfasındaki salon kartı, platform paneli, OMVILA ekibine giden e-posta.
- Müşterinin gördüğü metinlerin işletme türünden bağımsız yazılması (K1).
- Altı tanıtım sayfası; metin ve düzen var olan işletme türü sayfalarının desenindedir.

**Kapsam dışı:** grup dersi ve kontenjan (E2); oda ve cihaz takvimi (E3); evcil hayvan, öğrenci veya araç için ayrı kayıt ve alan; "Diğer" ile kaydolmuş işletmelerin türünün kendiliğinden değişmesi (sahip Ayarlar'dan değiştirir); salon panelinin ve OMVILA İşletme'nin kayıt, giriş ve galeri dışındaki metinleri; "Salon" ve "Salon Plus" plan adları.

## Kararlar (ürün sahibi, 28 Aralık 2026)
- **K1 Metin.** Müşterinin gördüğü metinlerde "salon" yerine "işletme" yazılır ("İşletmeyi ara", "İşletme onaylayınca haber vereceğiz"). Tutar satırındaki "Salonda ödenecek" → "Yerinde ödenecek". WhatsApp şablonları zaten "İşletme" yazar, değişmez ve yeniden Meta onayı gerekmez. Kayıt ekranındaki tanıtım cümlesi de değişir.
- **K2 18 yaş altı.** Randevuyu veli kendi adı ve telefonuyla alır. Öğrenci için ayrı alan açılmaz.
- **K3 Sıra.** Talep sınaması beklenmez. Tanıtım sayfalarının sırası reklamdaki ilgiye göre belirlenir.

## Ekranlar
Tasarım önce güncellenir ([tasarim-akisi.md](../standartlar/tasarim-akisi.md)).

| Yüzey | Ekran | Değişiklik |
|---|---|---|
| Salon paneli | Kayit | Tür listesi; soldaki "Salonunuzun bütün günü tek ekranda" cümlesi |
| Salon paneli | Giris, GirisKod, GaleriKirp | Giriş cümlesi ve galeri metinleri "işletme" der |
| İşletme uygulaması | RezervasyonSayfasi | Galeri açıklaması "işletme" der |
| Salon paneli | AyarlarIsletme | Kategori listesi; galeri açıklamasındaki "salon kartı" |
| OMVILA İşletme | Kayit, IsletmeBilgileri | On üç tür; çip düzeni uzadığı için çözüm tasarımda |
| Rezervasyon sayfası | "Salon" geçen bütün ekranlar | Metin (K1) |
| Müşteri uygulaması | "Salon" geçen bütün ekranlar | Metin (K1) |
| Bildirim ve dağıtım | SMS, push ve e-posta şablonları | Metin (K1) |
| Tanıtım sitesi | Altı yeni sayfa, alt bilgi | Masaüstü ve mobil |

Her ekranın açık ve koyu hâli vardır.

### Tasarım durumu (28 Aralık 2026)
- **Onaylandı:** salon paneli (Kayit, AyarlarIsletme), OMVILA İşletme (Kayit, IsletmeBilgileri), rezervasyon sayfası ve müşteri uygulaması; açık ve koyu.
- **On üç tür çip olarak kalır.** Yeni bileşen ya da ekran gerekmez; form kayar, alttaki buton sabit durur.
- **Müşteriye "işletmeniz" denmez** (kendi işletmesi sanılır). "Salonunuzun bağlantısı" → "işletmenin bağlantısı", "Henüz bir salonunuz yok" → "Henüz bir işletme yok".
- **"Yerinde" yalnız ödeme yeri içindir** ("Yerinde ödenecek", "350 ₺ yerinde"); paket "işletmede kullanılır".
- **Onaylandı:** randevu kartındaki cümle "İşletme onaylayınca haber vereceğiz" olur; tasarım sistemi bileşeni (`AppointmentTicket`) ve onu gösteren görüntüler ayrı PR'dadır.
- **Onaylandı:** SMS, push ve e-posta metinleri Bildirim ve dağıtım tuvalinde ve görüntülerde güncellendi. Mağaza görselleri kapsam dışıdır.
- **Onaylandı:** altı tanıtım sayfası (DovmePiercing, PetKuaforu, KisiselAntrenor, OzelDers, FotografStudyosu, Danismanlik; masaüstü ve mobil). Alt bilgide "İşletme türleri" iki sütuna çıkar; yayındaki sayfaların görüntüleri de güncellendi. Son dört Rehber yazısının (T-190) alt bilgisi de güncellendi.
- **Sayfalarda söz verilmeyenler:** grup dersi, evcil hayvan veya öğrenci kaydı, sağlık bilgisi, fotoğraf teslimi, görüntülü görüşme bağlantısı.

## Sözleşme ve veri
- Yeni uç yok. `IndustryCode`'a altı değer eklenir.
- `tenancy.brands` tablosundaki `ck_brands_industry_code` kısıtı genişler; kayıt değişmez, veri silinmez.
- `catalog.service_templates`'e yeni satırlar eklenir; var olan şablonlar değişmez.
- Altı sayfa adı ayrılmış işletme adresi olur (`Slug.cs`, Caddy, `siteSegments`; `scripts/check_kok_yollari.py`).

## Kabul kriterleri
1. **Given** yeni bir işletme, **When** kayıtta altı türden biri seçilir, **Then** marka o türle oluşur; tür işletme bilgilerinden de seçilip kaydedilir (panel ve OMVILA İşletme).
2. **Given** yeni türden, hizmeti olmayan bir işletme, **When** hazır liste açılır, **Then** o türün hizmetleri görünür; fiyatı girilen seçilenler kategorileriyle eklenir.
3. **Given** yeni türden bir marka, **When** rezervasyon sayfası, platform paneli veya ekip e-postası türü yazar, **Then** Türkçe adı görünür, kod görünmez.
4. **Given** herhangi bir türden işletme, **When** müşteri rezervasyon sayfasını, müşteri uygulamasını veya bir bildirimi okur, **Then** metinde "salon" sözü geçmez (işletmenin kendi adı ve yazdığı metinler hariç).
5. **Given** K1'le değişen bir SMS şablonu, **When** var olan uzunluk testindeki örneklerle üretilir, **Then** kontör sayısı değişiklikten önceki sayıyı aşmaz.
6. **Given** tanıtım sitesi, **When** altı sayfadan biri açılır, **Then** sayfa görünür; aynı ad işletme bağlantısı olarak alınamaz.
7. **Given** değişiklikten önce kaydolmuş bir işletme, **When** sürüm yayına çıkar, **Then** türü, hizmetleri ve bağlantısı aynı kalır.

## Riskler
- **Eski OMVILA İşletme sürümü** yeni türü tanımaz (`unknownDefaultOpenApi`). Koda göre hazır liste isteği ve işletme bilgilerinin kaydı bilinmeyen kodla gider ve reddedilir. Yeni sürüm mağazada yayımlanmadan yeni türler tanıtılmaz; gerekirse sürüm kuralı (T-183) kullanılır.
- **Adres çakışması:** bir işletme altı sayfa adından birini almış olabilir. Canlıya dağıtımdan önce bakılır.
- **Eski müşteri uygulaması** yeni sayfa yollarını işletme adresi sanabilir (T-187 (2) ile aynı).
- **Reklam görseli:** dövme ve piercing galerisinde önce/sonra müşteri fotoğrafı özelliği yoktur; S-28 kararı geçerlidir.

## İş planı (PR'lar)

| # | PR | Kriter | Bağımlılık |
|---|---|---|---|
| 1 | `docs(docs)`: bu belge, hazır listeler, kararlar | – | – |
| 2 | `docs(docs)`: tasarımlar (ürün sahibi onayı) | – | 1 |
| 3 | `contract(contracts)`: altı değer, istemciler; platform paneli etiketleri (tür eşlemesi derlemeyi zorlar) | 3 | 1 |
| 4 | `feat(api/tenancy)`: kodlar, kısıt migration'ı, adlar, ayrılmış adresler | 1, 3, 6, 7 | 3 |
| 5 | `feat(api/catalog)`: hazır listeler | 2 | 3 |
| 6 | `feat(salon-panel)`: kayıt ve ayarlar | 1, 2 | 2, 4, 5 |
| 7 | `feat(isletme)`: kayıt, işletme bilgileri, hazır liste | 1, 2 | 2, 4, 5 |
| 8 | `feat(rezervasyon)`: metinler; bildirim şablonları | 4, 5 | 2 |
| 9 | `feat(musteri)`: metinler | 4 | 2 |
| 10 | `feat(tanitim)`: altı sayfa, kenar yolları | 6 | 2, 4 |

Dağıtımda API istemcilerden önce çıkar.
