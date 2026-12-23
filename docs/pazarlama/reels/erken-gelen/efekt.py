#!/usr/bin/env python3
"""erken-gelen/video.html'in sesi; efekt.wav yazar. Seslendirme yok, ses üç katmandır:

1. Ortam: öğle saati salon; alçak uğultu, uzakta fön ve makas.
2. Olay sesleri: 0,6 sn'de kapı zili, 1,1 sn'de söz balonu; 3,6 sn'de "Dolu" rozeti; 6,0–8,0 sn'de saat akar (tikler),
   6,3 / 6,95 / 7,6 sn'de çay bardağı tabağa konur; 8,0 sn'de randevu rozeti.
3. Ritim: başta hafif tik; "Koltuk dolu"da asılı akor, "Kırk dakika, üç çay."da tok vuruş, soruda asılı akor,
   imzada çözülen akor.

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/erken-gelen/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs erken-gelen 12.5
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, akor, bas, kalem, makas, nefes, pop, tel, tik, zil, zilcik  # noqa: E402

SURE = 12.5
k = Karisim(SURE)

# 1 · Ortam: öğle saati salon
k.ekle(0.0, nefes(10.4, 200, 380, 0.8), 0.05)
k.ekle(2.2, nefes(3.0, 1200, 3200, 1.0), 0.04)                        # uzakta fön
k.ekle(4.6, makas(), 0.06)

# 2 · Olaylar
k.ekle(0.6, zil([(1318.5, 0.0), (1046.5, 0.16)], 1.0, 0.25), 0.22)     # kapı zili
k.ekle(1.1, pop(420, 560, 0.1, 0.03), 0.24)                           # söz balonu
k.ekle(3.6, pop(300, 220, 0.12, 0.05), 0.3)                           # Dolu
for t in (6.0, 6.6, 7.2, 7.8):                                        # saat akar
    k.ekle(t, tik(2600, 0.02), 0.3)
for t in (6.3, 6.95, 7.6):                                            # çay bardağı tabakta
    k.ekle(t + .05, tik(3200, 0.015), 0.32)
    k.ekle(t + .08, tik(4100, 0.01), 0.2)
k.ekle(8.0, pop(520, 700, 0.1, 0.03), 0.24)                           # randevu rozeti

# 3 · Ritim ve akorlar
for j in range(8):                                                    # 0–3,6 sn
    k.ekle(j * 0.45, tik(2400 if j % 2 == 0 else 1900, 0.02), 0.13)
    k.ekle(j * 0.45, bas(110.0, 0.35), 0.15 + 0.015 * j)
for j in range(14):
    k.ekle(j * 0.225 + 0.1, zilcik(), 0.035 + 0.004 * j)
k.ekle(1.35, tel(220.0, 0.3), 0.05)
k.ekle(2.25, tel(246.94, 0.3), 0.06)

k.ekle(3.4, nefes(0.4, 2200, 700, 2.8), 0.2)                          # "Koltuk dolu, fön daha bitmedi."
k.ekle(3.6, akor([130.81, 164.81, 196.0, 246.94], 2.0, 0.3, 0.6), 0.32)
for t in (3.6, 4.0):
    k.ekle(t, tik(2300, 0.025), 0.22)

k.ekle(5.8, nefes(0.4, 2200, 700, 2.8), 0.22)                         # "Kırk dakika, üç çay."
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
