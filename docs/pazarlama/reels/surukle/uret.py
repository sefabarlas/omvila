#!/usr/bin/env python3
"""surukle/video.html'i üretir. Sahne anları seslendirmenin cümle ve söz öbeği başlarından gelir (zaman.json,
0,3 sn ses gecikmesi dahil); ses değişirse yalnız zaman.json değişir.
Kullanım: python3 docs/pazarlama/reels/surukle/uret.py && python3 docs/pazarlama/reels/surukle/efekt.py
          && node docs/pazarlama/reels/ortak/kaydet.mjs surukle 20.6
"""
import json
from pathlib import Path

KLASOR = Path(__file__).resolve().parent
T = json.loads((KLASOR / 'zaman.json').read_text(encoding='utf-8'))
src = (KLASOR.parent / 'gelmedi' / 'video.html').read_text(encoding='utf-8')
css = src[src.index('<style>'):src.index('  /* Sahne 1: saat */')]
kapanis_css = src[src.index('  .s4 {'):src.index('</style>')]

# Takvim görseli: TakvimSaltOkunur.png'nin takvim kartı (x 276, y 380, 866×560; 09:00–16:50), ölçek O.
O = 1040 / 866
SAAT = 64          # bir saat, görsel pikseli
KOLON = 270        # bir personel kolonu
BLOK = dict(x=61, y=319, w=260, h=44)   # Derya Şahin, Alya 13:00
s1, s2, s3, s4 = T['s1'], T['s2'], T['s3'], T['s4']
s3b = T['s3b']


def px(v):
    return f'{v * O:.1f}px'


# Sürükleme yolu: (an, dx, dy) görsel pikseli; 0,0 = Alya 13:00
YOL = [
    (s2 + .06, 0, 0), (s2 + 1.2, 0, 0), (s2 + 2.0, 0, 96),            # Alya 14:30
    (s3 + .2, 0, 96), (s3 + .7, 0, 96), (s3 + 1.5, 2 * KOLON, 64),    # Zeynep 14:00
    (s3b + .1, 2 * KOLON, 64), (s3b + .4, 2 * KOLON, 64), (s3b + 1.1, KOLON, 96),  # Mert 14:30 (dolu)
    (s3b + 1.25, KOLON, 96), (s3b + 1.75, 2 * KOLON, 64),             # geri döner
]
SON = 20.6


def yol_keyframes():
    kare = [f'0% {{ transform: translate(0,0); }}']
    for t, dx, dy in YOL:
        kare.append(f'{t / SON * 100:.3f}% {{ transform: translate({px(dx)},{px(dy)}); }}')
    kare.append(f'100% {{ transform: translate({px(YOL[-1][1])},{px(YOL[-1][2])}); }}')
    return '@keyframes yol { ' + ' '.join(kare) + ' }'


def kaldir(bas, son):
    """Tutulan blok: gölge ve hafif büyüme bas–son arasında."""
    return f'kalk .2s ease-out {bas:.2f}s both, birak .2s ease-in {son:.2f}s forwards'


def hedef(dx, dy, bas, son, ipucu, sinif='', sag=False):
    x, y = BLOK['x'] + dx, BLOK['y'] + dy
    yer = f'right:{px(6)}' if sag else f'left:{px(x + 4)}'
    gor = f'animation: belir .15s ease-out {bas:.2f}s both, sondur .2s ease-in {son:.2f}s forwards'
    return (f'<i class="hedef {sinif}" style="left:{px(x)}; top:{px(y)}; width:{px(BLOK["w"])}; height:{px(BLOK["h"])}; {gor}"></i>'
            f'<span class="ipucu" style="{yer}; top:{px(y - 40)}; {gor}">{ipucu}</span>')


