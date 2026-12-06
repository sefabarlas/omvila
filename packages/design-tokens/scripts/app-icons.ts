// Uygulama ikonları ve açılış görselleri (design/ekranlar/bildirim-dagitim/Ikonlar.png; T-134).
// İki uygulama aynı işareti taşır, zemin rengiyle ayrılır: müşteri petrol-900, işletme mercan-600. Renkler dist/marka.css'teki
// primitif tokenlardan okunur; hex yalnız üretilen dosyalarda geçer. Üretilenler commit edilir; işaret veya renk değişince:
//   pnpm --filter @omvila/design-tokens app-icons
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import sharp from 'sharp';

const pkg = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const repo = resolve(pkg, '../..');

const css = readFileSync(join(pkg, 'dist/marka.css'), 'utf8');
function token(name: string): string {
  const match = new RegExp(`--${name}:\\s*(#[0-9A-Fa-f]{6});`).exec(css);
  const value = match?.[1];
  if (!value) throw new Error(`Token yok: ${name}`);
  return value.toUpperCase();
}

const mark = {
  body: token('kum-50'),
  band: token('mercan-400'),
  circle: token('petrol-900'),
  wedge: token('petrol-500'),
  check: token('kum-50'),
  dot: token('mercan-400'),
};

/** Koyu temadaki değer (`[data-theme='dark']` bloğu). */
function darkToken(name: string): string {
  const block = css.slice(css.indexOf("[data-theme='dark']"));
  const match = new RegExp(`--${name}:\\s*(#[0-9A-Fa-f]{6});`).exec(block);
  const value = match?.[1];
  if (!value) throw new Error(`Koyu token yok: ${name}`);
  return value.toUpperCase();
}

// splashMark: Flutter açılış ekranındaki amblemin kenarı (dp/pt). Sistem açılış ekranı amblemi aynı boyda ve ekranın
// ortasında çizer; Flutter açılışı amblemi oradan tasarımdaki yerine kaydırır (omvila_ui AcilisGirisi).
const apps = [
  { app: 'musteri', label: 'OMVILA', background: token('petrol-900'), splashMark: 56 },
  { app: 'isletme', label: 'OMVILA İşletme', background: token('mercan-600'), splashMark: 58 },
] as const;

/** Splash zemini iki uygulamada da marka zemini (Acilis ekranı); koyu temada Flutter'daki gibi koyu tonu. */
const splashBackground = token('zemin-marka');
const splashBackgroundDark = darkToken('zemin-marka');

// İşaret 200 birimlik kutuda: takvim gövdesi (iki delikli), mercan başlık bandı, onay dairesi, çeyrek dilim, onay işareti.
const bodyPath =
  'M64 14H136A54 54 0 0 1 190 68V136A54 54 0 0 1 136 190H64A54 54 0 0 1 10 136V68A54 54 0 0 1 64 14z' +
  'M70 35a8 8 0 1 0 -16 0a8 8 0 1 0 16 0zM146 35a8 8 0 1 0 -16 0a8 8 0 1 0 16 0z';
const checkPath = 'M79.86 115.86L94 130L119.71 99.36';

function markGroup(transform: string): string {
  return (
    `<g transform="${transform}">` +
    `<defs><clipPath id="band"><rect x="0" y="0" width="200" height="54"/></clipPath></defs>` +
    `<path fill="${mark.body}" fill-rule="evenodd" d="${bodyPath}"/>` +
    `<path clip-path="url(#band)" fill="${mark.band}" fill-rule="evenodd" d="${bodyPath}"/>` +
    `<circle fill="${mark.circle}" cx="100" cy="120" r="54"/>` +
    `<path fill="${mark.wedge}" d="M100 120L145 120A45 45 0 0 1 100 165z"/>` +
    `<path fill="none" stroke="${mark.check}" stroke-width="12" stroke-linecap="round" stroke-linejoin="round" d="${checkPath}"/>` +
    `<circle fill="${mark.dot}" cx="94" cy="130" r="5"/>` +
    `</g>`
  );
}

