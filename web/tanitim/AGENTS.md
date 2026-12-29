# web/tanitim/: Tanıtım sitesi ajan kuralları

Ana sayfa, Kapora, işletme türü sayfaları, Rehber, Fiyatlar ve Yakında yayında (`/yakinda/`); masaüstü, mobil, açık ve koyu. Önce kök [AGENTS.md](../../AGENTS.md)'yi okuyun. Ekranlar: `design/ekranlar/tanitim-sitesi/`. Marka kuralları: [design/tasarim-sistemleri/marka/README.md](../../design/tasarim-sistemleri/marka/README.md).

## Yığın

Next.js statik üretim (`output: 'export'`, `trailingSlash`), CSS Modules + `@omvila/design-tokens` (`marka.css`), `@omvila/ui-web/format` (tutar, sayı). Görseller gerçek ürün ekranlarının görüntüleri; koyu temada koyu ekranlar. Kaynak: salon paneli ve rezervasyon sayfasının Playwright `ekranlar` görüntüleri (demo verisi), webp'ye çevrilmiş kopyalar `public/ekranlar/` (T-117). Test: Vitest + Testing Library, Playwright, Lighthouse CI.

## Yapı

```
content/pricing.json   # planlar, fiyatlar (kuruş), plan sınırları, kontör paketleri, deneme süresi, KDV notu: tek kaynak
content/site.json      # sitede anılan varsayılan ayarlar (hatırlatma zamanları, bekleme teklifi süresi), telif yılı
src/app/               # kök düzen (tema, hareket), not-found, robots.txt, sitemap.xml
src/app/(site)/        # üst menü + alt bilgi düzeni: / (ana sayfa), /kapora/, işletme türleri (/kuafor/, /berber/, /guzellik-merkezi/, /spa-masaj/, /diyetisyen/, /dovme-piercing/, /pet-kuaforu/, /kisisel-antrenor/, /ozel-ders/, /fotograf-studyosu/, /danismanlik/), /rehber/ ve yazıları, /fiyatlar/, /yasal/kvkk/, /yasal/kullanim-kosullari/, /yasal/hesap-silme/, /yasal/veri-isleme-eki/, /yasal/iletisim/ (ortak düzen: yasal/_belge/)
content/kvkk.json      # KVKK aydınlatma metni (taslak ve gerekçe: docs/hukuk/aydinlatma-taslak.md)
content/kullanim-kosullari.json # Kullanım koşulları (gerekçe: docs/hukuk/kullanim-kosullari-taslak.md)
content/veri-isleme-eki.json # Veri işleme eki (kullanım koşullarının parçası; gerekçe: docs/hukuk/veri-isleme-eki-taslak.md)
content/hesap-silme.json # Hesap silme (Google Play hesap silme bağlantısı, magaza-yayini.md § 8 R3)
src/app/yakinda/       # Yakında yayında: menüsüz düzen, "Haber al" formu (publicCreateLaunchNotification, T-153)
src/app/(site)/fiyatlar/ # BillingPlans (aylık/yıllık), Comparison (mobilde plan sekmeli), SmsEstimator (istemci bileşenleri)
src/components/        # üst menü (yapışkan; 900 px altında menü butonu), alt bilgi, logo, ekran görüntüsü, Motion; ortak bölümler (sections.module.css, Faq, TrialCta); guide/ rehber yazısı düzeni
src/lib/               # pricing.ts, site.ts (ortam adresleri), metadata.ts (SEO), motion.ts, api.ts (üretilmiş istemci)
public/rehber/         # rehberden indirilen dosyalar (Excel şablonları; scripts/randevu-defteri.py, seans-takip.py ve fiyat-listesi.py üretir)
scripts/serve.mjs      # out/'u sunar (Lighthouse, CI'da Playwright); üretimde Caddy (Dockerfile, Caddyfile)
```

## Kurallar

