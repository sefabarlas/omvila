#!/usr/bin/env python3
"""personel/video.html'i üretir. Sahne anları seslendirmenin cümle ve söz öbeği başlarından gelir (zaman.json,
0,3 sn ses gecikmesi dahil); ses değişirse yalnız zaman.json değişir.
Kullanım: python3 docs/pazarlama/reels/personel/uret.py && python3 docs/pazarlama/reels/personel/efekt.py
          && node docs/pazarlama/reels/ortak/kaydet.mjs personel 15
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
<title>Reels · Personel</title>
<!-- uret.py ile üretilir; elle değiştirmeyin. 1080×1920; seslendirme ses.mp3 (0,3 sn gecikmeli), altında efekt.py'nin
     efektleri; sahneler zaman.json'daki anlara hizalı. Açılış sonrası ürün videosu (plan § 5, 29 Ocak 2027): personel
     kendi telefonuyla girer ve yalnız kendi takvimini görür (calendar.view K), rolü sahip verir, müşteri numarası
     personelde maskeli (customer.phone.view yok; roller-yetkiler.md). Ekranlar gorseller/isletme-*@3x.png: İşletme
     Personel, PersonelRol (yalnız alttan açılan panel), personel oturumunda Takvimim ve MusteriKartiYeni goldenleri,
     3x (plan § 4); Takvimim için geçici golden testi yazıldı, depoya girmedi. Güvenli alan: üst ~220, alt ~380 px.
     Adlar uydurmadır. -->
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
  .ortu {{ position: absolute; inset: 0; background: rgb(20 24 22 / .45); }}
  .rol {{ position: absolute; left: 0; right: 0; bottom: 0; }}
  .tel .uygulama .rol img {{ position: static; display: block; width: 100%; }}
  .cerceve {{ position: absolute; border: calc(var(--g) * 3 / 390) solid var(--blok-vurgu); border-radius: calc(var(--g) * 18 / 390); box-shadow: 0 0 0 calc(var(--g) * 4 / 390) rgb(255 255 255 / .6); }}
  .rozet {{ position: absolute; z-index: 3; padding: 22px 34px; border-radius: 999px; background: var(--zemin-yukseltilmis); border: 3px solid var(--cizgi); font-size: 38px; font-weight: 700; box-shadow: 0 20px 44px rgb(0 0 0 / .1); }}
  .rozet b {{ color: var(--blok-vurgu); font-variant-numeric: tabular-nums; }}
{kapanis_css.replace('11.95s', f'{s4:.2f}s')}</style>
</head>
<body>

<header class="ust">
  <span class="ust-etiket">Personel</span>
  <img src="../../../../packages/design-tokens/assets/logos/omvila-logo-yatay.svg" alt="OMVILA">
</header>

<!-- 1 · dert: ekip büyüdü -->
<section class="sahne s1">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s1:.2f}s">Ekip büyüdü,</span>
    <span class="anim vurgu" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['s1b']:.2f}s">kim neyi görsün?</span>
  </h1>
</section>

<!-- 2 · kendi telefonu, kendi takvimi -->
<section class="sahne s2">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s2:.2f}s">Kendi telefonu,</span>
    <span class="anim marka" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['yalniz']:.2f}s">kendi takvimi.</span>
  </h1>
</section>

<!-- 3 · rol ve maskeli numara -->
<section class="sahne s3">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s3:.2f}s">Rolü siz verirsiniz,</span>
    <span class="anim marka" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['musteri']:.2f}s">numara gizli kalır.</span>
  </h1>
</section>

<div class="tel" style="--g:{G}px; left:{(1080 - G - 28) // 2}px; top:650px">
  <div class="ekran">
    <div class="katman">{durum}<div class="uygulama"><img src="gorseller/isletme-personel@3x.png" alt="">
      {kutu(12, 112, 366, 474, s1 + 1.3, s2 - .1)}
    </div></div>
    <div class="katman anim" style="animation-name:belir; animation-duration:.3s; animation-delay:{s2 + .35:.2f}s">{durum}<div class="uygulama"><img src="gorseller/isletme-takvimim@3x.png" alt="">
      {kutu(10, 38, 172, 52, T['yalniz'] - .05, T['takvim'] + .5)}
      {kutu(58, 190, 322, 400, T['takvim'] + .1, s3 - .2)}
    </div></div>
    <div class="katman anim" style="animation-name:belir; animation-duration:.3s; animation-delay:{s3 - .15:.2f}s">{durum}<div class="uygulama"><img src="gorseller/isletme-personel@3x.png" alt="">
      <div class="ortu anim" style="animation-name:belir; animation-duration:.3s; animation-delay:{s3 + .25:.2f}s"></div>
      <div class="rol" style="animation: panel .45s cubic-bezier(.2,.8,.2,1) {s3 + .25:.2f}s both"><img src="gorseller/isletme-personel-rol@3x.png" alt=""></div>
      {kutu(12, 608, 366, 78, s3 + .8, T['musteri'] - .3)}
    </div></div>
    <div class="katman anim" style="animation-name:belir; animation-duration:.3s; animation-delay:{T['musteri'] - .2:.2f}s">{durum}<div class="uygulama"><img src="gorseller/isletme-musteri-maskeli@3x.png" alt="">
      {kutu(192, 89, 118, 28, T['numara'] - .1, s4)}
    </div></div>
  </div>
  <div class="halka anim" style="{pt(200, 263)}; animation-name:dokun; animation-duration:.7s; animation-delay:{s3 - .1:.2f}s; animation-timing-function:ease-out"></div>
</div>
<div class="rozet anim" style="left:190px; top:1500px; white-space:nowrap; animation-name:yuksel; animation-duration:.5s; animation-delay:{T['numara']:.2f}s; animation-fill-mode:both">Personel görür: <b>0532 *** ** 18</b></div>

<!-- 4 · kapanış -->
<section class="sahne s4">
  <img class="anim" src="../../../../packages/design-tokens/assets/logos/omvila-logo-yatay-ters.svg" alt="OMVILA" style="height:96px; align-self:flex-start; margin-bottom:110px; animation-name:belir; animation-duration:.5s; animation-delay:{s4 + .25:.2f}s">
  <p class="buyuk anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s4 + .35:.2f}s">Ekip büyür,<br>düzen sizde.</p>
  <div class="serit">
'''
for i, c in enumerate(['on', '', 'on', 'vu', 'on']):
    html += f'    <span class="{c} anim" style="animation-name:cizgi; animation-duration:.4s; animation-delay:{s4 + .6 + i * .08:.2f}s"></span>\n'
html += f'''  </div>
  <p class="adres anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s4 + .95:.2f}s"><strong>31 Ocak’a kadar 30 gün ücretsiz</strong><br>omvila.com.tr</p>
</section>

</body>
</html>
'''
(KLASOR / 'video.html').write_text(html, encoding='utf-8')
