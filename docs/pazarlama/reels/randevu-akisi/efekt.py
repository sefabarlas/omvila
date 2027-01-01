#!/usr/bin/env python3
"""randevu-akisi/video.html'in sesi; efekt.wav yazar. Konuşma yok: dokunuşlar, adım geçişleri, altta sakin akorlar.

Anlar video.html'deki dokun(), adim() ve gorun() değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/randevu-akisi/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs randevu-akisi 25
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, akor, bas, nefes, pop, tel, tik, titresim, zil  # noqa: E402

k = Karisim(25)

for an, sure, notalar, guc in (
    (0.0, 5.6, [146.8, 220.0, 277.2], 0.24),
    (5.3, 5.2, [123.5, 185.0, 293.7], 0.24),
    (10.2, 6.3, [98.0, 196.0, 246.9], 0.24),
    (16.2, 2.2, [146.8, 220.0, 293.7, 370.0], 0.30),
    (18.0, 5.0, [110.0, 220.0, 277.2, 329.6], 0.28),
    (22.7, 2.3, [146.8, 220.0, 293.7, 370.0], 0.34),
):
    k.ekle(an, akor(notalar, sure, 0.35, 0.9), guc)
dizi = [293.7, 370.0, 440.0, 370.0]
for i in range(42):
    k.ekle(0.5 + i * 0.5, tel(dizi[i % 4], 0.3), 0.13)
    if i % 2 == 0:
        k.ekle(0.5 + i * 0.5, bas(73.4 if i % 4 else 55.0, 0.4), 0.24)

for an in (3.3, 4.1, 5.1, 6.3, 7.1, 8.2, 9.1, 10.0, 12.7, 13.1, 16.0):   # dokunuşlar
    k.ekle(an, tik(3200, 0.02), 0.45)
    k.ekle(an + 0.02, pop(400, 240, 0.11, 0.03), 0.5)
for an in (1.7, 5.3, 7.3, 10.2, 12.05, 13.3, 15.1):                       # kaydırma ve adımlar
    k.ekle(an, nefes(0.4, 500, 1500, 2.8), 0.22)
for bas_an, kac, ara in ((10.8, 11, 0.05), (11.4, 10, 0.055), (13.9, 6, 0.1)):   # yazma
    for i in range(kac):
        k.ekle(bas_an + i * ara, tik(2400 + 150 * (i % 3), 0.015), 0.22)
k.ekle(16.35, zil([(1174.7, 0.0), (1760.0, 0.1)]), 0.32)                 # onaylandı
k.ekle(18.0, nefes(0.7, 400, 1800, 2.8), 0.4)                            # salonun telefonu
k.ekle(19.0, pop(380, 220, 0.14, 0.04), 0.6)                             # randevu takvimde
k.ekle(19.05, zil([(1174.7, 0.0), (1480.0, 0.09), (1760.0, 0.18)]), 0.3)
k.ekle(21.1, titresim(0.3), 0.2)                                         # hatırlatma
k.ekle(21.15, pop(620, 420, 0.1, 0.03), 0.5)
k.ekle(22.65, nefes(0.75, 250, 1100, 3.6), 0.45)                         # kapanış
k.ekle(23.2, bas(73.4, 0.6), 0.5)
k.yaz(Path(__file__).with_name('efekt.wav'))