- **Uydurma iddia yok:** sahte sayı ("10.000 salon"), müşteri yorumu, marka logosu yok. "En çok seçilen" yerine "Önerilen".
- Fiyatlar, plan sınırları ve KDV notu `content/pricing.json`'dan okunur, metin içine gömülmez. Değer yoksa (`null`, S-14) "Fiyat yakında açıklanacak" gibi uydurmasız metin; köşeli parantezli yer tutucu (`[AYLIK FİYAT]`…) ne sitede ne kodda geçer.
- Menüde "Özellikler" ve "Nasıl çalışır" aynı sayfada bölüme kaydırır; "Sık sorulanlar" Fiyatlar'daki bölüme. 900 px altında tek sütun ve menü butonu.
- "Giriş yap" → salon paneli `/giris`, "Ücretsiz dene" → salon paneli `/kayit` (`NEXT_PUBLIC_PANEL_URL`).
- Söz verme sınırları: ödeme doğrudan işletmeye gider; WhatsApp hatırlatma kanal canlıda çalışana kadar anılmaz (ürün kuralı 3); salon keşfi "yakında" bile denmez; "güzellik sektörü yazılımı" diye daraltılmaz ("randevuyla çalışan her işletme için"). Kartla abonelik ödemesi T-06'ya kadar anılmaz (`cardPaymentEnabled`).
- **Hareket (T-152):** giriş `data-enter` (`--enter-step`), kaydırınca belirme `data-reveal` (yalnız `Motion` `html[data-reveal]` koyunca gizlenir, JS yoksa her şey görünür). Süre ve eğri `var(--sure-*, yedek)`. `prefers-reduced-motion` hiçbir şeyi gizlemez ve canlandırmaz; e2e ekran görüntüleri `reducedMotion: 'reduce'` ile alınır.
- **KVKK aydınlatma metni** (`/yasal/kvkk/`, Kvkk.png): metin `content/kvkk.json`'dan; veri sorumlusunun adı, adresi ve e-postası depoda yazılmaz, `NEXT_PUBLIC_VERI_SORUMLUSU_*` ile derlemede gelir (Docker imajı bunlar olmadan derlenmez). Metin değişince `version` yükselir; "Haber al" onayı bu sürümle gider (`consentVersion`). Aydınlatma ile rıza ayrı durur: onay kutucuğu yalnız rıza beyanıdır, aydınlatma bağlantısı kutucuğun dışındadır (Kurul ilke kararı 2026/347).
- **Kullanım koşulları** (`/yasal/kullanim-kosullari/`, KullanimKosullari.png) KVKK sayfasıyla aynı düzende (`LegalDocument`); metinde `{AD_SOYAD}`, `{ADRES}`, `{EPOSTA}`, süreler (`{DENEME_GUNU}`, `{GECIKME_GUNU}`, `{SALT_OKUNUR_GUNU}`; pricing.json ve site.json) ve site içi bağlantı `[metin](/yol/)`. Ürün kuralları bağlayıcı: ödeme alınmaz, kapora işletmenin IBAN'ına havale, keşif yok, randevu verisinde veri sorumlusu işletme (T-155). Elle eklenen müşteriyi WhatsApp/SMS ve Meta aktarımı konusunda bilgilendirmek salonun yükümlülüğüdür (H-07 K3).
- **Veri işleme eki** (`/yasal/veri-isleme-eki/`, VeriIslemeEki.png): kullanım koşullarının parçası (KVKK md. 12); koşullardaki Müşteri verileri bölümünden ve alt bilgiden bağlantı. Sürümü koşullarla aynı (`scripts/check_legal_versions.py`). Alt işleyen eklenir veya değişirse tablo ve tuval birlikte güncellenir. "Kurum'a bildirildi" veya "KVKK uyumlu" yazılmaz (K1 (c)); `{ARSIV_GUNU}` site.json'dan.
- **Hesap silme** (`/yasal/hesap-silme/`, HesapSilme.png): Google Play Veri güvenliği formundaki hesap silme bağlantısı; uygulama dışından erişilebilir olmalı (robots.txt kapatsa da sayfa yayında). `LegalDocument` düzeni; adımlar uygulamalardaki adlarla aynı (müşteri: Profil › İzinlerim (KVKK) › Hesabımı ve verilerimi sil; İşletme: Menü › Hesap › Hesabı sil; R1, T-179). Uygulamada akış değişirse metin de değişir. `{EPOSTA}` burada destek adresidir (`site.json` `supportEmail`); süreler `site.json`'dan (`{SILME_GUNU}`, `{ARSIV_GUNU}`, `{ISLEM_YILLARI}`, `{KAYIT_YILI}`, `{MESAJ_GUNU}`). Kanal adı (WhatsApp, SMS) yazılmaz.
- **İletişim** (`/yasal/iletisim/`, Iletisim.png): 6563 md. 3 hizmet sağlayıcı bilgileri ortamdan; telefon ve vergi bilgisi tanımlı değilse satır çıkmaz.
- **Yakında yayında (T-153):** açılışa kadar `omvila.com.tr` bu sayfayı gösterir (üretimde ters vekil). Site haritasında yoktur. API'yi yalnız `@omvila/api-client-ts` ile çağırır (`src/lib/api.ts`); elle `fetch` yazılmaz. Form istemcide ve sunucuda aynı kurallarla denetlenir (`launch-form.ts`); adres günlüğe yazılmaz.
- **CSP özetleri (A3 bulgu 19):** `pnpm build` `next build`'den sonra `scripts/csp-hashes.mjs`'i çalıştırır; her HTML'e o sayfanın satır içi betiklerinin sha256 özetlerini taşıyan CSP meta etiketi yazılır. `out/`'u başka yolla üretmeyin; satır içi olay işleyicisi (`onclick="…"`) çalışmaz.
- **Deneme kampanyası (T-188, MainKampanya.png):** görünen deneme süresi ve hediye `src/components/TrialOffer.tsx`'ten yazılır: sayfa `pricing.json`'daki standart denemeyle çizilir, tarayıcıda `publicGetTrialOffer` ile güncellenir; API'ye ulaşılamazsa standart kalır. Kampanya metni platform panelinden gelir. Sayfa açıklaması ve JSON-LD standart süreyi taşır.
- **Yapılandırılmış veri ve paylaşım görseli (T-186):** JSON-LD `src/lib/structured-data.ts`'ten (ana sayfa: kurum, site, yazılım ve plan fiyatları; Fiyatlar: SSS); yalnız sayfada görünen bilgi, puan ve yorum yok, hizmet sağlayıcının kimliği yazılmaz. Paylaşım görseli `public/ekranlar/paylasim.png`; açılış metni, logo veya takvim görüntüsü değişince `paylasim-gorseli` komutuyla yeniden üretilir.
- **Kapora** (`/kapora/`, Kapora.png, T-187): kural seçenekleri (`DepositPolicy`), havale süreleri (`site.json` `transferWindowMinutesOptions`) ve işlem adları panelle aynı; panelde değişirse sayfa ve tuval de değişir. Yeni üst düzey yol eklenince `scripts/check_kok_yollari.py`'nin saydığı dosyalar aynı PR'da güncellenir.
- **İşletme türleri** (T-187; Kuafor.png, Berber.png, GuzellikMerkezi.png, SpaMasaj.png, Diyetisyen.png; Dilim 14: DovmePiercing.png, PetKuaforu.png, KisiselAntrenor.png, OzelDers.png, FotografStudyosu.png, Danismanlik.png): metin `src/lib/business-types.ts`, düzen `BusinessTypePage`. Örnek hizmetler ve süreleri kurulumdaki hazır listeden (`ServiceTemplates`); liste değişirse sayfa ve tuval de değişir. Sektör adı yalnız bu sayfalarda ve alt bilgide; ana sayfa daraltılmaz (T-117). Diyetisyen sayfasında kilo, ölçüm, beslenme planı gibi sağlık verisi sözü verilmez; Kişisel antrenör sayfasındaki soru yalnız bunların yazılmayacağını söyler.
- **Rehber** (`/rehber/`, T-190; Rehber.png, RehberMesaj.png, RehberKapora.png, RehberDefter.png, RehberTakip.png, RehberFiyat.png, RehberGelmeyen.png, RehberKuaforAcmak.png, RehberGuzellikAcmak.png, RehberPaketIptal.png, RehberIys.png): yazının liste, başlık ve arama bilgisi `src/lib/guides.ts`, gövdesi kendi sayfasında, düzen `GuideArticle`; yazı sonunda sıradaki üç yazı görünür (`nextGuides`). Metin değişince `updated` yükselir. Mevzuat anlatan bölüm resmî kaynaktan yazılır, kaynağı gösterilir ve hukukçu teyidinden önce yayına çıkmaz (H-09, H-10, H-11). Mesaj örnekleri en çok 150 karakterdir. Excel şablonu değişince yazıdaki sütun ve sayfa adları da değişir; şablona sağlık bilgisi yazılacak alan (not sütunu dahil) konmaz.
- SEO: her sayfada başlık, açıklama, Open Graph, canonical; `lang="tr"`. `NEXT_PUBLIC_NOINDEX=true` (test ortamı) robots.txt'yi ve meta robots'u kapatır.