/** İşaret, `size` kenarlı tuvalde, genişliği tuvalin `ratio` katı olacak biçimde ortalanır (gövde 180×176 birim). */
function centered(size: number, ratio: number): string {
  const scale = (size * ratio) / 180;
  const tx = size / 2 - 100 * scale;
  const ty = size / 2 - 102 * scale;
  return `translate(${tx.toFixed(2)} ${ty.toFixed(2)}) scale(${scale.toFixed(4)})`;
}

const svg = (size: number, content: string, label?: string) =>
  `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${String(size)} ${String(size)}" width="${String(size)}" height="${String(size)}"` +
  (label ? ` role="img" aria-label="${label}"` : '') +
  `>${content}</svg>`;

/** Mağaza görünümü (köşeler yuvarlatılmış; tasarım sistemi ve tanıtım için). İşaret ikonun %56'sı. */
const roundedIcon = (background: string, label: string) =>
  svg(
    1024,
    `<rect width="1024" height="1024" rx="228" fill="${background}"/>${markGroup(centered(1024, 0.56))}`,
    label,
  );

/** iOS: köşesiz ve saydamsız (maskeyi sistem uygular). */
const squareIcon = (background: string) =>
  svg(
    1024,
    `<rect width="1024" height="1024" fill="${background}"/>${markGroup(centered(1024, 0.56))}`,
  );

/** Android uyarlanır ikon ön planı: 108 dp tuval, görünen alan ortadaki 72 dp; işaret görünen alanın %56'sı. */
const adaptiveForeground = () => svg(1024, markGroup(centered(1024, (72 / 108) * 0.56)));

/** Açılış işareti: saydam zeminde amblem; tuval amblemin 200 birimlik kutusu (Flutter'daki omvila-amblem-ters.svg gibi). */
const launchMark = () => svg(1024, markGroup(`scale(${String(1024 / 200)})`));

/**
 * Android 12+ sistem açılış ikonu, vektör (her yoğunlukta keskin). İkon tuvali 288 dp (ikon zemini yok), görünen alan
 * ortadaki 192 dp daire; amblem `size` dp kenarlı kutuda tam ortada.
 */
function launchIconVector(size: number): string {
  const canvas = 288;
  const offset = ((canvas - size) / 2).toFixed(2);
  const scale = (size / 200).toFixed(4);
  const circle = (cx: number, cy: number, r: number) =>
    `M${String(cx - r)},${String(cy)}a${String(r)},${String(r)} 0 1,0 ${String(2 * r)},0a${String(r)},${String(r)} 0 1,0 ${String(-2 * r)},0z`;
  return (
    `<vector xmlns:android="http://schemas.android.com/apk/res/android"\n` +
    `    android:width="${String(canvas)}dp" android:height="${String(canvas)}dp"\n` +
    `    android:viewportWidth="${String(canvas)}" android:viewportHeight="${String(canvas)}">\n` +
    `    <group android:translateX="${offset}" android:translateY="${offset}" android:scaleX="${scale}" android:scaleY="${scale}">\n` +
    `        <path android:fillColor="${mark.body}" android:fillType="evenOdd" android:pathData="${bodyPath}"/>\n` +
    `        <group>\n` +
    `            <clip-path android:pathData="M0,0H200V54H0z"/>\n` +
    `            <path android:fillColor="${mark.band}" android:fillType="evenOdd" android:pathData="${bodyPath}"/>\n` +
    `        </group>\n` +
    `        <path android:fillColor="${mark.circle}" android:pathData="${circle(100, 120, 54)}"/>\n` +
    `        <path android:fillColor="${mark.wedge}" android:pathData="M100,120L145,120A45,45 0 0,1 100,165z"/>\n` +
    `        <path android:strokeColor="${mark.check}" android:strokeWidth="12" android:strokeLineCap="round" android:strokeLineJoin="round" android:pathData="${checkPath}"/>\n` +
    `        <path android:fillColor="${mark.dot}" android:pathData="${circle(94, 130, 5)}"/>\n` +
    `    </group>\n` +
    `</vector>\n`
  );
}

