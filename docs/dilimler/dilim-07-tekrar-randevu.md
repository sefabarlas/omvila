# Dilim 7: Tekrar randevu listesi (C1)

## Amaç
Salon, olağan aralığını geçmiş ve yaklaşan randevusu olmayan düzenli müşterilerini panelde bir liste olarak görür, arar ve "Arandı" ile işaretler. **OMVILA bu müşterilere mesaj göndermez**; otomatik "geri dönün" SMS'i kampanya iletisidir ve D5'e (İYS, T-09) bağlıdır. Karar: [yol-haritasi.md](../urun/yol-haritasi.md) C1, [KARAR-GUNLUGU.md](../urun/KARAR-GUNLUGU.md) § Faz C kararları.

## Kapsam
- **Olağan aralık:** en az `RebookMinVisits` (3) tamamlanan randevusu olan müşterinin son `RebookIntervalSampleSize` (5) ziyareti arasındaki gün farklarının ortancası. Ziyaret = `Completed` randevunun şube yerel günü; aynı gündeki birden çok randevu tek ziyarettir. Değer `BrandCustomer.UsualVisitIntervalDays` olarak saklanır ve olaylarla yeniden hesaplanır (tamamlama, tamamlamanın geri alınması, birleştirme, KVKK silmesi).
- **Tekrar zamanı:** `bugün − LastVisitOn > UsualVisitIntervalDays × RebookOverdueFactor` (1,5), yaklaşan randevu yok (`Draft` ve `Cancelled` dışı, başlangıcı şimdiden sonra), son `RebookCalledSnoozeDays` (14) gün içinde "Arandı" işareti yok, müşteri engellenmemiş ve anonimleştirilmemiş. **Gecikme** = geçen gün − olağan aralık. **Sıra:** geçen gün / olağan aralık oranı büyükten küçüğe, eşitlikte son ziyaret eskiden yeniye, sonra kimlik.
- **Müşteriler › "Tekrar zamanı" çipi:** liste (müşteri ve telefon, son ziyaret günü + son hizmet ve personel, "N haftada bir", "N hafta gecikti", ziyaret sayısı, "Arandı"), boş hâl, açıklama şeridi.
- **"Arandı":** `RebookCalledUtc` ve `RebookCalledByUserId` yazılır, müşteri listeden düşer; tekrar basmak süreyi yeniler. Randevu alınınca müşteri kendiliğinden düşer (yaklaşan randevu koşulu).
- **Genel bakış › Dikkat isteyenler:** "6 müşterinin tekrar zamanı geldi · Burcu Aydın, Seda Yıldız ve 4 kişi daha", "Listeyi aç" çipi seçili Müşteriler'i açar. Liste boşken satır yok.
- **Yetki:** liste, satır ve "Arandı" `customer.phone.view` ister (İşletme sahibi, Şube yöneticisi). Personel rolünde yoktur (telefon maskeli; roller-yetkiler.md). Şube yöneticisi yalnız kendi şubelerinin müşterilerini görür (müşteri listesiyle aynı kapsam kuralı).
- **Demo verisi:** Kuaför Defne'de tekrar zamanı gelmiş 6 müşteri ve sınırda kalan (listeye girmeyen) 2 müşteri.

**Kapsam dışı:** müşteriye otomatik mesaj veya hatırlatma (D5); OMVILA İşletme uygulaması (tasarımı yok); müşteri kartında "Arandı: 3 Ara · Alya Kaya" gösterimi (tasarımda yok, bkz. Varsayımlar 3); hizmete göre önerilen tekrar süresi; marka bazında ayar ekranı.

## Ekranlar
`salon-paneli/`: MusterilerTekrar, MusterilerTekrarBos, Musteriler (çip), GenelBakis (Dikkat isteyenler satırı). Kurallar tuvaldeki yapışkan notta da yazar.

