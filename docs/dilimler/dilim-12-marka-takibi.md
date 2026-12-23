# Dilim 12: Platform panelinde marka takibi

## Amaç
OMVILA ekibi bir markanın kuruluma başlayıp başlamadığını, OMVILA'yı kullanıp kullanmadığını ve aranması gerekip gerekmediğini platform panelinden görür. Bugün bu bilgi ancak veritabanına elle bakılarak çıkıyor. Ekran yalnız okur: marka verisi değişmez, salona bildirim gitmez. Varsayımlar: [T-185](../acik-sorular.md).

## Kapsam
**Parça 1: başladı mı?**
- **Kurulum kartı** (Özet): beş adım (İşletme, Çalışma saatleri, Hizmetler, Personel, Bağlantıyı paylaşma) ve "Tamam" / "Eksik". Adımlar salon panelindeki kurulum listesiyle aynı kuraldan gelir. Çalışma saati veya hizmet eksikse randevu alınamadığı yazar. Kurulumu biten markada kart görünmez.
- **Zaman çizelgesi** (Özet): kayıt, ilk hizmet, ilk randevu, ilk online randevu, ilk abonelik ödemesi. Olmayan adımda "Henüz yok". Çalışma saatinin girildiği an tutulmadığı için çizelgede yer almaz.
- **Son giriş** (Özet, Marka bilgileri): son giriş anı ve kişinin adı.
- **Etkinlik sekmesi:** son 30 günde açılan veya etkin olan oturumlar (kişi, rol, web veya İşletme uygulaması, giriş, son etkinlik, açık veya kapandı) ve İşletme uygulaması cihazları (platform, sürüm, son görülme).

**Parça 2: kullanıyor mu?**
- **Kullanım sekmesi:** son 8 haftanın randevu ve online randevu sayısı; son 30 günde kullanılan özellikler (kapora havalesi, kasa, paketler, sadakat kartı, hediye çeki, ürün satışı, İşletme uygulaması); son 30 günün iletilemeyen mesajları (neden, kanal, son gün, sayı).
- **Dikkat işaretleri:** marka detayında şerit, Markalar listesinde "Dikkat" sütunu. Her işaret nedenini yazar; puan yoktur.
- **"Dikkat isteyen" süzgeci** (Markalar): en az bir işareti olan markalar. Genel bakış › Dikkat isteyen markalar › "Tümü" bu süzgece gider.

**Kapsam dışı:** arama notu ve sorumlu kişi; 30 günden eski oturum geçmişi; IP adresi ve tarayıcı bilgisi; işaretler için bildirim veya e-posta (`ops.stalled_onboarding` olduğu gibi kalır); Genel bakış kartının nedenlerinin değişmesi.

## Dikkat işaretleri
Yalnız `Onboarding` ve `Active` markalarda hesaplanır. Eşikler [sureler-ve-ayarlar.md](../alan/sureler-ve-ayarlar.md)'dedir.

| İşaret | Kural |
|---|---|
| Ödeme gecikti | Abonelik `PastDue` (bugünkü kural) |
| Deneme bitiyor | Denemenin bitmesine 3 gün veya daha az (bugünkü kural); hiç randevu yoksa şeritte bu da yazar |
| Kontör bitti | Bakiye 0 (bugünkü kural) |
| Kurulum takıldı | Kayıttan `StalledOnboardingDays` gün sonra çalışma saati veya hizmet eksik |
| Giriş yok | `BrandAttention:InactiveDays` gündür hiçbir kullanıcı etkin değil |
| Randevu düştü | Son 7 günün randevusu, önceki 4 haftanın haftalık ortalamasının `AppointmentDropPercent`'inden az; ortalama en az `AppointmentDropMinWeekly` ise |
| Mesaj iletilemiyor | Son 7 günde en az `FailedMessageMinCount` mesaj ve denenenlerin en az `FailedMessagePercent`'i başarısız. Kontör yetersizliği sayılmaz; o "Kontör bitti" işaretidir |

## Ekranlar
`platform-paneli/`: PMarkaDetayKurulum, PMarkaDetayEtkinlik, PMarkaDetayEtkinlikBos, PMarkaDetayKullanim, PMarkaDetayKullanimBos, PMarkalarDikkat (yeni); PMarkaDetay, PMarkaDetayYonetici, PMarkaDetayKontor, PMarkaDetayKontorEkle, PMarkalar (güncellendi). Açık + koyu.