/** Bildirim küçük ikonu: tek renk beyaz siluet; onay dairesi oyuk, onay işareti dolu. */
const notificationIcon = () =>
  svg(
    1024,
    `<defs><mask id="m"><rect width="1024" height="1024" fill="#fff"/>` +
      `<g transform="${centered(1024, 0.86)}"><circle cx="100" cy="120" r="54" fill="#000"/>` +
      `<path fill="none" stroke="#fff" stroke-width="14" stroke-linecap="round" stroke-linejoin="round" d="${checkPath}"/></g>` +
      `</mask></defs>` +
      `<g mask="url(#m)"><g transform="${centered(1024, 0.86)}"><path fill="#fff" fill-rule="evenodd" d="${bodyPath}"/></g></g>`,
  );

async function png(source: string, size: number, file: string, flatten?: string): Promise<void> {
  mkdirSync(dirname(file), { recursive: true });
  let image = sharp(Buffer.from(source)).resize(size, size);
  if (flatten) image = image.flatten({ background: flatten });
  await image.png({ compressionLevel: 9 }).toFile(file);
}

const densities = { mdpi: 1, hdpi: 1.5, xhdpi: 2, xxhdpi: 3, xxxhdpi: 4 } as const;
const generated =
  '<!-- Üretildi: packages/design-tokens/scripts/app-icons.ts; elle düzenlemeyin. -->';

