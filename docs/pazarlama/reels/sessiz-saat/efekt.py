#!/usr/bin/env python3
"""sessiz-saat/video.html'in efektleri; efekt.wav yazar (seslendirmenin altında). Anlar zaman.json'dan; uret.py'deki
ofsetlerle aynı: "Sessiz saat" kutusu yedi+0,2, saat 08:00'e sekiz'de döner, bildirimler sekiz+0,1 ve s3+0,5 / s3+1,1.
Kullanım: python3 docs/pazarlama/reels/sessiz-saat/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs sessiz-saat 16.9
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, akor, bas, nefes, pop, tik, titresim, zil  # noqa: E402

T = json.loads(Path(__file__).with_name('zaman.json').read_text(encoding='utf-8'))
k = Karisim(16.9)

k.ekle(T['s1'], nefes(0.6, 600, 2200, 2.4), 0.3)                # kilit ekranı
k.ekle(T['yedi'] + .2, bas(98.0, 0.6), 0.2)                     # sessiz saat: gönderilmedi

k.ekle(T['s2'] - .1, nefes(0.45, 700, 1800, 2.4), 0.2)          # ayar kartı
k.ekle(T['s2'] + 1.0, pop(600, 800, 0.1, 0.03), 0.24)
k.ekle(T['sekiz'], tik(2600, 0.02), 0.36)                       # saat 08:00
k.ekle(T['sekiz'] + .1, zil([(1318.5, 0.0), (1760.0, 0.09)], 0.7, 0.2), 0.18)
k.ekle(T['sekiz'] + .15, titresim(0.35), 0.18)

k.ekle(T['s3'] - .1, nefes(0.45, 700, 1800, 2.4), 0.22)         # gece: kod ve kapora
for t in (T['s3'] + .5, T['s3'] + 1.1):
    k.ekle(t, zil([(1174.7, 0.0), (1568.0, 0.08)], 0.6, 0.2), 0.16)
    k.ekle(t + .05, titresim(0.3), 0.16)

k.ekle(T['s4'] - .1, nefes(0.75, 250, 1100, 3.6), 0.45)         # kapanış
k.ekle(T['s4'] + .1, akor([146.83, 185.0, 220.0, 293.66, 369.99], 2.4, 0.25, 1.2), 0.45)
for i in range(5):
    k.ekle(T['omvila'] + .35 + i * .08 + .04, tik(1500 + i * 90, 0.025), 0.2)

k.yaz(Path(__file__).with_name('efekt.wav'))
