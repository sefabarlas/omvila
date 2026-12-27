# Dilim 13: Markayı askıya alma

> Kapsam ve K1–K6 ürün sahibince onaylandı (24 Aralık 2026). Bütün tasarımlar da onaylandı (24 Aralık 2026). Sözleşme ve alan belgeleri hazır (3. PR). 4–8. PR'lar hazırlandı (25 Aralık 2026; [karşılaştırma kaydı](dilim-13-tasarim-karsilastirma.md)). Test sunucusuna ve canlıya dağıtıldı (26 Aralık 2026, `12569692`). **Tamamlandı:** ürün sahibi kapattı (27 Aralık 2026); demo yapılmadı, açık kalanlar karşılaştırma kaydında.

## Amaç
OMVILA ekibi, kuralları ihlal eden veya sahte olan bir markanın kullanımını platform panelinden durdurur ve yeniden açar. Veri silinmez, müşterilerin var olan randevuları bozulmaz.

Ödemeyen marka bu dilimin konusu değildir: abonelik kendiliğinden salt okunur olur ([durum-makinesi.md § 8](../alan/durum-makinesi.md)).

## Dilimden önceki durum
Kod okunarak çıkarıldı (24 Aralık 2026).

| Alan | Askıdaki markada bugün |
|---|---|
| Durum değişikliği | `adminChangeBrandStatus` var: yalnız `platform.brands.manage`, neden zorunlu, denetime yazılır |
| Online rezervasyon | Kapalı (`PublicBookingQueries.IsBookingEnabledAsync`) |
| Salon paneli, OMVILA İşletme | **Açık.** Sözleşme "paneli kapanır" der, kod marka durumuna bakmaz |
| Kurulumu bitmemiş marka | Askıya alınamaz (409 `invalid_state_transition`) |
| Platform paneli | "Askıda" rozeti var, düğme yok (T-123) |
| Sahibe bilgi | Yok |
| Sistem işleri | Marka durumuna bakmadan sürer (haftalık özet hariç) |

## Kapsam
**Parça 1: durdurma**
- **Ortak denetim:** salon jetonuyla gelen her istek tek noktada (`Audiences.Manage` uç grubu) marka durumuna bakar; askıdaki markada `403 brand_suspended` döner. Yeni eklenen uç da kendiliğinden kapsanır. Durum her istekte veritabanından okunur; açık erişim jetonunun süresi beklenmez.
- **Açık kalan uçlar:** oturum özeti (`manageGetSession`), yenileme, çıkış; Owner için veri dışa aktarma, işletmeyi kapatma talebi ve hesap silme. Liste uçta açıkça işaretlenir; işaretsiz uç kapalıdır.
- **Kurulumdaki marka** askıya alınabilir; yeniden açılınca önceki durumuna (`Onboarding` veya `Active`) döner.
- **Platform paneli:** marka detayında "Askıya al" ve "Yeniden aç". Pencerede iç neden, salona yazılacak not ve etkilenecek randevu sayıları (yaklaşan, onay veya kapora bekleyen) bulunur.

