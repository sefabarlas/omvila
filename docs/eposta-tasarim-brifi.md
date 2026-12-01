# E-posta tasarım brifi

Bu belge, OMVILA e-postalarının tasarımını Claude'a hazırlatmak için yazıldı. Önce "Ortak tasarım dili" bölümünü, ardından istediğiniz e-postanın kartını verin. Örnek tasarım olarak `design/ekranlar/bildirim-dagitim/` klasöründeki dört dosyayı ekleyin: `EpostaOnay.png`, `EpostaDeneme.png`, `EpostaKontor.png`, `EpostaOdemeHata.png`.

Durum: tasarımlar yapıldı (tasarım tuvali "OMVILA Bildirim ve Dağıtım Varlıkları", E-posta satırları; 2026-12-01). Ürün sahibi kararları: "1 iş günü" eşleştirme sözü kalır (`PaymentNoticeMatchBusinessDays`, `docs/alan/sureler-ve-ayarlar.md`); OMVILA ekibine günlük kuyruk özeti e-postası eklenmez. Uygulama sırası: (1) ortak görünüm, A grubu ve mevcut üç e-posta (T-141); (2) C grubu; (3) D grubu ve B1. C6 (fatura) fiyat ve OMVILA banka hesabı kararını (S-14) bekler.

## Gruplar

| Grup | Ne | Adet |
|---|---|---|
| A | Bugün gönderiliyor ama tasarımı yok | 6 |
| B | Tasarımı var ama kodlanmadı | 1 |
| C | Yeni öneri: işletmeye | 11 |
| D | Yeni öneri: müşteriye (müşterinin e-posta adresi varsa) | 5 |

---

## Ortak tasarım dili (her istemde verin)

**Ürün:** OMVILA, kuaför, berber, güzellik salonu ve spa gibi randevuyla çalışan işletmeler için bir randevu ve salon yönetimi platformu. Pazar Türkiye, dil Türkçe.

**Yerleşim** (örnek dosyalardaki gibi):
- Üstte e-posta istemcisi görünümü: gönderen, konu ve önizleme metni.
- Gri zemin üzerinde beyaz, köşeleri yuvarlak, yaklaşık 600 px genişliğinde bir kart.
- Kartın içinde sırasıyla: logo ya da salonun baş harfleri, büyük başlık, bir iki cümlelik açıklama, öne çıkan özet kutusu, satır satır bilgi listesi, birincil buton (koyu yeşil) ve en çok bir ikincil buton (açık gri), uyarı ya da not kutusu (açık sarı), açık gri zeminde altbilgi.
- Öne çıkan özet kutusu iki renkte olabilir: randevu ve olumlu durum için koyu yeşil, para, kontör ve uyarı için açık sarı.

**Gönderen:**
- İşletmeye giden e-posta: "OMVILA <bildirim@omvila.com.tr>", logo OMVILA.
- Müşteriye giden e-posta: "Kuaför Defne <bildirim@omvila.com.tr>", logo salonun baş harfleri. Altbilgide şu cümle yer alır: "Bu e-postayı OMVILA, Kuaför Defne adına gönderdi."

**Ses tonu (kesin kurallar):**
- "Siz" diye hitap edilir.
- Ünlem ve emoji kullanılmaz.
- "Lütfen", "başarıyla", "kolayca" ve "sadece" kelimeleri geçmez.
- Butonlar fiille başlar: "Aboneliği aç", "Havale ile öde".
- Müşteriye "reddedildi" denmez, "iptal edildi" denir.
- Randevu durum adları sabittir: Onay bekliyor, Kapora bekleniyor, Onaylandı, Geldi, Tamamlandı, Gelmedi, İptal.

**Ürün kuralları (tasarımda da geçerli):**
- OMVILA ödeme almaz. Kart formu, "kartla öde" ya da "kartı güncelle" yoktur. Abonelik ödemesi havaleyle yapılır, kapora müşteriden salonun IBAN'ına havale edilir.
- WhatsApp geçmez. Sağlık bilgisi yazılmaz.
- Müşteriye kampanya e-postası gönderilmez; bütün e-postalar bilgilendirmedir. Müşteri e-postalarının altbilgisinde şu cümle bulunur: "Kampanya e-postası değildir; randevunuzla ilgili bilgilendirmedir."
- Plan fiyatları henüz belli değil. Tutar gereken yerde "örnek" olarak işaretli bir değer kullanın.
- Telefon "0532 123 45 67" biçiminde yazılır. Tarih "Salı, 25 Kasım 2026" ya da "25 Kasım", saat "14:30" biçimindedir. Para "1.250 ₺" biçiminde yazılır.

