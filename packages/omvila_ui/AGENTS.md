# packages/omvila_ui/: Flutter ortak paketi

İki mobil uygulamanın ortak teması, widget'ları, biçimlendirme ve API katmanı.

## İçerik
| Yol | Ne |
|---|---|
| `lib/theme/omvila_theme.dart` | `packages/design-tokens`'dan **üretilir** (`pnpm --filter @omvila/design-tokens build`), elle düzenlenmez: `OmvilaRenkler`, `OmvilaGolgeler`, `OmvilaBosluk`, `OmvilaKose`, `OmvilaBoyut`, `OmvilaHareket`, `OmvilaYazi`, `OmvilaTema.acik()/koyu()`, `context.omvilaRenkler` |
| `fonts/` | Plus Jakarta Sans değişken TTF (Latin + Latin Ext; `design-tokens/fonts` woff2 dosyalarından dönüştürüldü, OFL). Tema aileyi `package: 'omvila_ui'` ile ister |
| `lib/widgets/` | Var: `OmvilaDurumRozeti` (+ `RandevuDurumu.fromDisplayStatus`), `OmvilaButon` (birincil, ikincil dolu, koyu hap, hayalet, tehlike), `OmvilaBosDurum` (`eylemTuru`), `OmvilaAvatar` (ton addan, web ile aynı; `fotoUrl` verilirse fotoğraf, yüklenemezse baş harfler), `AgGorseli` (salon logosu / personel fotoğrafı adresi; yoksa, yüklenirken ve yüklenemezse yedek baş harfler; boyut ve kırpma çevreleyen kutudan), `OmvilaSegment`, `BentoBlok`, `RandevuKarti`, `RandevuSatiri`, `OtpGirisi`, `YuzenSekmeCubugu`, `GunSeridi`, `SaatIzgarasi`, `AcilisGirisi` (+ `AcilisAmblemi`, `AcilisBelirme`, `OnYukluCizim`; sistem açılış ekranından açılışa geçiş, T-158), `GuncellemeZorunluEkrani` ve `GuncellemeSeridi` (T-182; ikonlar uygulamadan). Uygulama PR'larında eklenecek: `OmvilaRozet`, `PaketKarti`, `HizmetSecimi`, `PersonelSecici`, `RezervasyonAdimlari`, `SalonBasligi`, `PuanSecici`, `AltOzetCubugu`, `KopyalanabilirAlan`, `BilgiSeridi` |
| `lib/format.dart` | Para, tarih, süre, telefon, IBAN, sayı biçimleri; `parseLocalDate` / `localDateOf` (API'nin `format: date` alanı ↔ "2026-11-25"); `packages/ui-web/src/format` ile aynı kurallar ve test örnekleri |
| `lib/person_name.dart` | Ad soyad kuralı (T-130): `personNameError`, `normalizePersonName`, `personNameMessage`; `packages/ui-web/src/format/name.ts` ile aynı örnekler |
| `lib/turkish_suffix.dart` | Özel ada Türkçe ekler: `withGenitive` ("Kuaför Defne'nin", "Spa Moda'nın"; ek çıkarılamazsa `null`, çağıran eksiz cümle kurar); bildirimler.md § ek uyumu |
| `lib/channels.dart` | Kanal adı geçen metinler (`via`, `alsoVia`, `names`, `codeSentText`; T-176 (8)); `packages/ui-web/src/channels` ile aynı kurallar |
| `lib/time.dart` | `Clock` / `SystemClock` / `FixedClock` ("şimdi" yalnız buradan) ve şube saat dilimiyle dönüşüm (`timezone` paketi); `packages/ui-web/src/time` ile aynı işlevler |
| `lib/motion.dart` | Azaltılmış hareket (`reduceMotion`, `motionDuration`); süre ve eğri sabitleri temadaki `OmvilaHareket` |
| `lib/app_update.dart` | Zorunlu güncelleme (T-182): `installedAppVersion` (`APP_VERSION`), `AppVersionNumber` (sunucudaki `AppVersion` kuralı), `updateNeedFor`, `AppUpdateGate` (kural okuma, 426, şeridi sürüm başına kapatma; denetim yapılamazsa engel yok), `AppVersionInterceptor` (`X-App-Version`, `X-App-Platform`, 426 bildirimi; `createOmvilaDio(appVersion:)`), `storeUpdateLabel` |
| `lib/errors/tr.dart` | `ErrorCode` → Türkçe mesaj; metinler `packages/ui-web/src/errors/tr.ts` ile birebir (test denetler) |
| `lib/api/` | `createOmvilaDio` + `createOmvilaApi` (üretilmiş `omvila_api`), `AuthSession` (jeton deposu ve yenileme uygulamanın), `OmvilaInterceptor` (Authorization, POST'ta eksikse `Idempotency-Key`, `401 token_expired` sonrası tek yenileme, `503 try_again` sonrası bir tekrar), `newIdempotencyKey`, `ifMatch`, `ApiProblem`; `packages/api-client-ts/src/client.ts` ile aynı davranış |

## Kurallar
- Widget ölçüleri ve davranışı: `design/tasarim-sistemleri/mobil/components/<Bileşen>/README.md` (her README'de **Flutter:** satırı karşılığı söyler) ve `design/tasarim-sistemleri/mobil/README.md`.
- Renkler yalnız `Theme.of(context)` / `OmvilaRenkler` ile; `Color(0x…)` yasak.
- Her widget'ın widget testi ve golden testi (açık, koyu, 1.3× yazı; `test/helpers/golden.dart` → `omvilaGoldenTest`) vardır. İstisna: kendi görünümü olmayan hareket sarmalayıcıları (`AcilisGirisi` ailesi) yalnız konum ve opaklık testiyle denetlenir. Depoya yalnız alchemist CI goldenleri girer (`test/**/goldens/ci/`: metin blok çizilir, yazı tipinden bağımsız). macOS/Linux kenar yumuşatma farkı için karşılaştırıcı küçük farkı tolere eder (`test/flutter_test_config.dart`: kanal ≤ 24/255 ve piksel ≤ %1); goldenler hangi işletim sisteminde üretilirse üretilsin iki yerde de geçer. Gerçek yazı tipiyle bakmak için platform goldenleri yerelde üretilir (git dışı).
- `test/source_rules_test.dart`: `lib/` içinde sabit renk (`Color(0x…)`, `Colors.*`; `Colors.transparent` hariç) ve `DateTime.now()` (time.dart dışında) yakalanır.
- `format.dart` testleri ürün kurallarındaki biçim örneklerini birebir doğrular.
- `errors/tr.dart` sözleşmedeki her `ErrorCode` için girdi içerir; test eksik kodu yakalar.

## Komutlar
```bash
cd packages/omvila_ui
fvm flutter test
fvm flutter test --update-goldens   # yalnız bilinçli görsel değişiklikte
OMVILA_PLATFORM_GOLDENS=1 fvm flutter test --update-goldens   # gerçek yazı tipiyle bakmak için (goldens/macos/, git dışı)
```