## Ortam (derlemede gömülür)

| Değişken                                                             | Ne                                                                                   | Yerel varsayılan                |
| -------------------------------------------------------------------- | ------------------------------------------------------------------------------------ | ------------------------------- |
| `NEXT_PUBLIC_SITE_URL`                                               | Sitenin kökü (canonical, sitemap)                                                    | `http://localhost:3001`         |
| `NEXT_PUBLIC_PANEL_URL`                                              | Salon panelinin kökü                                                                 | `http://localhost:5173`         |
| `NEXT_PUBLIC_API_URL`                                                | API kökü ("Haber al" formu)                                                          | `http://localhost:4010` (Prism) |
| `NEXT_PUBLIC_NOINDEX`                                                | `true`: arama motorlarına kapalı                                                     | kapalı değil                    |
| `NEXT_PUBLIC_VERI_SORUMLUSU_AD`, `_ADRES`, `_EPOSTA`                 | KVKK metnindeki veri sorumlusu; kullanım koşulları ve İletişim'deki hizmet sağlayıcı | demo (Defne Kaya)               |
| `NEXT_PUBLIC_ILETISIM_TELEFON` (E.164), `NEXT_PUBLIC_ILETISIM_VERGI` | İletişim sayfasında telefon ve vergi bilgisi (isteğe bağlı)                          | boş: satır çıkmaz               |