## Kabul kriterleri
1. **Olağan aralık:** Given müşterinin tamamlanan ziyaretleri 1 Eyl, 29 Eyl, 27 Eki, 24 Kas, 22 Ara (aralıklar 28, 28, 28, 28), When aralık hesaplanır, Then `UsualVisitIntervalDays = 28`. Aralıklar 21, 35, 28, 70 olan müşteride ortanca 31,5 → 32 (yukarı yuvarlanır). İkiden az aralığı (üçten az ziyareti) olanda değer `null`.
2. **Aynı gün:** Given aynı gün iki `Completed` randevusu olan müşteri, Then o gün tek ziyaret sayılır.
3. **Listeye giriş:** Given olağan aralığı 28 gün, son ziyareti 43 gün önce, yaklaşan randevusu yok, When `manageListRebookDueCustomers`, Then müşteri listededir, `overdueDays = 15`. Son ziyareti 42 gün önce olan (oran tam 1,5) listede değildir.
4. **Yaklaşan randevu:** Given 3. kriterdeki müşteri için `Confirmed` veya `PendingApproval` yarınki randevu, Then müşteri listede değildir; randevu iptal edilince yeniden listededir.
5. **Arandı:** Given listedeki müşteri, When `manageMarkCustomerCalled`, Then 204, müşteri listeden düşer ve 14 gün sonra (saat ilerletilerek) yeniden görünür. Listede olmayan müşteriye çağrı da 204'tür (süre başlar); başka markanın müşterisi 404.
6. **Sıra ve sayfa:** liste geçen gün / aralık oranına göre büyükten küçüğe döner; `limit` ve `cursor` ile sayfalanır; yanıtta `total` vardır (Genel bakış satırının sayısı).
7. **Yetki:** Personel rolüyle liste ve "Arandı" 403; şube yöneticisi başka şubenin müşterisini görmez.
8. **Yeniden hesap:** tamamlama geri alınınca veya iki kart birleştirilince `UsualVisitIntervalDays` ve `LastVisitOn` yeniden hesaplanır; KVKK silmesinde `UsualVisitIntervalDays`, `RebookCalledUtc`, `RebookCalledByUserId` boşalır.
9. **Panel listesi:** "Tekrar zamanı" çipi seçilince MusterilerTekrar düzeni gelir; "Arandı" basılınca satır listeden kalkar ve "Burcu Aydın arandı olarak işaretlendi." bildirimi görünür; liste boşken MusterilerTekrarBos.
10. **Genel bakış:** listede en az bir müşteri varken Dikkat isteyenler'de satır ve ilk iki ad görünür, "Listeyi aç" çipi seçili Müşteriler'i açar; liste boşken veya `customer.phone.view` yoksa satır yoktur.
11. **Mesaj yok:** "Arandı" ve liste hiçbir bildirim (SMS, push, e-posta) üretmez (outbox'a satır düşmez).

## Uçtan uca ve tasarım
- `web/salon-panel/e2e/tekrar.e2e.ts` (kriter 9, 10), `ekranlar.e2e.ts`'e MusterilerTekrar ve MusterilerTekrarBos.
- API: `UsualVisitIntervalTests` (alan; 1, 2), `RebookDueTests` (entegrasyon; 3–8, 11).
- Tasarım karşılaştırması: `dilim-07-tasarim-karsilastirma.md` (açık + koyu).

## Varsayımlar
Ürün sahibi dilimi 9 Aralık 2026'da kapattı; aşağıdaki varsayımlar bu kapanışla onaylandı.

1. Eşik ve süreler marka ayarı değil, platform varsayılanıdır (`sureler-ve-ayarlar.md` § Tekrar randevu); ayar ekranı tasarımda yok.
2. Ortanca çift sayıda aralıkta iki ortanın ortalamasıdır, yukarı yuvarlanır.
3. Müşteri kartında "Arandı" bilgisi tasarımda yok; bu dilimde yalnız alanlar saklanır. Gösterim istenirse önce MusteriKarti tasarımı güncellenir.
4. Sözlükteki "Ortalama aralık 34 gün" (son 10 ziyaretin ortalaması) ayrı bir göstergedir ve uygulanmadı; C1 "olağan aralık" (ortanca) kullanır.
5. Üründe tamamlamayı geri alma akışı yoktur (yalnız gelmemeyi geri alma vardır); kriter 8'deki "tamamlama geri alınınca" böyle bir akış eklenirse geçerlidir. Bugün aralık tamamlamada (`AppointmentCompleted` olayı, `RecomputeUsualVisitInterval`) ve birleştirmede yeniden hesaplanır, demo verisinde geri doldurulur (`ICustomerVisitIntervals.RecomputeBrandAsync`). Canlıda geri doldurma gerekmez (henüz canlı veri yok); test sunucusunda `--role=seed --reset` yeterlidir.
6. Müşteri listesinin şube kapsamı yoktur; tekrar listesinde şube yöneticisi (kapsamı bütün şubeler olmayan çağıran) yalnız son tamamlanan ziyareti kendi şubelerinde olan müşterileri görür ve yalnız onları "Arandı" işaretleyebilir (diğerleri 404).
7. Telefonu olmayan kart (kapıda sıradan açılan) aranamayacağı için listede yoktur. Liste sayfalaması sıradaki konuma göredir (opak imleç); sayfalar arasında liste değişirse bir satır atlanabilir veya tekrar edebilir.
