# ADR-0011: Canlı ortamın barındırılması

- Durum: Kabul edildi
- Tarih: 2026-12-08
- Karar veren: Ürün sahibi (T-07)

## Bağlam
Canlı ortamın yeri açıktı (T-07, 🔴). Karar günlüğü canlının Türkiye'deki sunucularda çalışacağını söylüyor (yurt dışı aktarımı azaltmak için; aydınlatma taslağı da buna göre yazıldı). Geriye kalan soru yurt içinde hangi modelin seçileceğiydi. Kısıtlar:

- Şirket henüz tescilli değil; sağlayıcı şahıs adına satın alınabilmeli ve TL fatura kesebilmeli.
- Test sunucusu (Hostinger VPS, Almanya) Docker Compose + Caddy ile çalışıyor; uygulama tek imaj, rollerle (`--role=api|worker|migrate`).
- `guvenlik-kvkk.md`: günlük tam yedek + en az 7 günlük PITR, ayda bir geri yükleme denemesi.
- Yüklenen dosyalar `IFileStorage` arkasında; canlıda S3 uyumlu depo (T-08).
- Hata kayıtlarında kişisel veri bulunabilir; izleme hedefi barındırmayla birlikte seçilecekti (T-10).

Karşılaştırma (8 Aralık 2026'da bakılan kaynaklar; fiyatlar KDV hariç, sipariş öncesi yeniden doğrulanır):

| Seçenek | Fiyat (4 vCPU / 8 GB) | Yönetilen PostgreSQL | S3 uyumlu depo | Şahıs alımı, TL fatura |
|---|---|---|---|---|
| Yurt içi VDS (Natro, Turhost, Burti vb.) | Yaklaşık $25–45/ay | Yok | Sağlayıcıda genelde yok | Evet |
| Huawei Cloud TR-Istanbul | Sunucu ~$42/ay'dan (1 vCPU örneği); yönetilen PG 2 vCPU / 8 GB liste fiyatı ~$0,33/sa (≈ $240/ay) | Var | OBS | USD, kartla |
| Turkcell Bulut, Türk Telekom | Teklifle | Teklife bağlı | nDepo (S3 uyumluluğu belirsiz) | Kurumsal müşteri beklenir |
| Yurt dışı (Hostinger, Hetzner) | Ucuz | Kısmen | Var | Evet; yurt dışı aktarım (Kurul standart sözleşmesi + bildirim) |

Google Cloud'un Türkiye bölgesi (Turkcell ile) 2028–2029'da açılacak; bugün seçenek değildir.

## Karar
- **Sunucu:** yurt içi veri merkezinde (tercihen İstanbul) bir KVM VDS. Başlangıç boyutu 4 vCPU, 8 GB bellek, NVMe disk; anlık görüntü (snapshot) imkânı olan, şahıs adına TL e-arşiv faturalı bir sağlayıcı. Seçilen: **Burtinet VPS-3** (İstanbul, Mars veri merkezi; 80 GB NVMe başlangıç için yeterli çünkü dosyalar nesne deposunda). Ayrıntı [canli-ortam.md](../canli-ortam.md) § 1.
- **Yapı:** test ortamıyla aynı Docker Compose + Caddy yapısı (`deploy/production/`). PostgreSQL 17 aynı sunucuda kapsayıcıdadır; yönetilen veritabanı kullanılmaz.
- **Nesne depolama:** sunucu sağlayıcısından **farklı** bir yurt içi firmanın S3 uyumlu deposu. İki iş görür: veritabanı yedeklerinin sunucu dışı kopyası ve `IFileStorage` (logo, personel fotoğrafı, galeri, dekont). Seçilen: **sunucu.com.tr Nesne Depolama** (İstanbul, 100 GB; sürümleme ve nesne kilidi). Sunucu sağlayıcısı kaynaklı bir kayıpta veri başka firmada durur.
- **Yedek:** sürekli WAL arşivi + günlük tam yedek nesne deposuna (PITR), istemci tarafında şifreli.
- **İzleme (A2, T-10):** kendi sunucumuzda; hata ve günlük verisi yurt dışına çıkmaz. Harici SaaS (Sentry vb.) kullanılmaz.
- **Gizli değerler:** sunucuda `/srv/omvila/production.env` (izin 600), asıl kopya parola yöneticisinde. Canlı anahtarlar ayrı üretilir; test anahtarları canlıda kullanılmaz.
- **Dağıtım:** imajlar GitHub Actions'ta bir kez derlenip GHCR'a sürüm etiketiyle konur; önce test sunucusuna, aynı imaj özeti onaylı bir dağıtımla (GitHub Environment) canlıya. Canlı sunucuda derleme yapılmaz.

## Sonuçlar
- Olumlu: aylık maliyet düşük (seçilen ikili yaklaşık ₺1.355–1.705, KDV hariç), şirket şartı yok, veri Türkiye'de kalır, test sunucusunda denenmiş yapı aynen kullanılır.
- Olumsuz: veritabanının bakımı, yedeği, güncellemesi ve yüksek erişilebilirliği bizdedir. Tek sunucu: bakım sırasında kesinti olur, otomatik yük devri yoktur. Yurt içi VDS sağlayıcılarının SLA'sı zayıftır.
- Takip: A1'in uygulama adımları [canli-ortam.md](../canli-ortam.md)'de. Kodda gereken iki değişiklik: S3 uyumlu `IFileStorage` uygulaması (bugün yalnız `DiskFileStorage` var) ve web imajlarına derlemede gömülen API adresinin ortamdan bağımsız hâle getirilmesi (aynı imajın test ve canlıda çalışması için). İkincisi ve GHCR'dan özetle dağıtım: [ADR-0013](0013-ayni-imaj.md) (A9).
- Geçiş yolu: hacim büyür veya yüksek erişilebilirlik gerekirse veritabanı yönetilen bir yurt içi hizmete (ör. Huawei Cloud TR-Istanbul RDS) taşınır; uygulama yalnız bağlantı dizesi değişikliğiyle çalışır.

## Değerlendirilen alternatifler
- Huawei Cloud TR-Istanbul: yönetilen PG, OBS ve resmi SLA var; ancak bu aşama için yaklaşık 5–6 kat pahalı, USD ve kartla ödenir. Büyümede geçiş adayı.
- Turkcell Bulut, Türk Telekom: fiyat teklifle, kurumsal müşteri beklenir; şirket tescilini beklemek canlıyı Faz D'ye bağlar.
- Yurt dışı (bugünkü Hostinger, Hetzner): ucuz ve olgun; ancak karar günlüğüyle çelişir ve yurt dışı aktarım yükü getirir.
- Sentry (AB) ile hata izleme: kurulumu kolay; hata kayıtlarındaki kişisel veri yurt dışına aktarılır.
- Gizli değerlerin depoda şifreli tutulması (sops + age): değişiklik geçmişi verir ama ek araç ve anahtar yönetimi ister; tek kişilik ekipte dosya + parola yöneticisi yeterli.

## Kaynaklar
- Yurt içi VDS fiyatları: [Valebyte İstanbul VPS 2026](https://valebyte.com/en/blog/best-vps-in-istanbul-2026-review-and-prices/), [Turhost VDS 8](https://www.whtop.com/amp/plans/turhost.com/135431), [Natro VDS](https://www.natro.com/sunucu-kiralama/vds-sunucu), [Karekod VDS fiyatları](https://www.karekod.org/blog/vds-fiyatlari/)
- Huawei Cloud: [TR-Istanbul ECS maliyet örneği](https://support.huaweicloud.com/intl/en-us/bpwbw-ctf/bpwbw_02.html), [RDS for PostgreSQL](https://intl.huaweicloud.com/en-us/product/pg.html), [RDS faturalama (TR-Istanbul depolama birim fiyatı)](https://support.huaweicloud.com/intl/en-us/price-rds-mysql/rds_00_0006.html), [SLA](https://www.huaweicloud.com/intl/en-us/declaration-sg/sla.html)
- Turkcell: [Sanal veri merkezi](https://www.turkcell.com.tr/kurumsal/dijital-is-servisleri/bulut-servisleri/sanal-veri-merkezi), [nDepo](https://www.turkcell.com.tr/kurumsal/dijital-is-servisleri/bulut-servisleri/turkcell-ndepo)
- Seçilenler: [Burtinet sanal sunucu](https://burtinet.com/en/virtual-server), [sunucu.com.tr nesne depolama](https://sunucu.com.tr/nesne-depolama)
- Bakılan diğer adaylar: [sunucu.com.tr bulut sunucu](https://sunucu.com.tr/bulut-sunucu), [Verinox VDS](https://www.verinox.com.tr/sunucu/vds-sunucu), [Yalnız.net](https://yalniz.net/premium-vds-sunucu), [CloudRUX S3](https://www.cloudrux.com/tr/bulut/s3), [Tres Teknoloji](https://tresteknoloji.com/en/object-storage), [MAV Cloud](https://www.mavcloud.com.tr/hizmetlerimiz/s3-storage/), [Narbulut NOSS](https://narbulut.com/en/narbulut-object-storage-service-noss-s3/). Natro VDS Pro elendi: veri merkezi Hollanda'da.
- Google Cloud Türkiye bölgesi: [Google Cloud blog](https://cloud.google.com/blog/products/infrastructure/new-google-cloud-region-coming-to-turkiye/), [KAP bildirimi](https://kap.org.tr/en/Bildirim/1515880)
- Yurt dışı karşılaştırma: [Hetzner Object Storage](https://www.hetzner.com/storage/object-storage/pricing/)
