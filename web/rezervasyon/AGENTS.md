# web/rezervasyon/: Rezervasyon sayfası ajan kuralları

İşletmenin müşterisinin üyeliksiz randevu aldığı sayfa (`omvila.com.tr/{salon}`) ve SMS bağlantılarıyla açılan sayfalar (`/r/{kod}` randevu yönetimi, `/b/{kod}` bekleme teklifi, `/d/{kod}` değerlendirme). Çoğunlukla telefonda, yavaş bağlantıda açılır. Önce kök [AGENTS.md](../../AGENTS.md)'yi okuyun.

Zorunlu okuma: [kodlama-typescript.md](../../docs/standartlar/kodlama-typescript.md) (Next.js bölümü dahil), [design/tasarim-sistemleri/mobil/README.md](../../design/tasarim-sistemleri/mobil/README.md) (rezervasyon akışı ve mobil ölçüler), [musaitlik.md](../../docs/alan/musaitlik.md) (ne gösterildiğini anlamak için).
Ekranlar: `design/ekranlar/rezervasyon-sayfasi/` (akış sırası: Sube → Main(hizmet) → Personel → Saat / DoluGun → Telefon → Kod → Onay → Talep | Havale → Basari; SMS bağlantısı: Randevum, Ertele, Iptal, BeklemeTeklif, BeklemeDoldu; Masaustu; Durumlar).

## Yığın
Next.js (App Router), React 19, TypeScript strict, CSS Modules + `@omvila/design-tokens`, `@omvila/ui-web/booking` (mobil tasarım sisteminin web bileşenleri), `@omvila/api-client-ts`. Test: Vitest, Playwright, Lighthouse CI.

## Rotalar
| Rota | Render | Not |
|---|---|---|
| `/[brandSlug]` | Sunucu (`generateMetadata` ile Open Graph: salon adı, logo) + istemci adımları | Şube tekse şube adımı atlanır |
| `/[brandSlug]/aydinlatma` | Sunucu | Salonun aydınlatma metni (Aydinlatma.png; `publicGetPrivacyNotice`, eski ad 301, bilinmeyen 404); Bilgiler ekranındaki bağlantı yeni sekmede açar (T-154) |
| `/r/[code]` | İstemci | Randevum; saat değiştir `?islem=saat`, iptal `?islem=iptal` (T-59) |
| `/b/[code]` | İstemci | Bekleme teklifi (BeklemeTeklif, BeklemeDoldu); geri sayım `holdExpiresUtc − generatedUtc`, kabul If-Match, sonuç Başarı / Talep / Havale (T-100) |
| `/d/[code]` | İstemci | Değerlendirme (Dilim 5; web tasarımı yok, Degerlendir uyarlaması, T-100) |
| `/.well-known/apple-app-site-association`, `/.well-known/assetlinks.json` | Sunucu (dinamik) | Derin bağlantı doğrulama (K3); `APPLE_TEAM_ID`, `ANDROID_CERT_SHA256` yoksa 404 (T-100) |

## Akış kuralları
- Dört adım: **Hizmet → Personel → Saat → Onay.** Hiçbir adımda şifre veya üyelik istenmez.
- Adım durumu URL'de (`?branch=…&services=a,b&staff=…&date=…&time=…`); yenileme ve geri tuşu akışı korur.
- Alt çubukta toplam süre ve tutar canlı güncellenir ("2 hizmet · 1 sa 15 dk").
- Personel adımında ilk seçenek "Fark etmez" (marka ayarı kapalıysa gösterilmez; personel seçimi kapalıysa adım atlanır).
- Gün şeridi `POST …/availability/days`, saat ızgarası `POST …/availability/slots`. Dolu gün: "Perşembe dolu · en yakın uygun saat …" + "Bekleme listesine katılın".
- Telefon → `public/otp/request` → kod → `verify` → `bookingToken` (bellekte). `AlreadyVerified` gelirse kod adımı atlanır. "Tekrar hoş geldiniz, Ayşe" `knownCustomerFirstName`'den.
- Bilgiler ekranı (Telefon.png): ad, telefon, not, "Aydınlatma metnini okudum ve anladım" (zorunlu; bağlantı salonun metnine, `/{slug}/aydinlatma`), kampanya izni (isteğe bağlı, varsayılan kapalı). İstekteki `privacyNoticeVersion` salon kartından (`PublicBrand.privacyNoticeVersion`, `lib/legal.ts`). Kanal kutusu kodun ve bildirimlerin kanalını yazar (`PublicBrand.messageChannels`, salonun WhatsApp anahtarı dahil); WhatsApp ve SMS ikisi de açıksa "SMS ile al" / "WhatsApp ile al" seçimi kod isteğine (`channel`) ve randevu oluşturmaya (`messageChannel`) gider (H-07 K3).
- Onay ekranı: özet, paketten düşme anahtarı (`my-packages`), kapora kutusu (hizmette kapora varsa bilgi). Alt not: "Ödeme sayfadan alınmaz; havaleyi kendi bankanızdan yaparsınız."
- `Randevuyu oluştur` → `Idempotency-Key` ile. Sonuç:
  - `Confirmed` → Başarı ("Randevunuz onaylandı").
  - `PendingApproval` + kapora yok → Talep ("Talebiniz alındı", "en geç 2 saat içinde").
  - `DepositPending` → Havale ekranı: alıcı, IBAN, açıklama kodu, tutar **kopyalanabilir**; kalan süre geri sayımı `holdExpiresUtc`'den. "Havaleyi yaptım, salona bildir" (Dilim 4). Bildirimden sonra "Salon onayı bekleniyor" gösterilir; "onaylandı" yalnız gerçekten onaylanınca (S-03).
- `409 slot_taken` → "Saat az önce doldu" + alternatif saat çipleri. `403 booking_disabled` → "Online randevu kapalı · Salonu ara". `429` → kod deneme sınırı deseni. `404 access_code_invalid` → "Bu randevu bulunamadı".
- Masaüstünde iki kolon: solda salon kartı + canlı özet (≤ 380 px), sağda adımlar (≤ 680 px).
- Saatler şubenin `timeZone`'unda gösterilir.

## Performans ve erişilebilirlik
- Salon sayfası JS < 120 KB gzip, LCP < 2,5 sn (yavaş 4G), CLS < 0,1. Lighthouse CI eşikleri PR'da kontrol edilir.
- Mobil metin en az 16 px; dokunma alanı 44 px; ekran okuyucu durumları okur.

## Güvenlik
- **CSP nonce (A3 bulgu 19):** `src/proxy.ts` her sayfa isteğine yeni nonce üretir (`src/lib/csp.ts`); Next kendi betiklerine yazar. Satır içi `<script>` gerekiyorsa `headers().get(nonceHeader)` ile nonce verin (kök düzendeki tema betiği gibi); `dangerouslySetInnerHTML` ile betik veya `onClick="…"` gibi satır içi işleyici çalışmaz. Sayfalar dinamik çizilir; statik ön çizime (`generateStaticParams`, `force-static`) geçmeyin.

## Yasaklar
Kart formu, ödeme SDK'sı, salon arama/keşif, giriş/kayıt zorunluluğu, üçüncü taraf izleme betiği (KVKK; analitik kararı ayrıca alınır).

## Komutlar
```bash
pnpm --filter @omvila/rezervasyon dev     # http://localhost:3000/kuafor-defne
pnpm --filter @omvila/rezervasyon test
pnpm --filter @omvila/rezervasyon e2e
pnpm --filter @omvila/rezervasyon lighthouse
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
