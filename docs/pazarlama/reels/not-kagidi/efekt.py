#!/usr/bin/env python3
"""not-kagidi/video.html'in sesi; efekt.wav yazar. Seslendirme yok, ses üç katmandır:

1. Ortam: salon açık; alçak salon uğultusu, uzakta makas.
2. Olay sesleri: 0,3–1,9 sn'de beş not aynaya yapışır (pop ve kalem); 3,6 sn'de alttaki not kopar, süzülerek düşer;
   6,0 ve 6,45 sn'de Seda'nın iki notuna soru işareti düşer.
3. Ritim: başta hafif tik; "Biri düştü."de asılı akor, "Seda pazartesi mi, salı mı?"da tok vuruş, soruda asılı
   akor, imzada çözülen akor.

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/not-kagidi/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs not-kagidi 12.5
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, akor, bas, kalem, makas, nefes, pop, tik, zil, zilcik  # noqa: E402

SURE = 12.5
k = Karisim(SURE)

# 1 · Ortam: açık salon
k.ekle(0.0, nefes(10.4, 220, 420, 0.8), 0.06)
for t in (2.4, 5.1, 7.4):
    k.ekle(t, makas(), 0.07)

# 2 · Olaylar
for i, t in enumerate((0.3, 0.7, 1.1, 1.5, 1.9)):                     # notlar yapışır
    k.ekle(t, pop(340 + 40 * i, 220, 0.09, 0.02), 0.32)
    k.ekle(t + 0.02, kalem(0.12), 0.12)
k.ekle(3.6, pop(900, 700, 0.06, 0.02), 0.22)                          # not kopar
k.ekle(3.7, nefes(0.9, 1600, 350, 2.2), 0.22)                         # süzülür
k.ekle(4.55, pop(180, 120, 0.12, 0.05), 0.25)                         # yere değer
k.ekle(6.0, kalem(0.35), 0.35)                                        # Seda pzt?
k.ekle(6.45, kalem(0.35), 0.35)                                       # Seda salı

# 3 · Ritim ve akorlar
for j in range(8):                                                    # 0–3,6 sn
    k.ekle(j * 0.45, tik(2400 if j % 2 == 0 else 1900, 0.02), 0.13)
    k.ekle(j * 0.45, bas(110.0, 0.35), 0.15 + 0.015 * j)
for j in range(14):
    k.ekle(j * 0.225 + 0.1, zilcik(), 0.035 + 0.004 * j)

k.ekle(3.4, nefes(0.4, 2200, 700, 2.8), 0.2)                          # "Biri düştü."
k.ekle(3.6, akor([130.81, 164.81, 196.0, 246.94], 2.0, 0.3, 0.6), 0.32)
for t in (3.6, 4.0):
    k.ekle(t, tik(2300, 0.025), 0.22)

k.ekle(5.8, nefes(0.4, 2200, 700, 2.8), 0.22)                         # "Seda pazartesi mi, salı mı?"
k.ekle(6.0, pop(150, 55, 0.5, 0.14), 0.8)
k.ekle(6.0, bas(55.0, 0.8), 0.45)
k.ekle(6.1, akor([110.0, 130.81, 164.81], 2.3, 0.5, 0.5), 0.3)
for t in (6.0, 6.45):
    k.ekle(t, tik(2300, 0.025), 0.22)

k.ekle(8.4, nefes(0.4, 2200, 700, 2.8), 0.22)                         # soru
k.ekle(8.65, akor([146.83, 196.0, 220.0, 293.66], 1.9, 0.5, 0.25), 0.48)

# İmza
k.ekle(10.6, nefes(0.75, 250, 1100, 3.6), 0.5)
k.ekle(10.75, akor([146.83, 185.0, 220.0, 293.66, 369.99], 1.7, 0.25, 0.9), 0.55)
k.ekle(10.95, zil([(987.8, 0.0), (1318.5, 0.11)], 1.3, 0.45), 0.3)
for i in range(5):
    k.ekle(11.2 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.22)

k.yaz(Path(__file__).with_name('efekt.wav'))
