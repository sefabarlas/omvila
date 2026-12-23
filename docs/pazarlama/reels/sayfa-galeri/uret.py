#!/usr/bin/env python3
"""sayfa-galeri/video.html'i üretir. Sahne anları seslendirmenin cümle ve söz öbeği başlarından gelir (zaman.json,
0,3 sn ses gecikmesi dahil); ses değişirse yalnız zaman.json değişir.
Kullanım: python3 docs/pazarlama/reels/sayfa-galeri/uret.py && python3 docs/pazarlama/reels/sayfa-galeri/efekt.py
          && node docs/pazarlama/reels/ortak/kaydet.mjs sayfa-galeri 18.8
"""
import json
from pathlib import Path

KLASOR = Path(__file__).resolve().parent
T = json.loads((KLASOR / 'zaman.json').read_text(encoding='utf-8'))
src = (KLASOR.parent / 'gelmedi' / 'video.html').read_text(encoding='utf-8')
css = src[src.index('<style>'):src.index('  /* Sahne 1: saat */')]
alt_css = src[src.index('  .halka {'):src.index('  .s2a, .s2b { z-index: 2; }')]
kapanis_css = src[src.index('  .s4 {'):src.index('</style>')]
durum = src[src.index('<div class="durum">'):src.index('<div class="uygulama">')]

s1, s2, s3, s4 = T['s1'], T['s2'], T['s3'], T['s4']
G = 400


def kutu(x, y, w, h, bas, son, sinif='cerceve'):
    """Uygulama noktalarında (pt) vurgu çerçevesi; bas–son arasında görünür."""
    return (f'<i class="{sinif}" style="left:calc(var(--g) * {x} / 390); top:calc(var(--g) * {y} / 390); '
            f'width:calc(var(--g) * {w} / 390); height:calc(var(--g) * {h} / 390); '
            f'animation: pop .35s ease-out {bas:.2f}s both, sondur .3s ease-in {son:.2f}s forwards"></i>')


def pt(x, y, kayma=0):
    return f'left:calc(14px + var(--g) * {x} / 390); top:calc(14px + var(--g) * (54 + {y - kayma}) / 390)'