**Parça 2: salon ve müşteri tarafı**
- **"Hesabınız askıda" ekranı** (salon paneli ve OMVILA İşletme): OMVILA'nın notu, tarih ve iletişim bilgisi. Owner ayrıca "Verileri dışa aktar" düğmesini görür; diğer roller notu görmez, işletme sahibine yönlendirilir.
- **E-posta:** askıya alınınca ve yeniden açılınca işletme e-postasına.
- **Sistem işleri ve abonelik:** aşağıdaki tablolar (`MarkNoShows` koruması Parça 1'dedir).

**Kapsam dışı:** ileri tarihli veya süreli askı; kısmi kısıtlama (yalnız SMS'i kapatmak gibi); otomatik kötüye kullanım tespiti; yeni kayda ön onay; kayıtta telefon engelleme; markayı platformdan silme veya iptal etme.

## Askıdayken ne olur

| Konu | Davranış |
|---|---|
| Yeni randevu, bekleme listesi, kapıda sıra | Kapalı; sayfa "Online randevu kapalı · Salonu arayın" |
| Onaylı randevular | Durur; hatırlatmalar gider; müşteri görüntüler ve iptal eder |
| Müşterinin saat değişikliği | Kapanır: salon yeni saati göremez. Bugün açıktır (T-52 (3)); salt okunur abonelikte açık kalır |
| Onay veya kapora bekleyen talepler | Süreleri işler, dolunca bugünkü kuralla iptal olur. Yeni kapora hatırlatması gitmez |
| Müşteri uygulaması | Salon ve geçmiş görünür, yeni randevu kapalı |
| Personel ve sahip bildirimleri | Push, gün sonu ve haftalık özet gitmez |
| Müşteri verisi | Silinmez; KVKK silme talepleri ve saklama süresi işler |

### Sistem işleri
| İş | Askıda |
|---|---|
| `MarkNoShows` | **Çalışmaz.** Salon "Geldi" diyemediği için gelen müşteri de "Gelmedi" sayılırdı |
| `ExtendRecurringSeries`, bekleme listesi teklifleri | Yeni randevu veya teklif üretmez |
| `ExpireAppointmentHolds`, `ExpireWaitlistOffers`, saklama ve dışa aktarma işleri | Çalışır |
| Paket, hediye çeki ve sadakat ödülü süre dolumu | Çalışır (müşterinin gördüğü tarih değişmez) |
| `AdvanceSubscriptionStatuses` | Askıdaki markayı atlar (K3) |

Yeniden açılınca `MarkNoShows` geçmiş randevuları topluca "Gelmedi" yapmamalıdır: askı süresine denk gelen onaylı randevular Onaylandı kalır; salon yalnız gelen müşterileri işaretler (K4).

## Kararlar (ürün sahibi, 24 Aralık 2026)

| # | Soru | Karar |
|---|---|---|
| K1 | Panel tamamen mi kapansın, salt okunur mu kalsın? | **Tamamen kapansın.** Salt okunur mod zaten ödeme gecikmesinin karşılığı; kural ihlalinde müşteri listesine erişim sürmemeli. Sahip dışa aktarabilir |
| K2 | Neden salona gösterilsin mi? | **Ayrı not gösterilsin.** İç neden denetimde kalır; salona giden not ayrı yazılır |
| K3 | Abonelik süresi askıda işlesin mi? | **İşlemesin.** Deneme, dönem ve gecikme tarihleri yeniden açılınca askıda geçen gün kadar ileri kayar; askıda ödeme e-postası gitmez. |
| K4 | Askıda geçen onaylı randevular açılınca ne olsun? | **Onaylandı kalsın.** Salon gelen müşteriyi "Geldi" olarak işaretleyip tamamlar (Tamamlandı yalnız Geldi'den sonra seçilir; A10, A11). İşaretlenmeyen randevu Onaylandı kalır, gelmeme sayacı artmaz; otomatik "Gelmedi" yazılmaz. Salon "Gelmedi" seçemez; yeni uç, geçiş veya ekran eklenmez (aynı gün daraltıldı) |
| K5 | Var olan randevulara hatırlatma gitsin mi? | **Gitsin.** Salon çalışmaya devam ediyor olabilir. Sahte markada ekip bunu istemezse ayrı seçenek gerekir; bu dilimde yok |
| K6 | Askının üst süresi olsun mu? | **Bu dilimde olmasın.** Uzayan askıda verinin ne kadar tutulacağı hukuk sorusudur (H-03) |

## Önceden bildirim
[Kullanım koşulları](../hukuk/kullanim-kosullari-taslak.md) askıya almayı kural ihlalinde önceden bildirerek, acil durumda bildirmeden mümkün kılar. Ekip önceden bildirimi telefonla veya e-postayla kendisi yapar. "Askıya al" penceresi bunu hatırlatır ve "Önceden bildirildi" / "Acil durum" seçimini zorunlu tutar; seçim denetime yazılır.

## Ekranlar
Hepsi yeni tasarımdır; koddan önce tuval ve `design/ekranlar/` güncellenir ([tasarim-akisi.md](../standartlar/tasarim-akisi.md)). Açık + koyu.
- `platform-paneli/` (ürün sahibince onaylandı, 24 Aralık 2026): PMarkaDetayAskiyaAl, PMarkaDetayAskida, PMarkaDetayYenidenAc (yeni); PMarkaDetay, PMarkaDetayYonetici, PMarkaDetayKontorEkle, PMarkaDetayKurulum (Özet sekmesine "Marka durumu" kartı). Düğme üst barda değil bu karttadır; Destek rolünde kilitlidir.
- `salon-paneli/` (ürün sahibince onaylandı, 24 Aralık 2026): HesapAskida (Owner: not, "OMVILA'ya yaz", "Verileri dışa aktar"), HesapAskidaPersonel (diğer roller: not yok, "Yeniden dene").
- `isletme-uygulamasi/` (ürün sahibince onaylandı, 24 Aralık 2026): aynı iki ekranın mobil hâli. Altta "Hesabı sil" de durur; sahipte işletmeyi kapatma talebini (IsletmeKapat), personelde hesap silmeyi (HesapSil) açar. Salon panelinde kapatma talebi ekranı bugün yoktur, bu dilimde de eklenmez.
- `bildirim-dagitim/` (ürün sahibince onaylandı, 24 Aralık 2026; tuvale 25 Aralık 2026'da eklendi): EpostaAski, EpostaAskiKalkti. Bildirim tercihlerinden bağımsız gönderilir. Deneme satırı yalnız denemedeki markada, "İşaretlenecek randevu" satırı ve açıklaması yalnız sayı sıfırdan büyükse görünür. EpostaAskiKalkti görüntüsü K4 daraltılınca güncellendi: metinden "Gelmedi" çıktı.

## Sözleşme
Eklemeler kırıcı değildir.
- `ErrorCode`: `brand_suspended` (403; "Hesabınız askıda").
- `AdminBrandStatusChange`: isteğe bağlı `messageToBrand` ve `noticeGiven`; `Suspended` isteğinde yoksa 400 `validation_failed`. Uç bugün hiçbir istemcide kullanılmaz.
- `adminChangeBrandStatus` açıklaması: `Onboarding` da askıya alınır; "Identity modülü" ifadesi Tenancy olarak düzeltilir.
- `adminGetBrand`: `suspension` (tarih, askıya alan, bildirim seçimi, salona not, iç neden, askıda saati geçen randevu sayısı), askıya alma penceresi için yaklaşan ve bekleyen randevu sayıları (`suspensionImpact`) ve işletme e-postasının olup olmadığı (`hasBrandEmail`).
- `manageGetSession`: `suspension` (tarih; not yalnız Owner'a). `brand.status` zaten `Suspended` döner.

Eski OMVILA İşletme sürümü yeni kodu tanımaz ve genel hata gösterir; erişim yine kapalıdır.

## Veri
- `brands`: askı tarihi, askıdan önceki durum, salona not. Yalnız ekleme yapan migration.
- `subscriptions`: sürenin durduğu gün (K3). Platform modülü kendi tablosunu yazar; Tenancy tablosuna erişmez.
- [durum-makinesi.md § 10](../alan/durum-makinesi.md): `Onboarding` / `Active` ↔ `Suspended`. 3. PR'da güncellenir.
- Askıya alınmış marka da abonelik kapatma talebiyle iptal edilip arşive geçebilir.

## Kabul kriterleri
1. **Panel kapanır:** Given açık oturumu olan salon, When marka askıya alınır, Then aynı erişim jetonuyla sonraki istek 403 `brand_suspended` alır.
2. **Eksiksiz kapsam:** Then işaretli uçlar dışındaki bütün `manage` uçları askıda 403 döner; test uç listesini çalışma anında tarar, yeni uç eklenince kendiliğinden denetlenir.
3. **Açık uçlar:** Owner oturum özetini alır, veri dışa aktarır ve kapatma talebi gönderir; personel dışa aktaramaz.
4. **Kurulumdaki marka:** Given `Onboarding` marka, When askıya alınıp açılır, Then yine `Onboarding` olur; `Active` marka `Active` olur; `Archived` marka 409 alır.
5. **Müşteri tarafı:** askıda yeni randevu ve saat değişikliği 403 `booking_disabled` alır; randevu görüntüleme ve iptal çalışır; hatırlatma gider.
6. **Gelmedi yazılmaz:** Given askıda saati geçen onaylı randevu, When `MarkNoShows` çalışır, Then durum ve gelmeme sayacı değişmez; marka açıldıktan sonra da sistem değiştirmez. Salon "Geldi" ile işaretleyip tamamlayabilir; işaretlenmeyen randevu Onaylandı kalır.
7. **Abonelik durur:** Given 9 günü kalan deneme, When marka 5 gün askıda kalıp açılır, Then yine 9 gün kalır; askıda abonelik e-postası gitmez.
8. **Yetki ve denetim:** Destek rolü 403 alır; iki geçiş de iç neden ve bildirim seçimiyle denetime yazılır; eski sürümle istek 412 alır.
9. **İzolasyon:** bir markanın askısı başka markanın isteğini etkilemez.
10. **Bildirim:** her geçişte sahibe bir e-posta gider; e-posta ve ekran salona yazılan notu gösterir, iç nedeni göstermez.
11. **Ekranlar:** panel, uygulama ve platform ekranları tasarımla karşılaştırılır (açık + koyu); yeniden açılınca panel yeni giriş istemeden çalışır.

## Riskler
- **Her istekte ek okuma:** marka satırı istek transaction'ında okunur; yük testi (A3) eşikleriyle ölçülür. Önbellek eklenirse kriter 1 bozulmamalıdır.
- **Yanlış markayı durdurmak:** pencere marka adını ve etkilenecek randevu sayısını gösterir; geri alma tek adımdır.
- **Salon habersiz kalır:** işletme e-postası yoksa e-posta gitmez; pencere bunu söyler, ekip telefonla arar.

## İş planı (PR'lar)
1. Bu belge ve T-189. Ürün sahibi onayı: verildi, 24 Aralık 2026.
2. Tasarım (bütün ekranlar ve e-postalar). Ürün sahibi onayı: verildi, 24 Aralık 2026.
3. Sözleşme (hepsi) ve `docs/alan/` güncellemeleri.
4. API: durum geçişleri, ortak denetim, açık uçlar, `MarkNoShows` koruması (1–4, 6, 8, 9).
5. Platform paneli: düğme, pencereler, şerit (8, 11). Acil durdurma bu PR'la kullanılabilir olur.
6. Salon paneli ve OMVILA İşletme ekranı (3, 11).
7. API: kalan sistem işleri, müşteri saat değişikliği, abonelik süresi, e-postalar (5, 7, 10).
8. Uçtan uca testler ve tasarım karşılaştırması.

`MarkNoShows` koruması düğmeden önce yayınlanır; aksi hâlde askıdaki salonun müşterileri "Gelmedi" sayılır (kriter 6).
