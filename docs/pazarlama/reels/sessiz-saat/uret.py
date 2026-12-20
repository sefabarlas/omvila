#!/usr/bin/env python3
"""sessiz-saat/video.html'i üretir; anlar zaman.json'dan (seslendirme 0,3 sn gecikmeli, zamanlar gecikme dahil).
Kullanım: python3 docs/pazarlama/reels/sessiz-saat/uret.py && python3 docs/pazarlama/reels/sessiz-saat/efekt.py
          && node docs/pazarlama/reels/ortak/kaydet.mjs sessiz-saat 16.9
"""
import json
from pathlib import Path

KLASOR = Path(__file__).resolve().parent
T = json.loads((KLASOR / 'zaman.json').read_text(encoding='utf-8'))
s1, s2, s3, s4 = T['s1'], T['s2'], T['s3'], T['s4']

ORTAK = '\n  * { box-sizing: border-box; margin: 0; padding: 0; }\n  html, body { width: 1080px; height: 1920px; overflow: hidden; }\n  body { font-family: var(--yazi-aile-sans); background: var(--zemin); color: var(--metin); position: relative; }\n  i, b { font-style: normal; }\n  .sahne { position: absolute; inset: 0; }\n  .ust { position: absolute; left: 90px; right: 90px; top: 340px; display: flex; justify-content: space-between; align-items: center; }\n  .ust-etiket { font-size: 30px; font-weight: 700; letter-spacing: .08em; text-transform: uppercase; color: var(--blok-vurgu); }\n  .ust img { height: 46px; display: block; }\n  .baslik { position: absolute; left: 90px; right: 90px; top: 408px; font-size: 92px; line-height: 100px; font-weight: 700; letter-spacing: -0.025em; }\n  .baslik span { display: block; }\n  .vurgu { color: var(--blok-vurgu); }\n  .marka { color: var(--marka); }\n\n  @keyframes yuksel { from { opacity: 0; transform: translateY(60px); } to { opacity: 1; transform: none; } }\n  @keyframes cik { from { opacity: 1; transform: none; } to { opacity: 0; transform: translateY(-80px); } }\n  @keyframes belir { from { opacity: 0; } to { opacity: 1; } }\n  @keyframes pop { 0% { opacity: 0; transform: scale(.6); } 70% { opacity: 1; transform: scale(1.06); } 100% { opacity: 1; transform: scale(1); } }\n  @keyframes bas { 0% { opacity: 0; transform: scale(1.8) rotate(-12deg); } 100% { opacity: 1; transform: scale(1) rotate(-12deg); } }\n  @keyframes ucus { to { opacity: 0; transform: translate(760px, 260px) rotate(38deg); } }\n  @keyframes telefonGir { from { opacity: 0; transform: translateY(700px) rotate(-10deg); } to { opacity: 1; transform: translateY(0) rotate(-2deg); } }\n  @keyframes solGir { from { opacity: 0; transform: translateY(600px) rotate(-14deg); } to { opacity: 1; transform: translateY(0) rotate(-5deg); } }\n  @keyframes sagGir { from { opacity: 0; transform: translateY(600px) rotate(14deg); } to { opacity: 1; transform: translateY(0) rotate(5deg); } }\n  @keyframes dokun { 0% { opacity: 0; transform: translate(-50%,-50%) scale(.4); } 30% { opacity: .9; transform: translate(-50%,-50%) scale(1); } 100% { opacity: 0; transform: translate(-50%,-50%) scale(2.4); } }\n  @keyframes perde { from { transform: translateY(100%); } to { transform: none; } }\n  @keyframes cizgi { from { transform: scaleX(0); } to { transform: scaleX(1); } }\n  .anim { animation-fill-mode: both; animation-timing-function: cubic-bezier(.2,.8,.2,1); }\n\n  .halka { position: absolute; width: 110px; height: 110px; border-radius: 50%; background: var(--marka); mix-blend-mode: multiply; }\n  .isaret { position: absolute; border: 5px solid var(--blok-vurgu); border-radius: 999px; transform-origin: center; }\n  .cip { position: absolute; display: inline-flex; align-items: center; gap: 14px; font-size: 38px; font-weight: 700; padding: 16px 32px; border-radius: 999px; background: var(--zemin-marka); color: var(--metin-ters); white-space: nowrap; z-index: 3; }\n  .cip svg { width: 36px; height: 36px; fill: none; stroke: currentColor; stroke-width: 3; stroke-linecap: round; stroke-linejoin: round; }\n  @keyframes sondur { from { opacity: 1; } to { opacity: 0; } }\n  .s4 { background: var(--zemin-marka); color: var(--metin-ters); animation: perde .6s cubic-bezier(.7,0,.2,1) 15.15s both; display: flex; flex-direction: column; justify-content: center; padding: 0 100px 200px; z-index: 5; }\n  .s4 .buyuk { font-size: 104px; line-height: 112px; font-weight: 700; letter-spacing: -0.025em; }\n  .s4 .adres { font-size: 48px; font-weight: 600; margin-top: 90px; color: var(--petrol-100); }\n  .s4 .adres strong { color: var(--metin-ters); font-weight: 700; }\n  .serit { display: flex; gap: 14px; margin-top: 60px; }\n  .serit span { width: 90px; height: 20px; border-radius: 999px; background: var(--petrol-800); transform-origin: left; }\n  .serit .on { background: var(--petrol-300); }\n  .serit .vu { background: var(--vurgu); }\n'

