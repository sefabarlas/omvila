#!/usr/bin/env python3
"""hatirlatma/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/hatirlatma/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs hatirlatma 14.5
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(14.5)
k.ekle(0.50, nefes(0.4, 700, 2000, 2.6), 0.3)           # kart gelir
k.ekle(1.30, pop(200, 90, 0.22, 0.07), 0.8)             # Gelmedi
k.ekle(2.40, nefes(0.5, 1600, 400, 2.4), 0.25)          # boş kaldı
k.ekle(3.20, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(3.60, nefes(0.5, 600, 1800, 2.6), 0.3)           # mesajlar gelir
for t in (4.5, 5.6):                                    # SMS geldi: iki kısa nota
    k.ekle(t, zil([(1567.98, 0.0), (2093.0, 0.07)], 0.5, 0.12), 0.35)
k.ekle(4.70, pop(520, 330, 0.16, 0.045), 0.4)           # 1 gün önce
k.ekle(5.80, pop(560, 360, 0.16, 0.045), 0.4)           # 2 saat önce
k.ekle(8.90, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(9.40, nefes(0.5, 600, 1800, 2.6), 0.3)           # kilit ekranı
k.ekle(10.10, zil([(1318.5, 0.0), (1760.0, 0.08)], 0.7, 0.18), 0.4)  # bildirim
k.ekle(11.15, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.4)  # Geldi: Mi6 → Si6
k.ekle(11.70, nefes(0.75, 250, 1100, 3.6), 0.55)        # perde
for i in range(5):                                      # şerit
    k.ekle(12.6 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(13.05, zil([(987.8, 0.0), (1318.5, 0.11)], 1.3, 0.5), 0.3)  # Yakında: Si5 → Mi6
k.yaz(Path(__file__).with_name('efekt.wav'))