## Sözleşme
Eklemeler kırıcı değildir. İzin: `platform.brands.view`.
- `adminGetBrand` yanıtına `onboarding`, `timeline`, `lastSignIn`, `attention`.
- `GET /admin/brands/{brandId}/sessions` (`adminListBrandSessions`): imleçli oturumlar ve cihazlar.
- `GET /admin/brands/{brandId}/usage` (`adminGetBrandUsage`): haftalar, özellikler, iletilemeyen mesajlar.
- `adminListBrands`: `filter=NeedsAttention`, satırda `attention`.

## Gizlilik
- Oturum ve kullanım sekmesinin açılışı denetime yazılır (`View`, `Brand`, `changes.section` = `Sessions` / `Usage`).
- Yanıtlarda müşteri adı, telefon, IP, mesaj metni ve jeton bilgisi bulunmaz. Kullanım yalnız sayı döner.
- Oturum kaydı güvenlik amacıyla tutuluyordu; marka desteği için gösterilmesi [veri envanterine](../hukuk/kisisel-veri-envanteri.md) (O3) işlendi. Yeni kayıt ve yeni saklama süresi yok.

## Kabul kriterleri
1. **Kurulum:** Given yalnız kaydolmuş marka, When `adminGetBrand`, Then beş adımdan biri tamamdır ve randevu alınamadığı döner; beş adım tamamlanınca `onboarding` null olur ve kart görünmez.
2. **Oturumlar:** Given web'den girip çıkan sahip ve uygulamada oturumu açık personel, When `adminListBrandSessions`, Then iki satır döner: ilki kapanış anıyla, ikincisi açık. Jeton yenilemek yeni satır üretmez, son etkinliği ilerletir. Süresi dolan oturum kapanmış döner. Son 30 günde etkin olmayan oturum dönmez.
3. **Zaman çizelgesi:** Given ilk randevusu panelden, ikincisi online alınmış marka, Then ilk randevu ve ilk online randevu ayrı anlarla döner; ödeme yoksa `null`.
4. **Haftalık kullanım:** haftalar Pazartesi başlar (Europe/Istanbul), sekiz satırdır; taslak ve iptal sayılmaz; randevusuz hafta 0 döner.
5. **Özellikler:** Given son 30 günde bir kapora işaretlenmiş, paket satılmamış marka, Then kapora "kullanıyor", paketler "kullanmıyor" döner.
6. **İletilemeyen mesajlar:** `Failed` satırlar ve kontör yetersizliğinden atlananlar nedene ve kanala göre sayılır; telefon ve metin dönmez.
7. **Dikkat işaretleri:** her kural eşiğin iki yanında test edilir; marka detayı ve liste aynı işaretleri döner; askıdaki markada işaret yoktur.
8. **Süzgeç:** `NeedsAttention` yalnız işareti olan markaları döner; arama ve imleçle birlikte çalışır.
9. **Yetki ve izolasyon:** izni olmayan jeton 403, olmayan marka 404 alır; bir markanın yanıtında başka markanın oturumu, cihazı veya sayısı yoktur; iki yeni sekmenin açılışı denetime yazılır.
10. **Panel:** yeni sekmeler, boş hâller, şerit ve süzgeç tasarımla karşılaştırılır (açık + koyu).

## İş planı (PR'lar)
1. Bu belge, T-185, eşikler, envanter ve tasarım. Ürün sahibi onayı: verildi, 24 Aralık 2026.
2. Sözleşme (hepsi).
3. API: kurulum, zaman çizelgesi, son giriş (1, 3).
4. API: oturumlar ve cihazlar (2, 9).
5. Panel: Kurulum kartı, Zaman çizelgesi, Etkinlik (10). Parça 1 burada yayınlanabilir.
6. API: kullanım (4–6, 9).
7. API: dikkat işaretleri ve süzgeç (7, 8).
8. Panel: Kullanım, şerit, süzgeç; uçtan uca testler ve tasarım karşılaştırması (10).

Canlıya dağıtım açılıştan (26 Aralık 2026) sonradır.
