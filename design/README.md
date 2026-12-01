# design/: tasarım referansı (salt okunur)

Bu klasör kod yazan ajanlar için **referanstır**. Asıl kaynak claude.ai tasarım tuvalleridir; görünümü değiştiren her iş önce tuvali, sonra buradaki görüntüleri günceller, kod en son gelir ([docs/standartlar/tasarim-akisi.md](../docs/standartlar/tasarim-akisi.md)). `ekranlar/` ve `ekran-envanteri.md` bu akışla düzenlenir; `tasarim-sistemleri/` yalnız ürün sahibi onayıyla değişir (`.claude/settings.json` düzenlemeyi engeller).

| Yol | İçerik |
|---|---|
| `ekranlar/<yüzey>/<Ekran>.png` | Her ekranın açık teması; `<Ekran>Koyu.png` koyu teması. Ad akışı anlatır (`YROnay` → `YRHavale` → `YRBasari`); `…Bos` boş hâl |
| `ekran-envanteri.md` | Ekran → ne → dilim → API işlemleri tablosu |
| `tasarim-sistemleri/marka/` | Marka sistemi: logo kuralları, renk, tipografi, ses ve ton, SVG logolar (`logo-dosyalari/`) |
| `tasarim-sistemleri/panel/` | Web panel sistemi: README (kurallar), `tokens.json`, bileşen README'leri ve React önizlemeleri |
| `tasarim-sistemleri/mobil/` | Mobil sistem: README, `flutter.md`, `tokens.json`, `flutter/omvila_theme.dart.txt`, bileşen README'leri |

Tokenların çalışan kopyası `packages/design-tokens/` içindedir. Kod yalnız oradan beslenir.

Canlı tasarım tuvallerinin (düzenlenebilir hâl) bağlantıları [tasarim-akisi.md § 1](../docs/standartlar/tasarim-akisi.md#1-tasarım-nerede-durur) tablosundadır.