html = f'''<!DOCTYPE html>
<html lang="tr">
<head>
<meta charset="utf-8">
<title>Reels · Sürükle-bırak</title>
<!-- uret.py ile üretilir; elle değiştirmeyin. 1080×1920; seslendirme ses.mp3 (0,3 sn gecikmeli), altında efekt.py'nin
     efektleri; sahneler zaman.json'daki anlara hizalı. Açılış sonrası ürün videosu (plan § 5, 19 Şubat 2027): salon
     panelinin takviminde randevu sürüklenip yeni saate (aynı kişi) ve başka personele taşınır; ipucu metni
     CalendarPage.describeDrop'tan ("… · müşteriye mesaj gider"); dolu saate bırakılınca blok geri döner, "Saat dolu:
     … artık boş değil." (Dilim 2 KK12). Sürükle-bırak yalnız panelde; telefon gösterilmez. Takvim
     gorseller/panel-takvim.png: design/ekranlar/salon-paneli/TakvimSaltOkunur.png'nin takvim kartı (aynı gün verisi,
     salt okunur şeridi ve özet kartları kırpıldı, tutar görünmez); sürüklenen blok aynı görselden kesilir. Adlar
     tasarımdaki uydurma adlardır. Güvenli alan: üst ~220, alt ~380 px. -->
<meta name="kapak" content="{T['kapak']}">
<meta name="ses-gecikme" content="300">
<link rel="stylesheet" href="../../../../packages/design-tokens/dist/fonts.css">
<link rel="stylesheet" href="../../../../packages/design-tokens/dist/marka.css">
{css}  .s1, .s2, .s3 {{ z-index: 2; }}
  .s1 {{ animation: cik .45s cubic-bezier(.5,0,.8,.3) {s2 - .35:.2f}s both; }}
  .s2 {{ animation: cik .45s cubic-bezier(.5,0,.8,.3) {s3 - .35:.2f}s both; }}
  @keyframes sondur {{ from {{ opacity: 1; }} to {{ opacity: 0; }} }}
  @keyframes ekranGir {{ from {{ opacity: 0; transform: translateY(240px); }} to {{ opacity: 1; transform: none; }} }}
  @keyframes kalk {{ from {{ box-shadow: none; scale: 1; }} to {{ box-shadow: 0 {px(14)} {px(30)} rgb(0 0 0 / .22); scale: 1.04; }} }}
  @keyframes birak {{ from {{ box-shadow: 0 {px(14)} {px(30)} rgb(0 0 0 / .22); scale: 1.04; }} to {{ box-shadow: none; scale: 1; }} }}
  {yol_keyframes()}
  .takvim {{ position: absolute; left: 20px; top: 650px; width: {px(866)}; height: {px(560)}; border-radius: 22px; overflow: visible; z-index: 1;
            animation: ekranGir .8s cubic-bezier(.2,.8,.2,1) {s1 + .2:.2f}s both; }}
  .takvim > img {{ display: block; width: 100%; border-radius: 22px; box-shadow: 0 30px 70px rgb(0 0 0 / .12); }}
  .takvim .yama, .takvim .blok {{ position: absolute; background-image: url(gorseller/panel-takvim.png); background-size: {px(866)} {px(560)}; }}
  .yama {{ left: {px(BLOK['x'] - 2)}; top: {px(BLOK['y'] - 4)}; width: {px(BLOK['w'] + 4)}; height: {px(BLOK['h'] + 8)};
          background-position: -{px(BLOK['x'] - 2)} -{px(BLOK['y'] - 4 + SAAT)}; animation: belir .01s linear {s2 + .06:.2f}s both; }}
  .blok {{ left: {px(BLOK['x'])}; top: {px(BLOK['y'])}; width: {px(BLOK['w'])}; height: {px(BLOK['h'])}; border-radius: {px(6)};
          background-position: -{px(BLOK['x'])} -{px(BLOK['y'])}; z-index: 3;
          animation: yol {SON}s linear 0s both, {kaldir(s2 + .06, s2 + 2.05)}, {kaldir(s3 + .2, s3 + 1.55)}, {kaldir(s3b + .1, s3b + 1.8)}; }}
  .blok b {{ position: absolute; right: 0; top: {px(2)}; width: {px(66)}; height: {px(20)}; padding-right: {px(8)}; text-align: right;
             background: var(--zemin-marka-yumusak); color: var(--metin); font-size: {px(11.5)}; font-weight: 600; line-height: {px(20)}; opacity: 0; }}
  .hedef {{ position: absolute; z-index: 2; border: {px(2)} dashed var(--marka); border-radius: {px(6)}; background: rgb(255 255 255 / .35); }}
  .hedef.dolu {{ border-color: var(--hata); background: var(--zemin-vurgu-yumusak); }}
  .ipucu {{ position: absolute; z-index: 4; white-space: nowrap; padding: {px(5)} {px(10)}; border-radius: {px(6)}; background: var(--zemin-marka); color: var(--metin-ters); font-size: {px(14)}; font-weight: 700; }}
  .uyari {{ position: absolute; z-index: 4; white-space: nowrap; padding: 20px 30px; border-radius: 18px; background: var(--zemin-vurgu-yumusak); color: var(--hata); border: 3px solid var(--hata); font-size: 34px; font-weight: 700; }}
  .rozet {{ position: absolute; z-index: 3; padding: 22px 34px; border-radius: 999px; background: var(--zemin-yukseltilmis); border: 3px solid var(--cizgi); font-size: 38px; font-weight: 700; box-shadow: 0 20px 44px rgb(0 0 0 / .1); white-space: nowrap; }}
  .rozet b {{ color: var(--blok-vurgu); font-variant-numeric: tabular-nums; }}
  .rozet.soru {{ border-radius: 40px 40px 40px 12px; font-weight: 600; }}
{kapanis_css.replace('11.95s', f'{s4:.2f}s')}</style>
</head>
<body>
<header class="ust">
  <span class="ust-etiket">Sürükle-bırak</span>
  <img src="../../../../packages/design-tokens/assets/logos/omvila-logo-yatay.svg" alt="OMVILA">
</header>
<!-- 1 · dert -->
<section class="sahne s1">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s1:.2f}s">Müşteri arıyor,</span>
    <span class="anim vurgu" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['s1b']:.2f}s">saat değişecek.</span>
  </h1>
</section>
<!-- 2 · sürükle -->
<section class="sahne s2">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s2:.2f}s">Tutun,</span>
    <span class="anim marka" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['s2b']:.2f}s">sürükleyin.</span>
  </h1>
</section>
<!-- 3 · personel ve dolu saat -->
<section class="sahne s3">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s3:.2f}s">Başka kişiye de,</span>
    <span class="anim vurgu" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['s3b']:.2f}s">dolu saate değil.</span>
  </h1>
</section>
<div class="takvim">
  <img src="gorseller/panel-takvim.png" alt="">
  <i class="yama"></i>
  {hedef(0, 96, s2 + 1.4, s2 + 2.05, 'Saati değiştir · 14:30–15:15 · müşteriye mesaj gider')}
  {hedef(2 * KOLON, 64, s3 + .9, s3 + 1.55, "Zeynep Aksoy'a taşı · 14:00–14:45 · müşteriye mesaj gider", sag=True)}
  {hedef(KOLON, 96, s3b + .7, s3b + 1.25, "Mert Demir'e taşı · 14:30–15:15 · müşteriye mesaj gider", 'dolu', sag=True)}
  <i class="blok"><b style="animation: belir .1s linear {s2 + 2.0:.2f}s both, sondur .1s linear {s3 + 1.5:.2f}s forwards">14:30</b><b style="animation: belir .1s linear {s3 + 1.5:.2f}s both">14:00</b></i>
  </div>
<div class="uyari anim" style="left:110px; top:1400px; animation: pop .3s ease-out {s3b + 1.25:.2f}s both, sondur .2s ease-in {T['binmez'] - .2:.2f}s forwards">Saat dolu: 14:30 artık boş değil.</div>
<div class="rozet soru anim" style="left:110px; top:1400px; animation: yuksel .5s cubic-bezier(.2,.8,.2,1) {T['s1b'] + .1:.2f}s both, sondur .3s ease-in {s2 - .3:.2f}s forwards">"Saatimi biraz ileri alabilir miyiz?"</div>
<div class="rozet anim" style="left:110px; top:1400px; animation: yuksel .5s cubic-bezier(.2,.8,.2,1) {T['mesaj']:.2f}s both, sondur .3s ease-in {s3 - .3:.2f}s forwards">Müşteriye gider: <b>yeni saat 14:30</b></div>
<div class="rozet anim" style="left:110px; top:1400px; animation: yuksel .5s cubic-bezier(.2,.8,.2,1) {T['binmez']:.2f}s both, sondur .3s ease-in {s4 - .3:.2f}s forwards">İki randevu <b>üst üste binmez.</b></div>
<!-- 4 · kapanış -->
<section class="sahne s4">
  <img class="anim" src="../../../../packages/design-tokens/assets/logos/omvila-logo-yatay-ters.svg" alt="OMVILA" style="height:96px; align-self:flex-start; margin-bottom:110px; animation-name:belir; animation-duration:.5s; animation-delay:{T['omvila']:.2f}s">
  <p class="buyuk anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['omvila'] + .1:.2f}s">Sürükleyin,<br>müşteri haber alsın.</p>
  <div class="serit">
''' + ''.join(f'    <span class="{c} anim" style="animation-name:cizgi; animation-duration:.4s; animation-delay:{T["omvila"] + .35 + i * .08:.2f}s"></span>\n' for i, c in enumerate(['on', '', 'on', 'vu', 'on'])) + f'''  </div>
  <p class="adres anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['omvila'] + .7:.2f}s"><strong>14 gün ücretsiz</strong> · omvila.com.tr</p>
</section>
</body>
</html>
'''
(KLASOR / 'video.html').write_text(html, encoding='utf-8')
print(KLASOR / 'video.html')
