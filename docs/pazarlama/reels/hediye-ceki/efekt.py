#!/usr/bin/env python3
"""hediye-ceki/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/hediye-ceki/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs hediye-ceki 13
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(13)
k.ekle(0.60, nefes(0.6, 600, 1800, 2.6), 0.35)          # çek gelir
k.ekle(2.90, pop(420, 260, 0.16, 0.05), 0.5)            # Salonunuzdan bir çek
k.ekle(3.75, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
for an in (4.20, 4.70):                                 # parçalar
    k.ekle(an, nefes(0.4, 500, 1500, 2.4), 0.25)
k.ekle(5.85, tik(3200, 0.02), 0.5)                      # çeki oluştur
k.ekle(5.88, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(6.20, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.35)  # kod
k.ekle(6.85, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
for an in (7.30, 7.60, 7.90):                           # parçalar
    k.ekle(an, nefes(0.4, 500, 1500, 2.4), 0.25)
k.ekle(9.00, tik(3200, 0.02), 0.5)                      # çekle öde
k.ekle(9.03, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(9.40, pop(420, 260, 0.16, 0.05), 0.5)            # Randevu tamamlandı
k.ekle(9.90, nefes(0.75, 250, 1100, 3.6), 0.55)        # perde
for i in range(5):                                      # şerit
    k.ekle(10.8 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(11.22, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # Yakında: Si5 → Mi6
k.yaz(Path(__file__).with_name('efekt.wav'))
