#!/usr/bin/env python3
"""musteri-karti/video.html'i üretir. Sahne anları seslendirmenin cümle ve söz öbeği başlarından gelir (zaman.json,
0,3 sn ses gecikmesi dahil); ses değişirse yalnız zaman.json değişir.
Kullanım: python3 docs/pazarlama/reels/musteri-karti/uret.py && python3 docs/pazarlama/reels/musteri-karti/efekt.py
          && node docs/pazarlama/reels/ortak/kaydet.mjs musteri-karti 15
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
KAYMA = 166          # Not bölümü için uygulama ekranı bu kadar pt yukarı kayar (görüntü 1010 pt, pencere 844 pt)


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
<title>Reels · Müşteri kartı</title>
<!-- uret.py ile üretilir; elle değiştirmeyin. 1080×1920; seslendirme ses.mp3 (0,3 sn gecikmeli), altında efekt.py'nin
     efektleri; sahneler zaman.json'daki anlara hizalı. Açılış sonrası ürün videosu (plan § 5, 22 Ocak 2027): müşteri
     kartında geçmiş (hizmet, personel, tarih), not, paket ve ziyaret sayısı. Not müşteri eklenirken yazılır; video
     "not yazın" demez. Ekranlar gorseller/isletme-musteri-*@3x.png: İşletme MusteriKarti ve MusteriKartiPaketler
     goldenleri, 3x (plan § 4); fiyat göstermemek için çekimde satır ve paket tutarları çıkarıldı, Toplam boş ("—").
     Güvenli alan: üst ~220, alt ~380 px. Adlar uydurmadır. -->
<meta name="kapak" content="{T['kapak']}">
<meta name="ses-gecikme" content="300">
<link rel="stylesheet" href="../../../../packages/design-tokens/dist/fonts.css">
<link rel="stylesheet" href="../../../../packages/design-tokens/dist/marka.css">
<link rel="stylesheet" href="../ortak/telefon.css">
{css}{alt_css}  .s1, .s2, .s3 {{ z-index: 2; }}
  .s1 {{ animation: cik .45s cubic-bezier(.5,0,.8,.3) {s2 - .35:.2f}s both; }}
  .s2 {{ animation: cik .45s cubic-bezier(.5,0,.8,.3) {s3 - .35:.2f}s both; }}
  .tel {{ z-index: 1; animation: telefonGir .9s cubic-bezier(.2,.8,.2,1) {s2 - .1:.2f}s both; }}
  @keyframes kart {{ 0% {{ opacity: 0; transform: translateY(50px) scale(.9) rotate(var(--r)); }} 100% {{ opacity: 1; transform: rotate(var(--r)); }} }}
  .soru-kart {{ position: absolute; padding: 26px 40px; border-radius: 999px; background: var(--zemin-yukseltilmis); border: 3px dashed var(--blok-vurgu); font-size: 46px; font-weight: 700; color: var(--blok-vurgu); box-shadow: 0 20px 44px rgb(0 0 0 / .08); }}
  .msj {{ position: absolute; left: 90px; top: 1430px; z-index: 3; }}
  .msj small {{ display: block; font-size: 26px; font-weight: 700; letter-spacing: .06em; text-transform: uppercase; color: var(--metin-ikincil); margin-bottom: 8px; }}
  .msj p {{ display: inline-block; padding: 24px 34px 26px; border-radius: 38px 38px 38px 10px; background: var(--zemin-yukseltilmis); border: 3px solid var(--cizgi); font-size: 42px; line-height: 54px; font-weight: 600; box-shadow: 0 20px 44px rgb(0 0 0 / .1); }}
  @keyframes sondur {{ from {{ opacity: 1; }} to {{ opacity: 0; }} }}
  @keyframes yukari {{ to {{ transform: translateY(calc(var(--g) * -{KAYMA} / 390)); }} }}
  .kay {{ position: absolute; inset: 0; animation: yukari .55s cubic-bezier(.4,0,.2,1) {s3 - .4:.2f}s both; }}
  .kay img {{ position: absolute; left: 0; top: 0; width: 100%; display: block; }}
  .cerceve {{ position: absolute; border: calc(var(--g) * 3 / 390) solid var(--blok-vurgu); border-radius: calc(var(--g) * 18 / 390); box-shadow: 0 0 0 calc(var(--g) * 4 / 390) rgb(255 255 255 / .6); }}
{kapanis_css.replace('11.95s', f'{s4:.2f}s')}</style>
</head>
<body>

<header class="ust">
  <span class="ust-etiket">Müşteri kartı</span>
  <img src="../../../../packages/design-tokens/assets/logos/omvila-logo-yatay.svg" alt="OMVILA">
</header>

<!-- 1 · dert: geçen sefer ne yapılmıştı? -->
<section class="sahne s1">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s1:.2f}s">Geçen sefer</span>
    <span class="anim vurgu" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['s1b']:.2f}s">ne yapılmıştı?</span>
  </h1>
'''
for metin, x, y, r, t in [('Hangi hizmet?', 130, 760, '-3deg', .7), ('Kim yaptı?', 470, 960, '2deg', 1.5),
                          ('Ne zaman?', 170, 1160, '-2deg', 2.2)]:
    html += (f'  <div class="soru-kart" style="left:{x}px; top:{y}px; --r:{r}; animation: kart .45s cubic-bezier(.2,.8,.2,1) '
             f'{s1 + t:.2f}s both">{metin}</div>\n')
html += f'''  <div class="msj anim" style="animation-name:yuksel; animation-duration:.5s; animation-delay:{s1 + .2:.2f}s"><small>Koltukta · Selin</small><p>Geçen seferki gibi olsun.</p></div>
</section>

<!-- 2 · çözüm: kartı açın, geçmiş orada -->
<section class="sahne s2">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s2:.2f}s">Kartı açın,</span>
    <span class="anim marka" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['orada']:.2f}s">hepsi orada.</span>
  </h1>
</section>

<!-- 3 · not, paket, ziyaret -->
<section class="sahne s3">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s3:.2f}s">Not, paket, ziyaret</span>
    <span class="anim marka" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['s3b']:.2f}s">tek kartta.</span>
  </h1>
</section>

<div class="tel" style="--g:{G}px; left:{(1080 - G - 28) // 2}px; top:650px">
  <div class="ekran">
    <div class="katman">{durum}<div class="uygulama"><div class="kay"><img src="gorseller/isletme-musteri-karti@3x.png" alt="">
      {kutu(12, 608, 366, 228, T['hizmet'], s3 - .45)}
      {kutu(12, 886, 366, 92, s3 + .05, T['paket'] - .05)}
    </div></div></div>
    <div class="katman anim" style="animation-name:belir; animation-duration:.3s; animation-delay:{T['paket']:.2f}s">{durum}<div class="uygulama"><img src="gorseller/isletme-musteri-paketler@3x.png" alt="">
      {kutu(402 - 390, 366, 366, 216, T['paket'] + .2, T['ziyaret'] - .05)}
      {kutu(12, 208, 122, 90, T['ziyaret'] + .05, s4)}
    </div></div>
  </div>
  <div class="halka anim" style="{pt(70, 646)}; animation-name:dokun; animation-duration:.7s; animation-delay:{T['hizmet'] - .25:.2f}s; animation-timing-function:ease-out"></div>
  <div class="halka anim" style="{pt(150, 406)}; animation-name:dokun; animation-duration:.7s; animation-delay:{T['paket'] - .2:.2f}s; animation-timing-function:ease-out"></div>
</div>

<!-- 4 · kapanış -->
<section class="sahne s4">
  <img class="anim" src="../../../../packages/design-tokens/assets/logos/omvila-logo-yatay-ters.svg" alt="OMVILA" style="height:96px; align-self:flex-start; margin-bottom:110px; animation-name:belir; animation-duration:.5s; animation-delay:{s4 + .25:.2f}s">
  <p class="buyuk anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s4 + .35:.2f}s">Geçen sefer<br>artık belli.</p>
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
