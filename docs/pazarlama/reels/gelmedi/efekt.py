#!/usr/bin/env python3
"""gelmedi/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/gelmedi/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs gelmedi 14.9
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(14.9)
k.ekle(0.50, pop(260, 140, 0.18, 0.05), 0.6)            # saat
for i in range(13):                                     # ibre tıkırtısı
    k.ekle(0.90 + i * 0.1, tik(1800, 0.015), 0.18)
k.ekle(2.30, pop(300, 170, 0.14, 0.04), 0.5)            # 11:45
k.ekle(2.95, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(3.00, nefes(0.9, 250, 1100, 3.6), 0.5)           # telefon girer
k.ekle(4.80, pop(420, 260, 0.14, 0.04), 0.45)           # Gelmedi rozeti
k.ekle(5.30, pop(520, 330, 0.14, 0.04), 0.4)            # çip
k.ekle(6.40, tik(3200, 0.02), 0.5)                      # …
k.ekle(6.43, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(6.70, nefes(0.45, 300, 1200, 3.0), 0.35)         # panel
k.ekle(7.20, tik(3200, 0.02), 0.5)                      # geri al
k.ekle(7.23, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(7.55, nefes(0.35, 1200, 400, 2.8), 0.3)          # panel iner
k.ekle(7.60, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.4)   # Geldi oldu
k.ekle(8.25, nefes(0.4, 600, 1600, 2.8), 0.3)           # kart
k.ekle(8.90, pop(420, 260, 0.14, 0.04), 0.45)           # 2 kez gelmedi
k.ekle(9.30, pop(480, 300, 0.14, 0.04), 0.45)           # GELMEDİ 2
k.ekle(10.60, zil([(1318.5, 0.0), (1760.0, 0.1), (2637.0, 0.2)], 1.4, 0.4), 0.35)  # kapora
k.ekle(11.90, nefes(0.75, 250, 1100, 3.6), 0.55)        # perde
for i in range(5):                                      # şerit
    k.ekle(12.55 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(12.90, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # kapanış
k.yaz(Path(__file__).with_name('efekt.wav'))
