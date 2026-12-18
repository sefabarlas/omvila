# Tasarım akışı: önce tasarım, sonra kod

Tasarım ile çalışan uygulama aynı şeyi göstermelidir. Görünümü değiştiren her iş önce tasarımı günceller, sonra kodu. Bu belge kuralı, tasarımın nerede durduğunu ve tasarımın nasıl güncellendiğini anlatır.

## 1. Tasarım nerede durur

| Yer | Ne | Kim düzenler |
|---|---|---|
| claude.ai tasarım tuvalleri (aşağıdaki tablo) | **Asıl kaynak.** Düzenlenebilir hâl; her ekranın açık ve koyu kopyası akış sırasıyla | Tasarım oturumu (Artifact aracıyla okunur ve yeniden yayınlanır) |
| `design/ekranlar/<yüzey>/<Ekran>.png`, `…Koyu.png` | Tuvalden alınmış görüntüler; kod yazan ajanın baktığı referans | Tuval güncellendikten sonra aynı PR'da |
| `design/ekran-envanteri.md` | Ekran → ne → dilim → API işlemleri | `scripts/gen_inventory.py` ile, ekran eklenince, çıkınca veya açıklaması değişince; elle düzenlenmez (CI `--check` ile denetler) |
| `design/tasarim-sistemleri/` | Token, bileşen kuralları | Yalnız ürün sahibi onayıyla, ayrı PR (düzenleme `.claude/settings.json`'da kapalı) |

| Tuval | Bağlantı | Yüzey klasörü |
|---|---|---|
| Salon paneli | https://claude.ai/artifact/T8BFpF8rtrY3Y11Zuzf6yP | `salon-paneli` |
| Platform paneli | https://claude.ai/artifact/6LoM3eQ8PZwqeA1GpvqpxC | `platform-paneli` |
| İşletme uygulaması | https://claude.ai/artifact/MGrtWkGQ331BvUkyg4CgqS | `isletme-uygulamasi` |
| Müşteri uygulaması | https://claude.ai/artifact/7aGdMX6iiwt33HBRuHpUo1 | `musteri-uygulamasi` |
| Rezervasyon sayfası | https://claude.ai/artifact/QBZeXus3Qs1z8vMUAtZaTw | `rezervasyon-sayfasi` |
| Bildirim ve dağıtım | https://claude.ai/artifact/34ETtiHNBZTw1bzt97S5HV | `bildirim-dagitim` |
| Tanıtım sitesi | https://claude.ai/artifact/LnTAHG6NQEwMFyaNT8Mdn8 | `tanitim-sitesi` |
| Panel tasarım sistemi | https://claude.ai/artifact/EVbyzxxWgUkgGcbjTgTi5w | `tasarim-sistemleri/panel` |
| Mobil tasarım sistemi | https://claude.ai/artifact/PSuijhAo8xZrnBtP8Gm4FC | `tasarim-sistemleri/mobil` |
| Marka sistemi | https://claude.ai/artifact/UjcgE6csipy5Yc1ccbvCTT | `tasarim-sistemleri/marka` |

## 2. Kural

Bir iş, tasarım görüntüsünde görünen bir şeyi değiştiriyorsa **önce tasarım** güncellenir:

- yeni ekran, sekme, pencere, yan panel veya boş/özel hâl;
- var olan ekrana yeni alan, buton, sütun, bölüm veya bileşen;
- düzen değişikliği (yer, sıra, gruplama, kırılımdaki davranış);
- görünen metnin anlamını değiştiren düzenleme (başlık, buton, açıklama);
- bileşenin görünümünü değiştiren düzenleme (`@omvila/ui-web`, `omvila_ui`).

Şunlar için tasarım güncellemesi gerekmez:

- kodu tasarıma yaklaştıran düzeltme;
- ses-tonu kuralına uyduran küçük metin düzeltmesi (ünlem, "lütfen" vb.);
- tasarımda karşılığı olan durum desenini (yükleniyor, hata) kullanan değişiklik;
- görünmeyen değişiklik (performans, erişilebilirlik etiketi, test).

Emin değilseniz tasarımı güncelleyin.

## 3. Adımlar

1. **Tuvali güncelleyin.** İlgili tuvali okuyun (Artifact `read`), ekranı açık ve koyu kopyasıyla değiştirin veya ekleyin, yeniden yayınlayın. Tasarım sistemi kurallarına uyun (semantik token, bileşen README'leri, ses-tonu). Tasarım sisteminde olmayan bir bileşen gerekiyorsa durun ve sorun.
2. **Görüntüleri depoya alın.** Ekranın `<Ekran>.png` ve `<Ekran>Koyu.png` görüntüsünü `design/ekranlar/<yüzey>/` altına koyun. Ad akışı anlatır; var olan adlandırmayı izleyin (`…Bos` boş hâl).
3. **Envanteri güncelleyin.** Yeni veya kalkan ekran varsa ya da ekranın açıklaması değiştiyse `scripts/gen_inventory.py`'deki listeyi güncelleyip çalıştırın. `ekran-envanteri.md` elle düzenlenmez; CI `python3 scripts/gen_inventory.py --check` ile farkı yakalar.
4. **Tasarım commit'i koddan önce gelir.** Aynı PR'da olabilir; ayrı ve önce gelen commit olur: `docs(<yüzey kapsamı>): <ekran> tasarımını güncelle`. Ürün sahibi PR'da tasarım commit'ini ayrıca görebilmelidir.
5. **Sonra kod.** Ekran yeni tasarıma göre yapılır ve [tanım-bitti](tanim-bitti.md) § Web/mobil ekranı uyarınca yan yana karşılaştırılır.

Tasarım değişikliği bir ürün kararı içeriyorsa (yeni özellik, akış değişikliği) koddan önce ürün sahibinin onayını bekler. AGENTS.md § 6 "tasarımda olmayan ekran veya özellik uydurmak" yasağı geçerlidir: tasarımı güncellemek, uydurulmuş özelliği meşrulaştırmaz.

## 4. Denetim

- PR açıklamasında "Tasarım" maddesi işaretlenir: tasarım güncellendi (tuval + görüntü) veya gerekmedi (neden).
- CI `tasarim` işi (`scripts/check_design_first.py`) görünümü değiştiren dosyalara (web `src/**/*.tsx|css`, Flutter `presentation/`, `shared/`, `app/`, `@omvila/ui-web`, `omvila_ui`; testler hariç) dokunan PR'da `design/ekranlar/` değişikliği arar. Yoksa açıklamada işaretli `- [x] Tasarım: gerekmedi, çünkü <neden>` satırı ister; ikisi de yoksa düşer. Açıklama düzenlenince yeniden koşar.
- İnceleme ajanı (`/inceleme`) görünümü değiştiren bir diff'te `design/ekranlar/` değişikliğini arar; yoksa ve § 2'deki istisnalara girmiyorsa engelleyici bulgu yazar.
- Ekranlar e2e'de (`web/*/e2e/ekranlar.e2e.ts`) ve Flutter golden/`integration_test`'lerinde tasarımdaki adla çekilir; fark yan yana gözle karşılaştırılır.

## 5. Bir kerelik eşitleme (Aralık 2026)

Dilim 1–6 hızlı geliştirildiği için uygulama tasarımdan ayrıldı. Eşitleme şöyle yürür (kayıt: [docs/tasarim-esitleme.md](../tasarim-esitleme.md)):

1. Güncel ekran görüntüleri alınır (web e2e, mobil `integration_test`).
2. Her yüzey için fark listesi çıkarılır; her fark **bilinçli** (tasarım güncellenir) veya **hata** (kod düzeltilir) diye işaretlenir. Karar ürün sahibinindir.
3. Bilinçli farklar tuvale işlenir, görüntüler depoya alınır. Hatalar ayrı `fix` PR'larıyla düzeltilir.
4. Eşitleme bitince § 2 kuralı istisnasız uygulanır.
