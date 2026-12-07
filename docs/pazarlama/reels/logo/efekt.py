#!/usr/bin/env python3
"""logo/video.html'in ses efektleri; efekt.wav yazar.

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/logo/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs logo 9
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(9.0)
k.ekle(0.20, pop(210, 95, 0.22, 0.07), 0.9)            # gövde
k.ekle(0.75, nefes(0.42, 900, 3200, 3.2), 0.5)          # mercan başlık dolar
k.ekle(1.25, pop(420, 240, 0.18, 0.05), 0.7)            # kadran
k.ekle(1.75, nefes(0.6, 600, 1800, 3.0), 0.45)          # dolu çeyrek süpürür
k.ekle(2.35, nefes(0.45, 1500, 4200, 2.4), 0.35)        # ibreler çizer
k.ekle(2.85, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.42)  # onay noktası: Mi6 → Si6
k.ekle(3.65, nefes(0.9, 250, 1100, 3.6), 0.55)          # amblem yerine kayar
for i in range(6):                                      # harfler
    k.ekle(4.15 + i * 0.07 + 0.05, tik(2600 + i * 120), 0.35)
k.ekle(4.80, pop(520, 330, 0.16, 0.045), 0.5)           # slogan
for i in range(5):                                      # şerit
    k.ekle(5.40 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(6.00, zil([(987.8, 0.0), (1318.5, 0.11)], 1.6, 0.5), 0.3)  # Yakında: Si5 → Mi6
k.yaz(Path(__file__).with_name('efekt.wav'))
