#!/usr/bin/env python3
"""ozel-gun/video.html'i üretir. Sahne anları seslendirmenin cümle ve söz öbeği başlarından gelir (zaman.json,
0,3 sn ses gecikmesi dahil); ses değişirse yalnız zaman.json değişir.
Kullanım: python3 docs/pazarlama/reels/ozel-gun/uret.py && python3 docs/pazarlama/reels/ozel-gun/efekt.py
          && node docs/pazarlama/reels/ortak/kaydet.mjs ozel-gun 15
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
<title>Reels · Özel gün</title>
<!-- uret.py ile üretilir; elle değiştirmeyin. 1080×1920; seslendirme ses.mp3 (0,3 sn gecikmeli), altında efekt.py'nin
     efektleri; sahneler zaman.json'daki anlara hizalı. Açılış sonrası ürün videosu (plan § 5, 5 Şubat 2027): Çalışma
     saatleri › Özel gün ekle; kapalı gün o gün online randevuya kapanır (müşterinin gün şeridinde "Kapalı"), özel saat
     yalnız o günün saatini değiştirir (Dilim 2, Dilim 10). Ekranlar gorseller/isletme-*@3x.png: İşletme CalismaSaatleri
     (Özel günler ve tatiller'e kaydırılmış), OzelGunEkle (Kapalı) ve OzelGunEkleOzelSaat; üçü geçici golden testiyle 3x
     çizildi (plan § 4), test depoya girmedi. Örnek günler uydurmadır. Güvenli alan: üst ~220, alt ~380 px. -->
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
  <span class="ust-etiket">Özel gün</span>
  <img src="../../../../packages/design-tokens/assets/logos/omvila-logo-yatay.svg" alt="OMVILA">
</header>

<!-- 1 · dert -->
<section class="sahne s1">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s1:.2f}s">Salon kapalı,</span>
    <span class="anim vurgu" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['s1b']:.2f}s">bağlantı açık mı?</span>
  </h1>
</section>

<!-- 2 · kapalı gün -->
<section class="sahne s2">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s2:.2f}s">Özel gün ekleyin,</span>
    <span class="anim marka" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['kapanir']:.2f}s">o gün kapanır.</span>
  </h1>
</section>

<!-- 3 · özel saat -->
<section class="sahne s3">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s3:.2f}s">Uzun gün mü?</span>
    <span class="anim marka" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['saat']:.2f}s">Yalnız o günün saati.</span>
  </h1>
</section>

<div class="tel" style="--g:{G}px; left:{(1080 - G - 28) // 2}px; top:650px">
  <div class="ekran">
    <div class="katman">{durum}<div class="uygulama"><img src="gorseller/isletme-calisma-saatleri@3x.png" alt="">
      {kutu(14, 684, 362, 63, s2 - .1, s2 + .5)}
    </div></div>
    <div class="katman anim" style="animation-name:belir; animation-duration:.3s; animation-delay:{s2 + .45:.2f}s">{durum}<div class="uygulama"><img src="gorseller/isletme-ozel-gun-kapali@3x.png" alt="">
      {kutu(18, 486, 354, 56, s2 + .8, T['kapanir'] - .1)}
      {kutu(18, 710, 354, 48, T['kapanir'], s3 - .2)}
    </div></div>
    <div class="katman anim" style="animation-name:belir; animation-duration:.3s; animation-delay:{s3 - .15:.2f}s">{durum}<div class="uygulama"><img src="gorseller/isletme-ozel-gun-saat@3x.png" alt="">
      {kutu(18, 617, 354, 48, s3 + .2, T['saat'] - .1)}
      {kutu(16, 702, 358, 56, T['saat'], T['liste'] - .2)}
    </div></div>
    <div class="katman anim" style="animation-name:belir; animation-duration:.3s; animation-delay:{T['liste'] - .15:.2f}s">{durum}<div class="uygulama"><img src="gorseller/isletme-calisma-saatleri@3x.png" alt="">
      {kutu(14, 536, 362, 150, T['liste'] + .2, s4 + .3)}
    </div></div>
  </div>
  <div class="halka anim" style="{pt(70, 715)}; animation-name:dokun; animation-duration:.7s; animation-delay:{s2 + .1:.2f}s; animation-timing-function:ease-out"></div>
  <div class="halka anim" style="{pt(280, 640)}; animation-name:dokun; animation-duration:.7s; animation-delay:{s3 - .1:.2f}s; animation-timing-function:ease-out"></div>
</div>
<div class="rozet anim" style="left:150px; top:1500px; white-space:nowrap; animation: yuksel .5s cubic-bezier(.2,.8,.2,1) {T['kapanir'] + .35:.2f}s both, sondur .3s ease-in {s3 - .2:.2f}s forwards">Müşteri görür: <b>17 Şubat · Kapalı</b></div>
<div class="rozet anim" style="left:150px; top:1500px; white-space:nowrap; animation: yuksel .5s cubic-bezier(.2,.8,.2,1) {T['saat'] + .35:.2f}s both, sondur .3s ease-in {T['liste'] - .2:.2f}s forwards">Müşteri görür: <b>14 Şubat · 09:00–22:00</b></div>

<!-- 4 · kapanış -->
<section class="sahne s4">
  <img class="anim" src="../../../../packages/design-tokens/assets/logos/omvila-logo-yatay-ters.svg" alt="OMVILA" style="height:96px; align-self:flex-start; margin-bottom:110px; animation-name:belir; animation-duration:.5s; animation-delay:{s4 + .25:.2f}s">
  <p class="buyuk anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s4 + .35:.2f}s">Kapalı gün,<br>bağlantıda da kapalı.</p>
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
