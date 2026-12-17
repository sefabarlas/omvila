#!/usr/bin/env python3
"""gecis/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/gecis/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs gecis 13.3
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(13.3)
k.ekle(0.50, nefes(0.5, 700, 2000, 2.6), 0.3)           # dosya
for i in range(5):                                      # satırlar
    k.ekle(0.80 + i * 0.12, tik(1900 + i * 120, 0.02), 0.3)
k.ekle(2.15, pop(520, 330, 0.14, 0.04), 0.4)            # gözünüz korkmasın
k.ekle(3.30, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(3.35, nefes(0.9, 250, 1100, 3.6), 0.5)           # dizüstü girer
k.ekle(4.60, pop(300, 170, 0.16, 0.05), 0.55)           # içe aktar diyaloğu
k.ekle(5.00, pop(420, 260, 0.14, 0.04), 0.45)           # eklenecek
k.ekle(6.40, pop(480, 300, 0.14, 0.04), 0.45)           # birleşecek
k.ekle(6.90, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.4)   # aynı numara, tek kart
k.ekle(7.30, tik(3200, 0.02), 0.5)                      # içe aktar
k.ekle(7.33, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(7.65, nefes(0.4, 1800, 600, 2.8), 0.35)          # diyalog kapanır
k.ekle(8.90, pop(420, 260, 0.14, 0.04), 0.45)          # dışa aktar
k.ekle(9.70, pop(520, 330, 0.14, 0.04), 0.4)           # çip
k.ekle(10.55, nefes(0.75, 250, 1100, 3.6), 0.55)        # perde
for i in range(5):                                      # şerit
    k.ekle(11.20 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(11.60, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # kapanış
k.yaz(Path(__file__).with_name('efekt.wav'))