**Demo verisi (uydurma kişiler):**
- Salon: Kuaför Defne (Moda Cad. 42, Kadıköy)
- Sahip: Defne Kaya
- Personel: Mert Demir, Can Yücel
- Müşteriler: Ayşe Yılmaz, Selin Kara
- Örnek görsellerde başka bir salon ve kişi adı görünüyor; o adı kullanmayın, yerine "Defne" yazın.

**Teslim:** her e-posta için açık tema, 600 px genişlik, koyu tema tasarımı istenmiyor. Kodlamada HTML ve aynı içeriğin düz metin hâli birlikte üretilecek; tasarımın sade HTML'e dökülebilmesi gerekiyor (tablolarla yerleşim, web fontu zorunlu değil).

---

## A. Bugün gönderiliyor ama tasarımı yok

Bu e-postaların metinleri kodda hazır ([EmailTemplates.cs](../api/src/Modules/Notifications/Omvila.Modules.Notifications/Templates/EmailTemplates.cs)). Tasarım gelince yalnız görünüm değişir.

### A1. Havaleniz eşleşti (`owner.payment_notice_matched`)
- **Alıcı ve tetikleyici:** işletme sahibi. OMVILA ekibi, salonun bildirdiği havaleyi banka hareketiyle eşleştirdiğinde gider.
- **İki çeşidi var:**
  - Abonelik havalesi. Önizleme: "Abonelik ödemeniz alındı; aboneliğiniz aktif." Metin: "Aboneliğiniz aktif; faturanızı Abonelik sayfasında görebilirsiniz."
  - Kontör havalesi. Önizleme: "5.000 SMS kontörü hesabınıza eklendi." Satır: "Eklenen · 5.000 SMS". Yeni bakiyeyi de gösterin.
- **Konu:** Havaleniz eşleşti
- **Buton:** Aboneliği aç
- **Özet kutusu:** yeşil (olumlu durum).

### A2. Havaleniz bulunamadı (`owner.payment_notice_not_found`)
- **Konu:** Havaleniz bulunamadı
- **Önizleme:** Bildirdiğiniz havale OMVILA hesabında görünmüyor.
- **İçerik:**
  - "OMVILA ekibinin notu: …" kutusu (not girilmediyse bu kutu yoktur).
  - "Dekontu ve açıklama kodunu kontrol edip havaleyi yeniden bildirebilirsiniz. Abonelik durumunuz değişmedi."
  - Açıklama kodunu öne çıkarın (örnek: ABN-KD-4821).
- **Buton:** Yeniden bildir

### A3. Havale bildiriminiz reddedildi (`owner.payment_notice_rejected`)
- **Konu:** Havale bildiriminiz reddedildi
- **Önizleme:** Bildirim yinelenen veya geçersiz bulundu.
- **İçerik:** "OMVILA ekibinin notu: …" (bu e-postada not her zaman vardır). Ardından: "Ödemeniz henüz eşleşmediyse havaleyi doğru açıklama koduyla yeniden bildirebilirsiniz."
- **Buton:** Aboneliği aç

### A4. SMS gönderen adınız onaylandı (`owner.sms_sender_approved`)
- **Konu:** SMS gönderen adınız onaylandı
- **Önizleme:** SMS'leriniz bundan sonra KUAFORDEFNE adıyla gider.
- **İçerik:** onaylanan adı büyük ve öne çıkmış yazın. Yanına telefonda bir SMS örneği koyun: gönderen KUAFORDEFNE, metin "Kuaför Defne: Randevunuz onaylandı…".
- **Buton:** Ayarları aç

### A5. SMS gönderen adınız onaylanmadı (`owner.sms_sender_rejected`)
- **Konu:** SMS gönderen adınız onaylanmadı
- **Önizleme:** Önceki gönderen adınız kullanılmaya devam ediyor.
- **İçerik:**
  - "Neden: …" kutusu.
  - "Adı düzeltip Ayarlar → Bildirimler ve SMS'ten yeniden başvurabilirsiniz."
  - Şu an kullanılan adı (OMVILA) gösterin.
- **Buton:** Ayarları aç

### A6. Verileriniz hazır (`owner.data_export_ready`)
- **Alıcı:** dışa aktarma isteğini yapan kişinin formda yazdığı adres.
- **Konu:** Verileriniz indirilmeye hazır
- **Önizleme:** Bağlantı 8 Aralık'a kadar geçerli.
- **İçerik:**
  - Arşivdeki dosyalar satır satır: müşteriler.csv, randevular.csv, ödemeler.csv.
  - Bağlantının geçerlilik tarihi.
  - Güvenlik notu: "Bağlantıyı paylaşmayın; dosyada müşterilerinizin kişisel verileri var."
- **Buton:** Arşivi indir

---

## B. Tasarımı var ama kodlanmadı