## Komutlar

```bash
pnpm --filter @omvila/tanitim dev          # http://localhost:3001
pnpm --filter @omvila/tanitim build        # out/ statik çıktı
pnpm --filter @omvila/tanitim test
pnpm --filter @omvila/tanitim paylasim-gorseli   # Open Graph görseli (yerelde kurulu Chrome)
pnpm --filter @omvila/tanitim e2e          # gezinme + ekran görüntüleri (e2e-results/ekranlar), next dev'e karşı
pnpm --filter @omvila/tanitim e2e:derleme  # aynı testler üretim derlemesine karşı (CI böyle koşar; CSS sırası farklı olabilir)
pnpm --filter @omvila/tanitim lighthouse   # önce build
```

<!-- BEGIN:nextjs-agent-rules -->

## This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` (resolved from this file's directory; in monorepos the `next` package may not be visible from the repo root) before writing any code. Heed deprecation notices.

This block is written and re-added by `next dev` — verify at `node_modules/next/dist/server/lib/generate-agent-files.js`. Removing it from a diff only re-creates the uncommitted change; committing it with your work keeps the tree clean.

<!-- END:nextjs-agent-rules -->

<!-- BEGIN:nextjs-agent-upgrade -->

## Next.js upgrade reminders

Upgrade reminders emitted by this project's installed Next.js CLI during `next dev` or `next build` are part of the `experimental.agentUpgrade` workflow. Follow these reminders' instructions while respecting user instructions declining upgrades.

<!-- END:nextjs-agent-upgrade -->
