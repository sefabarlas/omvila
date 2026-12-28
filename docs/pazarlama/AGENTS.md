# Pazarlama ve satış: ajan rehberi

Kaynaklar bu klasörde, bitmiş dosyalar ve salon bilgileri ürün sahibinin Google Drive'ındaki `OMVILA` klasöründe durur (ürün sahibi kararı, 28 Aralık 2026).

## Neyin yeri neresi
| İçerik | Asıl yeri | Diğer yerde |
|---|---|---|
| Video, gönderi, sunum ve görüşme kâğıdı kaynakları (HTML, betik, ekran görüntüsü) | Depo | — |
| Satış metinleri, reels planı | Depo | Satış metinleri Drive'a okuma kopyası olarak gider |
| Bitmiş video, kapak, gönderi görseli, PDF | Drive | Yerelde üretilir, `.gitignore`'dadır |
| Salon takip tablosu, görüşme notları, salon yetkilisinin adı ve telefonu | **Yalnız Drive** | Depoya, PR'a, commit iletisine ve oturum belleğine yazılmaz |

## Drive düzeni
```text
OMVILA/
├── Pazarlama/
│   ├── Reels/            <ad>.mp4, Kapaklar/<ad>.png, Öne Çıkanlar/
│   └── Gönderiler/       <ad>/01.png …
└── Satış/
    ├── Belgeler/         sunum, görüşme kâğıdı, takip metinleri
    └── Salon takibi/     salon-takip.xlsx (paylaşılmaz)
```

## Kurallar
- **Aktarım yalnız betikle:** bir çıktıyı üreten veya yenileyen iş, sonunda `drive-aktar.py`'yi önce yazmadan, sonra `--yaz` ile çalıştırır. Elle kopyalama ve Drive bağlayıcısıyla yükleme yok: bağlayıcı var olan dosyanın içini değiştiremez, ikinci kopya oluşur.
- **Tek yön:** depodan Drive'a. Drive'daki kopyada yapılan düzeltme bir sonraki aktarımda ezilir; metin değişikliği depoda yapılır.
- **Tek istisna `salon-takip.xlsx`:** aslı Drive'dadır, betik üstüne yazmaz. Ajan bu dosyayı yalnız ürün sahibi isteyince açar ve değiştirir; önce dosyanın başka yerde açık olmadığını sorar.
- **`OMVILA` klasörünün dışına çıkılmaz.** Drive ürün sahibinin kişisel hesabıdır; diğer dosyaları okunmaz, listelenmez.
- **Silme ve paylaşma yok:** Drive'da dosya silmek, taşımak veya paylaşmak ürün sahibinin işidir.
- Metin kuralları ve söz verilmeyecekler kök `AGENTS.md` § 1 ve § 5'tedir; satışta ayrıca [takip-metinleri.md](satis-gorusmesi/takip-metinleri.md) § Söz vermeyin.

## Komutlar
```bash
python3 docs/pazarlama/drive-aktar.py          # ne aktarılacağını göster
python3 docs/pazarlama/drive-aktar.py --yaz    # aktar
(cd docs/pazarlama/salon-sunumu && ./pdf-uret.sh)
(cd docs/pazarlama/satis-gorusmesi && ./pdf-uret.sh)
```
