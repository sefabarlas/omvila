#!/usr/bin/env python3
"""kimin-icin/video.html'in ses efektleri; efekt.wav yazar.

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/kimin-icin/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs kimin-icin 10.5
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(10.5)
for i in range(5):                                      # tür değişir, kart düşer
    t = 0.3 + i
    k.ekle(t, nefes(0.32, 1200, 3600, 2.6), 0.32)
    k.ekle(t + 0.24, pop(360 + i * 30, 220 + i * 20, 0.16, 0.045), 0.6)
k.ekle(5.15, nefes(0.45, 2200, 700, 2.8), 0.35)         # başlık kalkar
k.ekle(5.50, pop(300, 160, 0.2, 0.06), 0.75)            # Randevuyla çalışan
k.ekle(6.00, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.38)  # her işletme için: Mi6 → Si6
k.ekle(7.55, nefes(0.75, 250, 1100, 3.6), 0.55)         # perde
for i in range(5):                                      # şerit
    k.ekle(8.60 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(9.00, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # Yakında: Si5 → Mi6
k.yaz(Path(__file__).with_name('efekt.wav'))
