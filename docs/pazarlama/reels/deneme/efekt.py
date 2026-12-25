#!/usr/bin/env python3
"""deneme/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/deneme/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs deneme 11.5
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(11.5)
k.ekle(0.50, nefes(0.5, 700, 2000, 2.6), 0.3)           # kart çizimi
k.ekle(1.95, nefes(0.35, 2600, 900, 2.2), 0.45)         # üstü çizilir
k.ekle(2.20, pop(420, 260, 0.16, 0.05), 0.5)            # Gerek yok
k.ekle(2.75, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(2.80, nefes(0.9, 250, 1100, 3.6), 0.5)           # telefon girer
k.ekle(3.90, tik(3200, 0.02), 0.5)                      # telefon alanı
k.ekle(3.93, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(4.85, pop(320, 180, 0.12, 0.03), 0.45)           # kart gerekmez satırı
k.ekle(5.10, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.4)   # 30 gün
k.ekle(5.55, pop(420, 260, 0.16, 0.05), 0.4)            # Kart gerekmez
k.ekle(6.05, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(6.45, nefes(0.6, 300, 1300, 3.0), 0.45)          # hediye gelir
k.ekle(6.90, zil([(1318.5, 0.0), (1760.0, 0.1), (2637.0, 0.2)], 1.4, 0.4), 0.35)  # 400
k.ekle(8.40, nefes(0.75, 250, 1100, 3.6), 0.55)        # perde
for i in range(5):                                      # şerit
    k.ekle(9.7 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(10.10, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # kapanış
k.yaz(Path(__file__).with_name('efekt.wav'))