def bildirim(baslik, metin, saat, ek=''):
    return f'<div class="bil anim" {ek}><div class="bil-ust"><i></i><b>{baslik}</b><span>{saat}</span></div><p>{metin}</p></div>'

html = f"""<!DOCTYPE html>
<html lang="tr">
<head>
<meta charset="utf-8">
<title>Reels · Sessiz saat</title>
<!-- uret.py ile üretilir; elle değiştirmeyin. 1080×1920; seslendirme ses.mp3 (0,3 sn gecikmeli), altında efekt.py'nin
     efektleri. Açılış sonrası ürün videosu (plan § 5, 5 Mart 2027): randevu 09:00, iki saat önceki hatırlatma 07:00'ye
     düşer; sessiz saatte (22:00–08:00, şube yerel; QuietHoursLocal) gönderilmez, 08:00'e kayar (ReminderPlanner).
     Hatırlatmalar kartı salon paneli AyarlarBildirim'deki kartın HTML çizimidir (açıklama satırı yok: WhatsApp ve
     uygulama anar). Kilit ekranı çizimdir; kanal ve gönderen adı yok. Doğrulama kodu ve kapora mesajı kaydırılmaz
     (bildirimler.md); kod rakamları ve tutar gösterilmez. İşletme push'u anılmaz (K4). Güvenli alan: üst ~220, alt ~380 px. -->
<meta name="kapak" content="{T['kapak_an']}">
<meta name="ses-gecikme" content="300">
<link rel="stylesheet" href="../../../../packages/design-tokens/dist/fonts.css">
<link rel="stylesheet" href="../../../../packages/design-tokens/dist/marka.css">
<style>
{ORTAK.replace('15.15s', f'{s4:.2f}s')}
  .b1 {{ animation: cik .45s cubic-bezier(.5,0,.8,.3) {s2 - .35:.2f}s both; }}
  .b2 {{ animation: cik .45s cubic-bezier(.5,0,.8,.3) {s3 - .35:.2f}s both; }}
  .kilit {{ position: absolute; left: 140px; top: 690px; width: 800px; height: 830px; border-radius: 64px; background: var(--zemin-marka); color: var(--metin-ters); overflow: hidden; box-shadow: 0 40px 90px rgb(0 0 0 / .18); animation: yuksel .7s cubic-bezier(.2,.8,.2,1) {s1:.2f}s both; }}
  .kilit .gun {{ position: absolute; left: 0; right: 0; top: 70px; text-align: center; font-size: 38px; font-weight: 600; color: var(--petrol-100); }}
  .kilit .saatler {{ position: absolute; left: 0; right: 0; top: 120px; height: 200px; }}
  .kilit .saatler b {{ position: absolute; left: 0; right: 0; text-align: center; font-size: 190px; line-height: 200px; font-weight: 700; letter-spacing: -0.03em; font-variant-numeric: tabular-nums; }}
  .ay {{ position: absolute; right: 70px; top: 64px; width: 54px; height: 54px; border-radius: 50%; box-shadow: -14px 8px 0 0 var(--petrol-100); transform: rotate(-20deg); }}
  .bil {{ position: absolute; left: 50px; right: 50px; padding: 28px 34px; border-radius: 36px; background: var(--zemin-yukseltilmis); color: var(--metin); }}
  .bil-ust {{ display: flex; align-items: center; gap: 16px; font-size: 30px; color: var(--metin-ikincil); }}
  .bil-ust i {{ width: 40px; height: 40px; border-radius: 12px; background: var(--marka); }}
  .bil-ust b {{ flex: 1; font-weight: 700; color: var(--metin); }}
  .bil-ust span {{ font-variant-numeric: tabular-nums; font-weight: 600; }}
  .bil p {{ margin-top: 14px; font-size: 38px; line-height: 50px; font-weight: 600; }}
  .ertele {{ position: absolute; left: 50px; right: 50px; top: 420px; height: 200px; border-radius: 36px; border: 4px dashed var(--petrol-300); display: grid; place-items: center; font-size: 40px; font-weight: 700; color: var(--petrol-100); }}
  .ayar {{ position: absolute; left: 90px; right: 90px; top: 760px; padding: 44px 48px; border-radius: 40px; background: var(--zemin-yukseltilmis); box-shadow: 0 30px 80px rgb(0 0 0 / .14); z-index: 2; }}
  .ayar h3 {{ font-size: 44px; font-weight: 700; padding-bottom: 24px; border-bottom: 2px solid var(--cizgi); }}
  .ayar .satir {{ margin-top: 30px; font-size: 38px; font-weight: 700; }}
  .ayar .cipler {{ display: flex; gap: 18px; margin-top: 26px; flex-wrap: wrap; }}
  .ayar .cip {{ position: static; padding: 16px 30px; border-radius: 999px; background: var(--zemin-marka-yumusak); color: var(--marka); font-size: 36px; font-weight: 700; }}
  .ayar .cip.ekle {{ background: var(--zemin-yukseltilmis); color: var(--metin); border: 2px solid var(--cizgi); }}
  .ayar .cip.vurgulu {{ box-shadow: 0 0 0 5px var(--blok-vurgu); }}
  .etiket {{ display: inline-block; margin-left: 14px; padding: 6px 18px; border-radius: 999px; background: var(--blok-vurgu); color: var(--metin-ters); font-size: 26px; font-weight: 800; letter-spacing: .04em; }}
</style>
</head>
<body>
<header class="ust">
  <span class="ust-etiket">Sessiz saat</span>
  <img src="../../../../packages/design-tokens/assets/logos/omvila-logo-yatay.svg" alt="OMVILA">
</header>

<h1 class="baslik b1"><span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s1:.2f}s">Randevu 09:00,</span><span class="anim vurgu" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['yedi'] - .3:.2f}s">hatırlatma 07:00?</span></h1>
<h1 class="baslik b2"><span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s2:.2f}s">Zamanları siz seçin,</span><span class="anim marka" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['gece']:.2f}s">erken olan 08:00'e.</span></h1>
<h1 class="baslik"><span class="anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{s3:.2f}s">Kod ve kapora</span><span class="anim marka" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['hemen'] - .2:.2f}s">beklemez.</span></h1>

<div class="kilit">
  <i class="ay"></i>
  <div class="gun">Cuma</div>
  <div class="saatler">
    <b class="anim" style="animation: sondur .25s ease-in {T['sekiz']:.2f}s forwards">07:00</b>
    <b class="anim" style="animation: yuksel .5s cubic-bezier(.2,.8,.2,1) {T['sekiz']:.2f}s both, sondur .25s ease-in {s3 - .1:.2f}s forwards">08:00</b>
    <b class="anim" style="animation: yuksel .5s cubic-bezier(.2,.8,.2,1) {s3:.2f}s both">22:40</b>
  </div>
  <div class="ertele anim" style="animation: belir .3s ease-out {T['yedi'] + .2:.2f}s both, sondur .3s ease-in {T['sekiz'] - .1:.2f}s forwards">Sessiz saat · gönderilmedi</div>
  {bildirim('Hatırlatma', "Bugün 09:00'da Kuaför Alya'da randevunuz var.", '08:00', f'style="top:420px; animation: yuksel .5s cubic-bezier(.2,.8,.2,1) {T["sekiz"] + .1:.2f}s both, sondur .3s ease-in {s3 - .1:.2f}s forwards"')}
  {bildirim('Doğrulama kodu', 'Kodunuz geldi. Kimseyle paylaşmayın.', '22:40', f'style="top:400px; animation: yuksel .5s cubic-bezier(.2,.8,.2,1) {s3 + .5:.2f}s both"')}
  {bildirim('Kapora', 'Havale bilgileri ve açıklama kodu.', '22:41', f'style="top:610px; animation: yuksel .5s cubic-bezier(.2,.8,.2,1) {s3 + 1.1:.2f}s both"')}
</div>

<div class="ayar anim" style="animation: yuksel .55s cubic-bezier(.2,.8,.2,1) {s2:.2f}s both, sondur .35s ease-in {T['gece'] + .5:.2f}s forwards">
  <h3>Hatırlatmalar</h3>
  <div class="satir">Randevu hatırlatma zamanları</div>
  <div class="cipler"><span class="cip">1 gün önce</span><span class="cip vurgulu anim" style="animation: pop .5s ease-out {s2 + 1.0:.2f}s both">2 saat önce</span><span class="cip ekle">+ Ekle</span></div>
</div>

<section class="sahne s4">
  <img class="anim" src="../../../../packages/design-tokens/assets/logos/omvila-logo-yatay-ters.svg" alt="OMVILA" style="height:96px; align-self:flex-start; margin-bottom:110px; animation-name:belir; animation-duration:.5s; animation-delay:{T['omvila']:.2f}s">
  <p class="buyuk anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['omvila'] + .1:.2f}s">Gece sessiz,<br>sabah hatırlatma.</p>
  <div class="serit">
""" + ''.join(f"""    <span class="{c} anim" style="animation-name:cizgi; animation-duration:.4s; animation-delay:{T['omvila'] + .35 + i * .08:.2f}s"></span>\n""" for i, c in enumerate(['on', '', 'on', 'vu', 'on'])) + f"""  </div>
  <p class="adres anim" style="animation-name:yuksel; animation-duration:.6s; animation-delay:{T['omvila'] + .7:.2f}s"><strong>14 gün ücretsiz</strong> · omvila.com.tr</p>
</section>
</body>
</html>
"""
(KLASOR / 'video.html').write_text(html, encoding='utf-8')
print(KLASOR / 'video.html')