### B1. Randevunuz onaylandı (`appointment.confirmed.email`), müşteriye
- Tasarım `EpostaOnay.png` dosyasında hazır. Yeniden tasarım gerekmiyor; yalnız adları değiştirin.
- **Not:** rezervasyon sayfası üyeliksiz ve yalnız telefon istiyor. E-posta adresi yalnız müşteri uygulamasının profilinde ya da salonun müşteri kartında var, bu yüzden bu e-posta az kişiye ulaşır.

---

## C. Yeni öneri: işletmeye

Öncelik: **Y** yüksek, **O** orta, **D** düşük. Bütün öneriler mevcut bir olaya ya da duruma dayanıyor.

### C1. Hoş geldiniz: kurulum (Y)
- **Tetikleyici:** kayıt tamamlanıp işletme e-postası girildiğinde, bir kez.
- **Konu:** Kuaför Defne OMVILA'da
- **Önizleme:** Rezervasyon bağlantınız hazır; ilk randevuyu almak için üç adım kaldı.
- **İçerik:**
  - Rezervasyon bağlantısı `omvila.com/kuafor-defne` ve QR kodu.
  - Kurulum listesi: hizmetler, çalışma saatleri, personel, kapora hesabı (yapılanlar işaretli).
  - Deneme süresinin bitiş tarihi.
- **Butonlar:** Paneli aç (birincil), Bağlantıyı paylaş (ikincil)

### C2. Panel salt okunur oldu (Y)
- **Tetikleyici:** abonelik ReadOnly durumuna geçtiğinde (gecikme süresi doldu).
- **Konu:** Paneliniz salt okunur
- **Önizleme:** Yeni randevu, online rezervasyon ve SMS durdu. Ödeme gelince hemen açılır.
- **İçerik:**
  - Duranlar ve sürenler iki sütunda. Duranlar: yeni randevu, online rezervasyon, SMS. Sürenler: mevcut randevuları görme, verileriniz.
  - İptale kalan gün sayısı.
  - Havale bilgisi: açıklama kodu ABN-…
- **Buton:** Havale ile öde
- Özet kutusu sarı.

### C3. Salt okunur olmadan önceki son gün (O)
- **Tetikleyici:** salt okunura geçmeden 1 gün önce. C2'nin hatırlatması.
- **Konu:** Paneliniz yarın salt okunur olacak
- **İçerik:** kısa tutun: tarih, ne durur, havale kodu.
- **Buton:** Havale ile öde

### C4. Abonelik iptal edildi, arşiv tarihi (Y)
- **Tetikleyici:** abonelik Cancelled durumuna geçtiğinde.
- **Konu:** OMVILA aboneliğiniz iptal edildi
- **İçerik:**
  - Hesabın arşivleneceği tarih.
  - Bu tarihe kadar verilerin dışa aktarılabileceği bilgisi.
  - Ödeme yapılırsa geri açılacağı bilgisi.
- **Butonlar:** Verileri dışa aktar (birincil), Havale ile öde (ikincil)

### C5. Hesabınız 7 gün sonra arşivlenecek (O)
- **Tetikleyici:** arşivden 7 gün önce.
- **İçerik:** C4'ün son hatırlatması; verileri dışa aktarma vurgulanır.
- **Buton:** Verileri dışa aktar

### C6. Faturanız hazır (O; fiyat kararından (S-14) sonra devreye girer)
- **Tetikleyici:** dönem faturası kesildiğinde.
- **Konu:** Kasım 2026 faturanız
- **İçerik:**
  - Fatura numarası, dönem, plan, tutar (KDV dahil, örnek değer), vade.
  - Havale bilgisi: alıcı, IBAN, açıklama kodu.
- **Butonlar:** Faturayı indir (PDF), Havale ile öde

### C7. Havale bildiriminiz alındı (O)
- **Tetikleyici:** salon panelde "Havaleyi bildirdim" dediğinde.
- **Konu:** Havale bildiriminiz alındı
- **Önizleme:** OMVILA ekibi inceleyip size haber verecek.
- **İçerik:** bildirilen tutar, tarih, açıklama kodu, dekont var/yok, ne zaman yanıt verileceği. A1–A3 bu sürecin sonucudur.
- **Buton:** Aboneliği aç

### C8. SMS kontörünüz bitti (Y)
- **Tetikleyici:** yetersiz kontör yüzünden ilk SMS atlandığında, günde en çok bir kez.
- **Konu:** SMS kontörünüz bitti; SMS'ler gönderilmiyor
- **İçerik:**
  - Bugün gönderilemeyen SMS sayısı.
  - Gönderilmeyenler: onay, hatırlatma, bekleme listesi.
  - Push bildirimlerinin sürdüğü bilgisi.
  - Kontör havalesi kodu KNT-…
- **Buton:** Kontör paketi al
- Mevcut "Kontör azaldı" e-postasının sert çeşidi; özet kutusu sarı, bakiye 0.

