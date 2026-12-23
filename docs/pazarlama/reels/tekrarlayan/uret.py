#!/usr/bin/env python3
"""tekrarlayan/video.html'i üretir. Sahne anları seslendirmenin cümle ve söz öbeği başlarından gelir (zaman.json,
0,3 sn ses gecikmesi dahil); ses değişirse yalnız zaman.json değişir.
Kullanım: python3 docs/pazarlama/reels/tekrarlayan/uret.py && python3 docs/pazarlama/reels/tekrarlayan/efekt.py
          && node docs/pazarlama/reels/ortak/kaydet.mjs tekrarlayan 20.6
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
<title>Reels · Tekrarlayan randevu</title>
<!-- uret.py ile üretilir; elle değiştirmeyin. 1080×1920; seslendirme ses.mp3 (0,3 sn gecikmeli), altında efekt.py'nin
     efektleri; sahneler zaman.json'daki anlara hizalı. Açılış sonrası ürün videosu (plan § 5, 12 Şubat 2027): Yeni
     randevu'da "Tekrar › 4 haftada bir"; sonrakiler takvime kendiliğinden yazılır (AppointmentSeries, Dilim 2); iptalde
     "Yalnız bu randevu" ya da "Bu ve sonrakiler". Ekranlar gorseller/isletme-*@3x.png: İşletme YeniRandevu (Tekrar'a
     kaydırılmış; alt çubuktaki tutar zemin rengiyle örtüldü, fiyat yok kuralı) ve iptal alt sayfası (iki seçim);
     geçici golden testiyle 3x çizildi (plan § 4), test depoya girmedi. Sahte veride tarih 26 Kasım 2026; rozetteki
     sonraki tarihler ondan dört hafta arayla. Müşteri demo verisinden. Güvenli alan: üst ~220, alt ~380 px. -->
<meta name="kapak" content="{T['kapak']}">
<meta name="ses-gecikme" content="300">
<link rel="stylesheet" href="../../../../packages/design-tokens/dist/fonts.css">
<link rel="stylesheet" href="../../../../packages/design-tokens/dist/marka.css">
<link rel="stylesheet" href="../ortak/telefon.css">
{css}{alt_css}  .s1, .s2, .s3 {{ z-index: 2; }}
  .s1 {{ animation: cik .45s cubic-bezier(.5,0,.8,.3) {s2 - .35:.2f}s both; }}
  .s2 {{ animation: cik .45s cubic-bezier(.5,0,.8,.3) {s3 - .35:.2f}s both; }}
  .tel {{ z-index: 1; animation: telefonGir .9s cubic-bezier(.2,.8,.2,1) {s1 + .1:.2f}s both; }}
  @keyframes sondur {{ from {{ opacity: 1; }} to {{ opacity: 0; }} }}
  @keyframes panel {{ from {{ transform: translateY(100%); }} to {{ transform: none; }} }}
  .cerceve {{ position: absolute; border: calc(var(--g) * 3 / 390) solid var(--blok-vurgu); border-radius: calc(var(--g) * 18 / 390); box-shadow: 0 0 0 calc(var(--g) * 4 / 390) rgb(255 255 255 / .6); }}
  .rozet {{ position: absolute; z-index: 3; padding: 22px 34px; border-radius: 999px; background: var(--zemin-yukseltilmis); border: 3px solid var(--cizgi); font-size: 38px; font-weight: 700; box-shadow: 0 20px 44px rgb(0 0 0 / .1); }}
  .rozet b {{ color: var(--blok-vurgu); font-variant-numeric: tabular-nums; }}
{kapanis_css.replace('11.95s', f'{s4:.2f}s')}</style>
</head>
<body>

<header class="ust">
  <span class="ust-etiket">Tekrarlayan randevu</span>
  <img src="../../../../packages/design-tokens/assets/logos/omvila-logo-yatay.svg" alt="OMVILA">
</header>

<!-- 1 · dert -->
<section class="sahne s1">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s1:.2f}s">Dört haftada bir gelir,</span>
    <span class="anim vurgu" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['s1b']:.2f}s">baştan mı yazılır?</span>
  </h1>
</section>

<!-- 2 · seri -->
<section class="sahne s2">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s2:.2f}s">Bir kez girin,</span>
    <span class="anim marka" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['sonraki']:.2f}s">sonrakiler takvimde.</span>
  </h1>
</section>

<!-- 3 · iptal -->
<section class="sahne s3">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s3:.2f}s">Gelemiyorsa yalnız o,</span>
    <span class="anim marka" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['bu']:.2f}s">bırakırsa hepsi.</span>
  </h1>
</section>

<div class="tel" style="--g:{G}px; left:{(1080 - G - 28) // 2}px; top:650px">
  <div class="ekran">
    <div class="katman">{durum}<div class="uygulama"><img src="gorseller/isletme-yeni-randevu-tekrar@3x.png" alt="">
      {kutu(14, 30, 362, 81, T['s1b'], s2 - .2)}
      {kutu(14, 630, 362, 116, T['dort'] - .1, s3 - .2)}
    </div></div>
    <div class="katman anim" style="animation-name:belir; animation-duration:.3s; animation-delay:{s3 - .2:.2f}s">{durum}<div class="uygulama"><img src="gorseller/isletme-iptal-bu@3x.png" alt="">
      {kutu(16, 568, 152, 44, s3 + .5, T['birakirsa'] - .1)}
    </div></div>
    <div class="katman anim" style="animation-name:belir; animation-duration:.2s; animation-delay:{T['birakirsa'] + .1:.2f}s">{durum}<div class="uygulama"><img src="gorseller/isletme-iptal-tekrar@3x.png" alt="">
      {kutu(165, 568, 166, 44, T['bu'], s4 + .3)}
    </div></div>
  </div>
  <div class="halka anim" style="{pt(205, 722)}; animation-name:dokun; animation-duration:.7s; animation-delay:{T['dort'] - .2:.2f}s; animation-timing-function:ease-out"></div>
  <div class="halka anim" style="{pt(248, 590)}; animation-name:dokun; animation-duration:.7s; animation-delay:{T['birakirsa']:.2f}s; animation-timing-function:ease-out"></div>
</div>
<div class="rozet anim" style="left:110px; top:1500px; white-space:nowrap; animation: yuksel .5s cubic-bezier(.2,.8,.2,1) {T['sonraki'] + .35:.2f}s both, sondur .3s ease-in {s3 - .2:.2f}s forwards">Takvime yazılır: <b>24 Ara · 21 Oca · 18 Şub</b></div>

<!-- 4 · kapanış -->
<section class="sahne s4">
  <img class="anim" src="../../../../packages/design-tokens/assets/logos/omvila-logo-yatay-ters.svg" alt="OMVILA" style="height:96px; align-self:flex-start; margin-bottom:110px; animation-name:belir; animation-duration:.5s; animation-delay:{s4 + .25:.2f}s">
  <p class="buyuk anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s4 + .35:.2f}s">Bir kez girin,<br>gerisi takvimde.</p>
  <div class="serit">
'''
for i, c in enumerate(['on', '', 'on', 'vu', 'on']):
    html += f'    <span class="{c} anim" style="animation-name:cizgi; animation-duration:.4s; animation-delay:{s4 + .6 + i * .08:.2f}s"></span>\n'
html += f'''  </div>
  <p class="adres anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s4 + .95:.2f}s"><strong>14 gün ücretsiz</strong> · omvila.com.tr</p>
</section>

</body>
</html>
'''
(KLASOR / 'video.html').write_text(html, encoding='utf-8')