html = f'''<!DOCTYPE html>
<html lang="tr">
<head>
<meta charset="utf-8">
<title>Reels · Rezervasyon sayfası galerisi</title>
<!-- uret.py ile üretilir; elle değiştirmeyin. 1080×1920; seslendirme ses.mp3 (0,3 sn gecikmeli), altında efekt.py'nin
     efektleri; sahneler zaman.json'daki anlara hizalı. Açılış sonrası ürün videosu (plan § 5, 26 Şubat 2027):
     rezervasyon sayfası ayarında galeriye salon fotoğrafları eklenir, sıralanır, kapak rengi seçilir; müşteri bağlantıda
     hizmeti seçmeden önce salon kartını ve fotoğraf şeridini görür (SalonGallery; galeri boşsa şerit çizilmez).
     Görseller gorseller/: rezervasyon-sayfasi/Main.png'nin ilk 844 pt'si (puan satırı ve görünen tutarlar örtüldü;
     sayfa-bos.png'de fotoğraf şeridi çıkarıldı) ve isletme-uygulamasi/RezervasyonSayfasi.png'nin Galeri–Görünüm kısmı
     (y 380'den). Fotoğraflar tasarımın yer tutucu desenleridir. Müşteriye not anılmaz (web sayfasında gösterilmiyor),
     değerlendirme ve fotoğraf sayısı anılmaz. Güvenli alan: üst ~220, alt ~380 px. -->
<meta name="kapak" content="{T['kapak_an']}">
<meta name="ses-gecikme" content="300">
<link rel="stylesheet" href="../../../../packages/design-tokens/dist/fonts.css">
<link rel="stylesheet" href="../../../../packages/design-tokens/dist/marka.css">
<link rel="stylesheet" href="../ortak/telefon.css">
{css}{alt_css}  .s1, .s2, .s3 {{ z-index: 2; }}
  .s1 {{ animation: cik .45s cubic-bezier(.5,0,.8,.3) {s2 - .35:.2f}s both; }}
  .s2 {{ animation: cik .45s cubic-bezier(.5,0,.8,.3) {s3 - .35:.2f}s both; }}
  .tel {{ z-index: 1; animation: telefonGir .9s cubic-bezier(.2,.8,.2,1) {s1 + .1:.2f}s both; }}
  @keyframes sondur {{ from {{ opacity: 1; }} to {{ opacity: 0; }} }}
  .cerceve {{ position: absolute; border: calc(var(--g) * 3 / 390) solid var(--blok-vurgu); border-radius: calc(var(--g) * 18 / 390); box-shadow: 0 0 0 calc(var(--g) * 4 / 390) rgb(255 255 255 / .6); }}
  .ortu {{ position: absolute; background: var(--zemin-yukseltilmis); }}
  .ortu i {{ position: absolute; inset: 0; border-radius: calc(var(--g) * 14 / 390); border: calc(var(--g) * 1.5 / 390) dashed var(--cizgi-guclu); }}
{kapanis_css.replace('11.95s', f'{s4:.2f}s')}</style>
</head>
<body>
<header class="ust">
  <span class="ust-etiket">Rezervasyon sayfası</span>
  <img src="../../../../packages/design-tokens/assets/logos/omvila-logo-yatay.svg" alt="OMVILA">
</header>
<!-- 1 · dert -->
<section class="sahne s1">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s1:.2f}s">Bağlantıyı açtı,</span>
    <span class="anim vurgu" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['s1b']:.2f}s">salonu hiç görmedi.</span>
  </h1>
</section>
<!-- 2 · galeri -->
<section class="sahne s2">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s2:.2f}s">Fotoğrafları ekleyin,</span>
    <span class="anim marka" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['sirala']:.2f}s">rengi seçin.</span>
  </h1>
</section>
<!-- 3 · müşteri -->
<section class="sahne s3">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s3:.2f}s">Önce salonu görür,</span>
    <span class="anim marka" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['s3b']:.2f}s">sonra randevu alır.</span>
  </h1>
</section>
<div class="tel" style="--g:{G}px; left:{(1080 - G - 28) // 2}px; top:650px">
  <div class="ekran">
    <div class="katman">{durum}<div class="uygulama"><img src="gorseller/sayfa-bos.png" alt="">
    </div></div>
    <div class="katman anim" style="animation-name:belir; animation-duration:.3s; animation-delay:{s2 - .2:.2f}s">{durum}<div class="uygulama"><img src="gorseller/isletme-rezervasyon.png" alt="">
      <span class="ortu anim" style="left:calc(var(--g) * 32 / 390); top:calc(var(--g) * 77 / 390); width:calc(var(--g) * 103 / 390); height:calc(var(--g) * 103 / 390); animation: sondur .25s ease-out {s2 + .7 + 0 * .45:.2f}s forwards"><i></i></span>\n      <span class="ortu anim" style="left:calc(var(--g) * 144 / 390); top:calc(var(--g) * 77 / 390); width:calc(var(--g) * 102 / 390); height:calc(var(--g) * 103 / 390); animation: sondur .25s ease-out {s2 + .7 + 1 * .45:.2f}s forwards"><i></i></span>\n      <span class="ortu anim" style="left:calc(var(--g) * 255 / 390); top:calc(var(--g) * 77 / 390); width:calc(var(--g) * 103 / 390); height:calc(var(--g) * 103 / 390); animation: sondur .25s ease-out {s2 + .7 + 2 * .45:.2f}s forwards"><i></i></span>\n      <span class="ortu anim" style="left:calc(var(--g) * 32 / 390); top:calc(var(--g) * 188 / 390); width:calc(var(--g) * 103 / 390); height:calc(var(--g) * 103 / 390); animation: sondur .25s ease-out {s2 + .7 + 3 * .45:.2f}s forwards"><i></i></span>\n      <span class="ortu anim" style="left:calc(var(--g) * 144 / 390); top:calc(var(--g) * 188 / 390); width:calc(var(--g) * 102 / 390); height:calc(var(--g) * 103 / 390); animation: sondur .25s ease-out {s2 + .7 + 4 * .45:.2f}s forwards"><i></i></span>\n      {kutu(14, 296, 362, 64, T['sirala'], T['kapak'] - .1)}
      {kutu(14, 548, 362, 70, T['kapak'], s3 - .3)}
    </div></div>
    <div class="katman anim" style="animation-name:belir; animation-duration:.3s; animation-delay:{s3 - .2:.2f}s">{durum}<div class="uygulama"><img src="gorseller/sayfa-galeri.png" alt="">
      {kutu(8, 312, 382, 138, s3 + .3, T['s3b'] - .1)}
      {kutu(8, 520, 374, 216, T['s3b'] + .1, s4 + .3)}
    </div></div>
  </div>
  <div class="halka anim" style="{pt(306, 620 - 380)}; animation-name:dokun; animation-duration:.6s; animation-delay:{s2 + .55 + 0 * .45:.2f}s; animation-timing-function:ease-out"></div>\n  <div class="halka anim" style="{pt(306, 620 - 380 + 80)}; animation-name:dokun; animation-duration:.6s; animation-delay:{s2 + .55 + 1 * .45:.2f}s; animation-timing-function:ease-out"></div>\n  <div class="halka anim" style="{pt(306, 620 - 380 + 80)}; animation-name:dokun; animation-duration:.6s; animation-delay:{s2 + .55 + 2 * .45:.2f}s; animation-timing-function:ease-out"></div>\n  <div class="halka anim" style="{pt(306, 620 - 380 + 80)}; animation-name:dokun; animation-duration:.6s; animation-delay:{s2 + .55 + 3 * .45:.2f}s; animation-timing-function:ease-out"></div>\n  <div class="halka anim" style="{pt(306, 620 - 380 + 80)}; animation-name:dokun; animation-duration:.6s; animation-delay:{s2 + .55 + 4 * .45:.2f}s; animation-timing-function:ease-out"></div>\n  <div class="halka anim" style="{pt(1048 - 780, 963 - 380)}; animation-name:dokun; animation-duration:.7s; animation-delay:{T['kapak'] + .3:.2f}s; animation-timing-function:ease-out"></div>
</div>
<!-- 4 · kapanış -->
<section class="sahne s4">
  <img class="anim" src="../../../../packages/design-tokens/assets/logos/omvila-logo-yatay-ters.svg" alt="OMVILA" style="height:96px; align-self:flex-start; margin-bottom:110px; animation-name:belir; animation-duration:.5s; animation-delay:{T['omvila']:.2f}s">
  <p class="buyuk anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['omvila'] + .1:.2f}s">Önce salon,<br>sonra randevu.</p>
  <div class="serit">
    <span class="on anim" style="animation-name:cizgi; animation-duration:.4s; animation-delay:{T['omvila'] + .35 + 0 * .08:.2f}s"></span>\n    <span class=" anim" style="animation-name:cizgi; animation-duration:.4s; animation-delay:{T['omvila'] + .35 + 1 * .08:.2f}s"></span>\n    <span class="on anim" style="animation-name:cizgi; animation-duration:.4s; animation-delay:{T['omvila'] + .35 + 2 * .08:.2f}s"></span>\n    <span class="vu anim" style="animation-name:cizgi; animation-duration:.4s; animation-delay:{T['omvila'] + .35 + 3 * .08:.2f}s"></span>\n    <span class="on anim" style="animation-name:cizgi; animation-duration:.4s; animation-delay:{T['omvila'] + .35 + 4 * .08:.2f}s"></span>\n  </div>
  <p class="adres anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['omvila'] + .7:.2f}s"><strong>14 gün ücretsiz</strong> · omvila.com.tr</p>
</section>
</body>
</html>
'''
(KLASOR / 'video.html').write_text(html, encoding='utf-8')
