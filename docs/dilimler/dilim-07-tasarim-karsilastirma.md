# Dilim 7: uçtan uca akış ve tasarım karşılaştırması

Dilim 7 (tekrar randevu listesi, [dilim-07-tekrar-randevu.md](dilim-07-tekrar-randevu.md)) ekranlarının tasarımla karşılaştırma kaydı, panel akışının uçtan uca testi ve kabul kriterlerinin test eşlemesi. Yöntem önceki dilimlerdeki gibi ([dilim-06-tasarim-karsilastirma.md](dilim-06-tasarim-karsilastirma.md)): görüntüler Playwright ile alınır ve `design/ekranlar/` altındaki görüntüyle yan yana gözle karşılaştırılır (açık + koyu); otomatik piksel karşılaştırması yok.

- Salon paneli: `pnpm --filter @omvila/salon-panel e2e` → `web/salon-panel/e2e-results/ekranlar/` (`e2e/ekranlar.e2e.ts`, `e2e/tekrar.e2e.ts`). Masaüstü 1440×900; MusterilerTekrar 899 kırılımı da alınır. Saat sabit: Çarşamba 25 Kasım 2026 12:10 İstanbul.
- Bu dilimde mobil ekran, e-posta ve rezervasyon sayfası değişikliği yok.

## Kritik akış

| Akış | Parça | Test | Kapsadığı |
|---|---|---|---|
| Genel bakış → liste → Arandı (KK9, KK10) | Salon (web) | `web/salon-panel/e2e/tekrar.e2e.ts` | Dikkat isteyenler'de "3 müşterinin tekrar zamanı geldi" ve ilk iki ad; "Listeyi aç" `?filtre=tekrar-zamani` ile çipi seçili Müşteriler'i açar; "Arandı" isteği gider, bildirim çıkar, satır ve sayı düşer; Genel bakışa dönünce satır "2 müşteri" yazar. |
| KK9 | Salon (birim) | `web/salon-panel/src/features/customers/rebook.test.tsx` | Çip "Gelmeme riski"nden sonra; satır metinleri (son ziyaret, hizmet · personel, olağan aralık, gecikme, ziyaret); sıra sunucudan; satır kartı açar, "Arandı" açmaz; boş hâl ve "Tüm müşterileri gör"; `customer.phone.view` yoksa çip yok ve adresle de normal liste; aramaya yazınca normal aramaya dönüş. |
| KK10 | Salon (birim) | `web/salon-panel/src/features/overview/overview.test.tsx` (`tekrar zamanı satırı`), `attention-lines.test.ts` | Satır metni ve "Listeyi aç"; liste boşken veya `customer.phone.view` yoksa satır yok; "ve N kişi daha" ile tekil/çoğul alt metin. |
| KK1, KK2 | API (alan + entegrasyon) | `api/tests/Omvila.Modules.Customers.Tests/UsualVisitIntervalTests.cs`; `Omvila.Api.IntegrationTests/VisitIntervalTests.cs` (`Completion_RecomputesInterval_SameDayIsOneVisit`); `Omvila.Modules.Scheduling.IntegrationTests/VisitDaysTests.cs` | Ortanca, yukarı yuvarlama, üçten az ziyarette `null`; aynı gün tek ziyaret; tamamlamada yeniden hesap. |
| KK3, KK6, KK11 | API | `RebookDueTests.Criteria3_6_11_OverdueOnly_SortedByRatio_Paged_NoMessages` | Oran tam 1,5'te listede değil, üstünde `overdueDays`; orana göre sıra, `limit`/`cursor`, `total`; outbox'a satır düşmez. |
| KK4 | API | `RebookDueTests.Criterion4_UpcomingAppointment_HidesUntilCancelled` | Yaklaşan randevu gizler, iptalde geri gelir. |
| KK5 | API | `RebookDueTests.Criterion5_Called_HiddenFor14Days_UnlistedIs204_OtherBrandIs404` | 204, 14 gün gizli, listede olmayana 204, başka marka 404. |
| KK7 | API | `RebookDueTests.Criterion7_StaffIs403_BranchManagerSeesOwnBranchOnly` | Personel 403; şube yöneticisi yalnız kendi şubesindeki son ziyareti görür. |
| KK8 | API | `VisitIntervalTests.Merge_RecomputesFromCombinedHistory_ErasureClearsRebookFields` | Birleştirmede birleşik geçmişten yeniden hesap; KVKK silmesinde üç alan boşalır. Tamamlamayı geri alma akışı yok (dilim belgesi varsayım 5). |

## Ekranlar

| Ekran | Görüntü | Sonuç |
|---|---|---|
| MusterilerTekrar | `MusterilerTekrar`, `MusterilerTekrarKoyu`, `TabletDikeyMusterilerTekrar899` | Uyuyor: çip sırası ve seçili hâli, bilgi kutusu ve metni, sütunlar (Müşteri, Son ziyaret ve "hizmet · personel", Olağan aralık, Gecikme rozeti, Ziyaret, "Arandı", ok), alt satır "6 müşteri · gecikmeye göre sıralı". Farklar: tasarımdaki personel adı "Alya" demo verisinde "Defne" (yasaklı ad kuralı, T-133); deneme ve kontör şeritleri demo oturumundan gelir (tasarımda yok, diğer Müşteriler görüntülerindeki gibi). 899 px'te arama çiplerin altına iner, tablo sığar. |
| MusterilerTekrarBos | `MusterilerTekrarBos`, `MusterilerTekrarBosKoyu` | Uyuyor: telefon ikonu, başlık, açıklama ve "Tüm müşterileri gör". Kart iç boşluğu MusterilerBos ile aynı ortak boş hâl kartından gelir; tasarımdakinden birkaç piksel yüksek. |
| GenelBakis (Dikkat isteyenler) | `GenelBakis`, `GenelBakisKoyu` | Uyuyor: dördüncü satır telefon ikonu (marka zemini), "6 müşterinin tekrar zamanı geldi", "Burcu Aydın, Seda Yıldız ve 4 kişi daha · olağan aralıklarını geçtiler", "Listeyi aç". |

## Açık kalanlar

- Liste ve satır şube seçicisine göre süzülmez: kapsam kullanıcının yetkisinden gelir (dilim belgesi varsayım 6). Şube yöneticisi yalnız kendi şubelerini görür; sahip tüm markayı görür.
