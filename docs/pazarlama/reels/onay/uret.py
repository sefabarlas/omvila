#!/usr/bin/env python3
"""onay/video.html'i üretir. Sahne anları seslendirmenin cümle başlarından gelir (T); ses değişirse yalnız T değişir.
Kullanım: python3 docs/pazarlama/reels/onay/uret.py && python3 docs/pazarlama/reels/onay/efekt.py
          && node docs/pazarlama/reels/ortak/kaydet.mjs onay <süre>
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
tik = T['dokun_anahtar']
onayla = T['dokun_onayla']
G = 400


def pt(x, y):
    """Uygulama noktası (pt, durum çubuğu hariç) → .tel içindeki konum."""
    return f'left:calc(14px + var(--g) * {x} / 390); top:calc(14px + var(--g) * (54 + {y}) / 390)'


html = f'''<!DOCTYPE html>
<html lang="tr">
<head>
<meta charset="utf-8">
<title>Reels · Onay</title>
<!-- uret.py ile üretilir; elle değiştirmeyin. 1080×1920; seslendirme ses.mp3 (0,3 sn gecikmeli), altında efekt.py'nin
     efektleri; sahneler zaman.json'daki cümle başlarına hizalı. Açılış sonrası ürün videosu (plan § 5, 15 Ocak 2027):
     "Randevular onayımla kesinleşsin" (RequiresApproval, marka ayarı) açılır; online talep "Onay bekliyor" düşer,
     Bildirimler'de tek dokunuşla onaylanır, müşteriye appointment.approved gider (metin bildirimler.md'den, kanal adı
     yazılmaz). Hizmete özel onay anılmaz. Ekranlar gorseller/isletme-onay-*@3x.png: İşletme ekran goldenleri, 3x
     (plan § 4). Anahtarın kapalı hâli ekranın üstüne çizilir. Güvenli alan: üst ~220, alt ~380 px. -->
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
  @keyframes dagil {{ to {{ opacity: 0; transform: translateY(220px) rotate(var(--r)) scale(.85); }} }}
  .talep {{ position: absolute; width: 640px; padding: 30px 36px; border-radius: 32px; background: var(--zemin-yukseltilmis); border: 3px solid var(--cizgi); box-shadow: 0 24px 50px rgb(0 0 0 / .1); }}
  .talep small {{ display: block; font-size: 26px; font-weight: 700; letter-spacing: .06em; text-transform: uppercase; color: var(--metin-ikincil); }}
  .talep b {{ display: block; margin-top: 8px; font-size: 42px; font-weight: 700; }}
  .talep span {{ display: block; margin-top: 4px; font-size: 32px; font-weight: 600; color: var(--metin-ikincil); }}
  /* Anahtar: kapalı hâli ekranın üstüne çizilir, dokununca açılır */
  @keyframes ac {{ to {{ background: var(--marka); }} }}
  @keyframes kay {{ to {{ transform: translateX(calc(var(--g) * 20 / 390)); }} }}
  .anahtar {{ position: absolute; width: calc(var(--g) * 54 / 390); height: calc(var(--g) * 32 / 390); border-radius: 999px; background: var(--gri-300); transform: translate(-50%, -50%); animation: ac .2s ease-out {tik + .1:.2f}s both; }}
  .anahtar i {{ position: absolute; left: calc(var(--g) * 4 / 390); top: calc(var(--g) * 4 / 390); width: calc(var(--g) * 24 / 390); height: calc(var(--g) * 24 / 390); border-radius: 50%; background: var(--gri-50); animation: kay .2s ease-out {tik + .1:.2f}s both; }}
  .ortu {{ position: absolute; background: var(--zemin-yukseltilmis); transform: translate(-50%, -50%); width: calc(var(--g) * 64 / 390); height: calc(var(--g) * 40 / 390); }}
  .onaylandi {{ position: absolute; display: inline-flex; align-items: center; gap: calc(var(--g) * 6 / 390); padding: calc(var(--g) * 6 / 390) calc(var(--g) * 14 / 390); border-radius: 999px; background: var(--zemin-marka-yumusak); color: var(--metin-marka); font-size: calc(var(--g) * 15 / 390); font-weight: 700; white-space: nowrap; }}
  .sms {{ position: absolute; left: 90px; right: 90px; top: 1430px; z-index: 3; }}
  .sms small {{ display: block; font-size: 26px; font-weight: 700; letter-spacing: .06em; text-transform: uppercase; color: var(--metin-ikincil); margin-bottom: 8px; }}
  .sms p {{ padding: 24px 32px 26px; border-radius: 34px 34px 34px 10px; background: var(--zemin-yukseltilmis); border: 3px solid var(--cizgi); font-size: 34px; line-height: 46px; font-weight: 600; box-shadow: 0 20px 44px rgb(0 0 0 / .12); }}
{kapanis_css.replace('11.95s', f'{s4:.2f}s')}</style>
</head>
<body>

<header class="ust">
  <span class="ust-etiket">Onaylı randevu</span>
  <img src="../../../../packages/design-tokens/assets/logos/omvila-logo-yatay.svg" alt="OMVILA">
</header>

<!-- 1 · dert: online talepler kendiliğinden düşer -->
<section class="sahne s1">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s1:.2f}s">Online randevu</span>
    <span class="anim vurgu" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['s1b']:.2f}s">kontrolden çıkar mı?</span>
  </h1>
'''
talepler = [('Yeni online randevu', 'Pınar Yalçın', 'Cilt bakımı · 16:00', 120, 720, '-3deg', .9),
            ('Yeni online randevu', 'Derya Şahin', 'Saç kesimi · 11:00', 330, 950, '2deg', 1.6),
            ('Yeni online randevu', 'Ece Koç', 'Boya · 14:30', 160, 1180, '-2deg', 2.3)]
for ust, ad, alt, x, y, r, t in talepler:
    html += (f'  <div class="talep" style="left:{x}px; top:{y}px; --r:{r}; animation: kart .45s cubic-bezier(.2,.8,.2,1) {s1 + t:.2f}s both">'
             f'<small>{ust}</small><b>{ad}</b><span>{alt}</span></div>\n')
html += f'''</section>

<!-- 2 · çözüm: anahtar açılır -->
<section class="sahne s2">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s2:.2f}s">Her randevu</span>
    <span class="anim marka" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['s2b']:.2f}s">sizin onayınızla.</span>
  </h1>
</section>

<!-- 3 · an: tek dokunuşla onay, müşteriye haber -->
<section class="sahne s3">
  <h1 class="baslik">
    <span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s3:.2f}s">Tek dokunuşla</span>
    <span class="anim marka" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['s3b']:.2f}s">haber gider.</span>
  </h1>
  <div class="sms anim" style="animation-name:yuksel; animation-duration:.5s; animation-delay:{onayla + .7:.2f}s"><small>Mesaj · Pınar Yalçın'a</small><p>Kuaför Defne talebinizi onayladı: 16:00, Cilt bakımı. Görüşmek üzere.</p></div>
</section>

<div class="tel" style="--g:{G}px; left:{(1080 - G - 28) // 2}px; top:650px">
  <div class="ekran">
    <div class="katman">{durum}<div class="uygulama"><img src="gorseller/isletme-onay-kurallar@3x.png" alt="">
      <i class="ortu" style="left:calc(var(--g) * 320 / 390); top:calc(var(--g) * 173 / 390)"></i>
      <i class="anahtar" style="left:calc(var(--g) * 320 / 390); top:calc(var(--g) * 173 / 390)"><i></i></i>
    </div></div>
    <div class="katman anim" style="animation-name:belir; animation-duration:.35s; animation-delay:{s3 - .1:.2f}s">{durum}<div class="uygulama"><img src="gorseller/isletme-onay-bildirimler@3x.png" alt="">
      <i class="anim" style="position:absolute; left:calc(var(--g) * 58 / 390); top:calc(var(--g) * 288 / 390); width:calc(var(--g) * 215 / 390); height:calc(var(--g) * 42 / 390); background:var(--zemin-yukseltilmis); animation-name:belir; animation-duration:.15s; animation-delay:{onayla + .2:.2f}s"></i>
      <span class="onaylandi anim" style="left:calc(var(--g) * 66 / 390); top:calc(var(--g) * 292 / 390); animation-name:pop; animation-duration:.4s; animation-delay:{onayla + .25:.2f}s">✓ Onaylandı</span>
    </div></div>
  </div>
  <div class="halka anim" style="{pt(320, 173)}; animation-name:dokun; animation-duration:.7s; animation-delay:{tik:.2f}s; animation-timing-function:ease-out"></div>
  <div class="halka anim" style="{pt(110, 308)}; animation-name:dokun; animation-duration:.7s; animation-delay:{onayla:.2f}s; animation-timing-function:ease-out"></div>
</div>

<!-- 4 · kapanış -->
<section class="sahne s4">
  <img class="anim" src="../../../../packages/design-tokens/assets/logos/omvila-logo-yatay-ters.svg" alt="OMVILA" style="height:96px; align-self:flex-start; margin-bottom:110px; animation-name:belir; animation-duration:.5s; animation-delay:{s4 + .25:.2f}s">
  <p class="buyuk anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s4 + .35:.2f}s">Son söz<br>sizde.</p>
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
