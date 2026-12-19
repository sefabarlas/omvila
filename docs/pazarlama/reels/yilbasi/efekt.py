#!/usr/bin/env python3
"""yilbasi/video.html'in sesi; efekt.wav yazar. Seslendirme yok:

0–3 sn: saniyede bir saat tiki (her biri biraz daha güçlü), altta yükselen gerilim ve alçak akor.
3,0 sn: gece yarısı. Kâğıt yırtılır, tok vuruş ve aydınlık akor (Re majör), ışıltılarda çın sesleri.
4,6 sn–: dilek satırlarında yumuşak tikler; 6,4 sn'de imza zili ve şerit.

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/yilbasi/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs yilbasi 9
"""
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, akor, bas, nefes, pop, tik, yukselen, zil  # noqa: E402

SURE = 9.0
k = Karisim(SURE)
rnd = random.Random(2027)

# Son saniyeler
for i, t in enumerate((0.0, 1.0, 2.0)):
    k.ekle(t, tik(2200, 0.03), 0.3 + 0.12 * i)
    k.ekle(t + 0.5, tik(1700, 0.02), 0.14 + 0.05 * i)
k.ekle(0.0, akor([110.0, 146.83, 164.81], 3.1, 0.8, 0.15), 0.22)       # bekleyiş
k.ekle(1.4, yukselen(1.6), 0.35)

# Gece yarısı
k.ekle(3.0, pop(150, 55, 0.5, 0.14), 0.8)
k.ekle(3.0, bas(73.42, 0.9), 0.5)
k.ekle(3.05, nefes(0.35, 3200, 1400, 2.6), 0.4)                       # kâğıt yırtılır
for i in range(7):
    k.ekle(3.05 + i * 0.035 + rnd.uniform(0, 0.015), tik(rnd.uniform(2500, 4200), 0.01), 0.14)
k.ekle(3.1, nefes(0.7, 2400, 600, 2.8), 0.25)                         # yaprak uçar
k.ekle(3.0, akor([146.83, 185.0, 220.0, 293.66, 369.99], 3.2, 0.08, 1.2), 0.55)
notalar = [1174.7, 1318.5, 1480.0, 1568.0, 1760.0, 1975.5, 2349.3]
for i in range(9):                                                     # ışıltılar
    f = rnd.choice(notalar)
    k.ekle(3.45 + i * 0.09 + rnd.uniform(0, 0.04), zil([(f, 0.0)], 0.5, 0.12), 0.08)

# Dilek ve imza
for t in (4.6, 5.0, 5.4):
    k.ekle(t, tik(2600, 0.025), 0.22)
k.ekle(6.4, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)
k.ekle(6.3, akor([146.83, 220.0, 293.66, 369.99], 2.6, 0.4, 1.0), 0.3)
for i in range(5):
    k.ekle(6.7 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.22)

k.yaz(Path(__file__).with_name('efekt.wav'))