### C9. Haftalık özet (O)
- **Tetikleyici:** her pazartesi 09:00, şubenin saat diliminde. İşletme isterse kapatabilir.
- **Konu:** Geçen hafta Kuaför Defne: 64 randevu
- **İçerik:**
  - Tamamlanan, gelmeyen ve iptal edilen randevu sayısı.
  - Net tahsilat.
  - Doluluk yüzdesi.
  - Yeni müşteri sayısı.
  - Ortalama puan ve yeni değerlendirme sayısı.
  - Personele göre kısa tablo.
  - Önceki haftaya göre değişim (ok yerine "+12" gibi metin).
- **Buton:** Raporları aç
- **Boş hafta:** sahte sayı gösterilmez; "Geçen hafta randevu yok" yazar.

### C10. Yanıtlanmayan talepler (O)
- **Tetikleyici:** her gün 09:00. Önceki gün onay süresi dolduğu için iptal olan talep varsa gider.
- **Konu:** Dün 3 randevu talebi yanıtlanmadığı için iptal oldu
- **İçerik:**
  - Talepler liste hâlinde: müşteri adı "Ad S." biçiminde, hizmet, saat.
  - Kısa öneri: onay süresini uzatmak ya da talepleri onaysız almak için Ayarlar.
- **Butonlar:** Onay bekleyenleri aç, Ayarları aç

### C11. Google Takvim bağlantısı koptu (D)
- **Alıcı ve tetikleyici:** işletme sahibi. Bir personelin bağlantısı TokenExpired durumuna geçtiğinde.
- **Konu:** Mert Demir'in Google Takvim bağlantısı koptu
- **İçerik:** randevuların o takvime artık aktarılmadığı bilgisi ve personelin yeniden bağlanması gerektiği.
- **Buton:** Personeli aç

**Eklenmedi (ürün sahibi kararı, 2026-12-01):** OMVILA ekibine günlük onay kuyruğu özeti. Ekibe ayrı bildirim yok; kuyruk platform panelindeki rozetle izleniyor (T-116).

---

## D. Yeni öneri: müşteriye (e-posta adresi varsa)

Bu e-postalar SMS ve push'un yerine geçmez, onlara eklenir. E-posta gönderimi salonun SMS kontöründen düşmez. Hepsi B1'deki görünümü (`EpostaOnay.png`) kullanır: salonun baş harfleri, koyu yeşil randevu kutusu, hizmet satırları.

### D1. Talebiniz alındı (`appointment.requested`)
- **Konu:** Talebiniz alındı · Sal 25 Kas 14:30
- **Özet kutusu:** "ONAY BEKLİYOR", saat ve tarih.
- **İçerik:** "Salon onayladığında size haber vereceğiz." Hizmetler. Varsa kapora bilgisi (havale bilgisi SMS'te gider; burada yalnız "Kapora bekleniyor · 150 ₺").
- **Buton:** Talebi görüntüle

### D2. Randevunuzun saati değişti (`appointment.rescheduled`)
- **İçerik:** eski saat üstü çizili, yeni saat koyu yeşil kutuda.
- **Butonlar:** Randevuyu görüntüle, Takvime ekle

### D3. Randevunuz iptal edildi (`appointment.cancelled_by_salon`, `appointment.declined`, `appointment.approval_expired`)
- **Konu:** Randevunuz iptal edildi · Sal 25 Kas 14:30
- **İçerik:**
  - Kapora alınmışsa "Kapora iadesi için salon sizinle iletişime geçecek."
  - Tona dikkat: "reddedildi" yazılmaz.
- **Buton:** Başka bir saat seç (rezervasyon sayfasına gider)
- Özet kutusu gri ya da nötr; kırmızı kullanılmaz.

### D4. Randevunuz yarın (`appointment.reminder`, 24 saat önce)
- **İçerik:** saat, adres, personel, salonda ödenecek tutar, değişiklik ve iptal kuralı.
- **Butonlar:** Yol tarifi, Randevuyu görüntüle

### D5. Hesabınız silindi (müşteri uygulaması, KVKK)
- **Tetikleyici:** müşteri uygulamadan hesabını sildiğinde. Gönderen OMVILA, salon değil.
- **Konu:** OMVILA hesabınız silindi
- **İçerik:**
  - Silinen veriler.
  - Salonların yasal süre boyunca tuttuğu işlem kayıtları.
  - İptal edilen yaklaşan randevular.
- **Buton:** yok (bilgilendirme)

---

## İstem örneği

> Ekteki dört OMVILA e-posta tasarımıyla aynı dilde, aşağıdaki brif için 600 px genişliğinde, açık temalı bir e-posta tasarımı hazırla. Ortak tasarım dilindeki kurallara uy.
>
> (Ortak tasarım dili bölümü) + (örn. C2 kartı)
