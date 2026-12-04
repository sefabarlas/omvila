# Kullanım koşulları ve İletişim: gerekçe (inceleme için)

Durum: **taslak, ürün sahibinin onayını bekliyor** (T-155). Hukukçu incelemesinden geçmedi; mevzuat araştırmasıyla yazıldı. Metnin kendisi `web/tanitim/content/kullanim-kosullari.json`, İletişim sayfası `web/tanitim/src/app/(site)/yasal/iletisim/page.tsx`.

Hizmet sağlayıcının kimliği depoda yazılmaz. `{AD_SOYAD}`, `{ADRES}`, `{EPOSTA}` KVKK metniyle aynı ortam değişkenlerinden (`NEXT_PUBLIC_VERI_SORUMLUSU_*`) derlemede dolar. İletişim sayfasındaki telefon (`NEXT_PUBLIC_ILETISIM_TELEFON`, E.164) ve vergi bilgisi (`NEXT_PUBLIC_ILETISIM_VERGI`) isteğe bağlıdır; boşsa satır çıkmaz. Şirket kurulunca ad yerine ticaret unvanı, vergi bilgisi yerine MERSİS no ve KEP adresi gelir.

## Dayanaklar

| Kaynak | Metne etkisi |
|---|---|
| 6563 sayılı Elektronik Ticaretin Düzenlenmesi Hakkında Kanun md. 3 ve Elektronik Ticarette Hizmet Sağlayıcı ve Aracı Hizmet Sağlayıcılar Hakkında Yönetmelik | İletişim sayfasında kolayca ve sürekli ulaşılabilir tanıtıcı bilgiler: ad soyad / unvan, adres, e-posta, telefon, vergi kimlik no veya MERSİS no. Sözleşme öncesi bilgi: koşullar ve fiyatlar sitede herkese açık; sürüm tarihi sayfada. |
| 6698 sayılı KVKK md. 3, 12 | Randevu verisinde işletme veri sorumlusu, OMVILA veri işleyen (H-02); veri güvenliği ve işletmenin aydınlatma yükümlülüğü. |
| 6563 sayılı Kanun md. 6 ve Ticari İletişim Yönetmeliği | Randevu mesajları işlem mesajı (H-01); kampanya iletisi için onay ve İYS kaydı işletmede. |
| 6502 sayılı TKHK md. 3, 68, 73 | İşletme hesabı ticari amaçla açıldığı için tüketici işlemi sayılmaz (varsayım 1). Müşteri uygulaması ücretsizdir; tüketicinin hakem heyeti ve tüketici mahkemesi yolu metinde açık bırakıldı. |
| 6098 sayılı TBK md. 115 | Sorumluluk sınırı kast ve ağır kusuru kapsamaz. |
| 6102 sayılı TTK md. 5/A | Ticari uyuşmazlıkta dava şartı arabuluculuk. |

## Ürün kurallarının metne yansıması

- **Ödeme yok** (kural 1): "OMVILA müşterilerden ödeme almaz, kart bilgisi istemez ve işletme adına para tutmaz." Kapora işletmenin IBAN'ına havale; işaretleme ve iade işletmede; uyuşmazlık müşteri ile işletme arasında.
- **Keşif yok** (kural 2): "OMVILA işletmeleri listelemez, aramaz veya önermez." "Yakında" bile denmez.
- **Veri işletmenin** (kural 5): başka işletme göremez; OMVILA kendi amacıyla kullanmaz.
- **Sağlık verisi yok** (kural 4): not alanına özel nitelikli veri yazılmaz; doğum yılı.
- **Kart ile abonelik** T-06'ya kadar anılmaz; ödeme havale/EFT ve açıklama kodu.
- Süreler metne gömülmez: deneme (`pricing.json` `trialDays`), gecikme (`pastDueGraceDays`), salt okunurdan iptal (`site.json` `readOnlyToCancelledDays`; sureler-ve-ayarlar.md `ReadOnlyToCancelledDays`).

## Varsayımlar (ürün sahibi onayı gerekir)

1. **TKHK işletme hesabına uygulanmaz.** İşletme hesabı ticari veya mesleki faaliyet için açılır; mesafeli sözleşmelerdeki cayma hakkı yazılmadı. Tek başına çalışan esnafın da bu kapsamda olduğu varsayıldı.
2. **İade yok:** abonelik ödenmiş dönemin sonunda biter, kısmi iade yapılmaz; kullanılmayan SMS kontörü paraya çevrilmez.
3. **Bildirim süreleri:** fiyat değişikliği en az 30 gün, koşullardaki önemli değişiklik en az 15 gün önce e-posta ve panelle bildirilir. Bu süreler ayar değil, sözleşme taahhüdüdür.
4. **Sorumluluk sınırı:** işletmelere karşı son 12 ayda ödenen abonelik ücreti; kast ve ağır kusur hariç.
5. **Askıya alma:** kural ihlalinde önceden bildirerek, acil durumda bildirmeden.
6. **Yetkili mahkeme:** işletmelerle uyuşmazlıkta arabuluculuktan sonra OMVILA'nın yerleşim yeri mahkemeleri. Şehir adı yazılmadı (adres ortamdan gelir).
7. **İletişim telefonu ve vergi bilgisi:** Yönetmelik telefonu ve vergi kimlik / MERSİS numarasını ister. Şahıs işletmesinde vergi kimlik numarası T.C. kimlik numarası olabileceği için depoya ve varsayılan derlemeye girmedi; sunucudaki ortam dosyasında `ILETISIM_TELEFON` ve `ILETISIM_VERGI` doldurulmalıdır (canlıya çıkıştan önce).
8. **Yanıt süresi:** İletişim sayfasında "iş günlerinde yanıtlarız" yazar; süre taahhüdü verilmedi.
9. **Onay:** koşullar şimdilik yalnız yayımlanır; kayıt formunda ayrı "kabul ediyorum" kutucuğu ve sürüm kaydı yok. Abonelik sözleşmesinin ispatı için kayıtta koşul sürümünün saklanması ayrı iştir (T-155 (3)).
