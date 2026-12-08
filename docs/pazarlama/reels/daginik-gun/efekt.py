#!/usr/bin/env python3
"""daginik-gun/video.html'in ses efektleri; efekt.wav yazar.

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/daginik-gun/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs daginik-gun 11
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(11.0)
k.ekle(0.30, pop(300, 170, 0.18, 0.05), 0.5)            # Randevular
k.ekle(0.90, pop(260, 150, 0.18, 0.05), 0.5)            # her yerde
for i, t in enumerate((0.6, 1.2, 1.8, 2.4, 3.0)):       # öğeler savrulur, gittikçe sıklaşan gerilim
    k.ekle(t, nefes(0.3, 1800 - i * 120, 600, 2.6), 0.3)
    k.ekle(t + 0.28, pop(240 - i * 12, 120, 0.14, 0.04), 0.55)
k.ekle(3.45, pop(180, 90, 0.22, 0.07), 0.8)             # aynı saate iki kişi
for i in range(6):                                      # titreme
    k.ekle(3.75 + i * 0.05, tik(900 + (i % 2) * 140, 0.03), 0.3)
k.ekle(4.15, nefes(0.6, 3200, 500, 3.2), 0.5)           # hepsi ortaya toplanır
k.ekle(4.62, pop(420, 260, 0.18, 0.05), 0.7)            # takvim açılır
for i in range(4):                                      # satırlar
    k.ekle(5.0 + i * 0.25 + 0.05, tik(2200 + i * 160), 0.35)
k.ekle(6.50, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.4)  # çakışma engeli: Mi6 → Si6
k.ekle(7.85, nefes(0.75, 250, 1100, 3.6), 0.55)         # perde
for i in range(5):                                      # şerit
    k.ekle(8.90 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(9.30, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # Yakında: Si5 → Mi6
k.yaz(Path(__file__).with_name('efekt.wav'))