for (const { app, label, background, splashMark } of apps) {
  writeFileSync(join(pkg, `assets/app/app-icon-${app}.svg`), roundedIcon(background, label) + '\n');

  const res = join(repo, `mobile/${app}/android/app/src/main/res`);
  for (const [name, factor] of Object.entries(densities)) {
    await png(
      roundedIcon(background, label),
      Math.round(48 * factor),
      join(res, `mipmap-${name}/ic_launcher.png`),
    );
    await png(
      adaptiveForeground(),
      Math.round(108 * factor),
      join(res, `mipmap-${name}/ic_launcher_foreground.png`),
    );
    await png(
      launchMark(),
      Math.round(splashMark * factor),
      join(res, `drawable-${name}/launch_mark.png`),
    );
    await png(
      notificationIcon(),
      Math.round(24 * factor),
      join(res, `drawable-${name}/ic_stat_omvila.png`),
    );
  }
  mkdirSync(join(res, 'mipmap-anydpi-v26'), { recursive: true });
  writeFileSync(
    join(res, 'mipmap-anydpi-v26/ic_launcher.xml'),
    `<?xml version="1.0" encoding="utf-8"?>\n${generated}\n` +
      `<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n` +
      `    <background android:drawable="@color/ic_launcher_background"/>\n` +
      `    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n` +
      `</adaptive-icon>\n`,
  );
  writeFileSync(
    join(res, 'values/omvila_colors.xml'),
    `<?xml version="1.0" encoding="utf-8"?>\n${generated}\n<resources>\n` +
      `    <color name="ic_launcher_background">${background}</color>\n` +
      `    <color name="launch_background">${splashBackground}</color>\n` +
      `</resources>\n`,
  );
  mkdirSync(join(res, 'values-night'), { recursive: true });
  writeFileSync(
    join(res, 'values-night/omvila_colors.xml'),
    `<?xml version="1.0" encoding="utf-8"?>\n${generated}\n<resources>\n` +
      `    <color name="launch_background">${splashBackgroundDark}</color>\n` +
      `</resources>\n`,
  );
  writeFileSync(
    join(res, 'drawable/launch_icon.xml'),
    `<?xml version="1.0" encoding="utf-8"?>\n${generated}\n${launchIconVector(splashMark)}`,
  );

  const ios = join(repo, `mobile/${app}/ios/Runner/Assets.xcassets`);
  const contents = JSON.parse(
    readFileSync(join(ios, 'AppIcon.appiconset/Contents.json'), 'utf8'),
  ) as {
    images: { size: string; scale: string; filename: string }[];
  };
  for (const image of contents.images) {
    const pixels = Math.round(Number.parseFloat(image.size) * Number.parseInt(image.scale, 10));
    await png(
      squareIcon(background),
      pixels,
      join(ios, 'AppIcon.appiconset', image.filename),
      background,
    );
  }
  for (const [suffix, factor] of [
    ['', 1],
    ['@2x', 2],
    ['@3x', 3],
  ] as const) {
    await png(
      launchMark(),
      splashMark * factor,
      join(ios, `LaunchImage.imageset/LaunchImage${suffix}.png`),
    );
  }

  // Açılış ekranları: marka zemini, ortada Flutter'daki boyda amblem (Acilis ekranına kesintisiz geçiş).
  const launchLayers =
    `<?xml version="1.0" encoding="utf-8"?>\n${generated}\n` +
    `<layer-list xmlns:android="http://schemas.android.com/apk/res/android">\n` +
    `    <item android:drawable="@color/launch_background" />\n` +
    `    <item>\n        <bitmap android:gravity="center" android:src="@drawable/launch_mark" />\n    </item>\n` +
    `</layer-list>\n`;
  writeFileSync(join(res, 'drawable/launch_background.xml'), launchLayers);
  writeFileSync(join(res, 'drawable-v21/launch_background.xml'), launchLayers);
  // Android 12+: sistem açılış ekranı (zemin ve vektör amblem; uyarlanır ikonun raster ön planı büyütülünce bulanıklaşır).
  // values-night, values-v31'den önce seçilir; koyu temada da aynı açılış için values-night-v31.
  for (const folder of ['values-v31', 'values-night-v31']) {
    mkdirSync(join(res, folder), { recursive: true });
    writeFileSync(
      join(res, `${folder}/styles.xml`),
      `<?xml version="1.0" encoding="utf-8"?>\n${generated}\n<resources>\n` +
        `    <style name="LaunchTheme" parent="@android:style/Theme.Light.NoTitleBar">\n` +
        `        <item name="android:windowBackground">@drawable/launch_background</item>\n` +
        `        <item name="android:windowSplashScreenBackground">@color/launch_background</item>\n` +
        `        <item name="android:windowSplashScreenAnimatedIcon">@drawable/launch_icon</item>\n` +
        `    </style>\n` +
        `    <style name="NormalTheme" parent="@android:style/Theme.Light.NoTitleBar">\n` +
        `        <item name="android:windowBackground">?android:colorBackground</item>\n` +
        `    </style>\n</resources>\n`,
    );
  }

  const storyboard = join(repo, `mobile/${app}/ios/Runner/Base.lproj/LaunchScreen.storyboard`);
  const channel = (i: number) =>
    (Number.parseInt(splashBackground.slice(i, i + 2), 16) / 255).toFixed(4);
  const [r, g, b] = [channel(1), channel(3), channel(5)];
  const updated = readFileSync(storyboard, 'utf8')
    .replace(
      /<color key="backgroundColor" [^>]*\/>/,
      `<color key="backgroundColor" red="${r}" green="${g}" blue="${b}" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>`,
    )
    .replace(
      /<image name="LaunchImage" width="[^"]*" height="[^"]*"\/>/,
      `<image name="LaunchImage" width="${String(splashMark)}" height="${String(splashMark)}"/>`,
    );
  writeFileSync(storyboard, updated);
}

console.log('Uygulama ikonları ve açılış görselleri üretildi.');
