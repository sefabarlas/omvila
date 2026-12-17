#!/usr/bin/env python3
"""prim/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/prim/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs prim 13
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(13)
k.ekle(0.50, nefes(0.5, 700, 2000, 2.6), 0.3)           # kâğıt
for i in range(4):                                      # satırlar
    k.ekle(0.70 + i * 0.15, tik(1900 + i * 120, 0.02), 0.3)
k.ekle(2.60, pop(300, 170, 0.14, 0.04), 0.55)           # = ? ₺
k.ekle(3.20, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(3.30, nefes(0.9, 250, 1100, 3.6), 0.5)           # telefon girer
k.ekle(4.40, pop(420, 260, 0.14, 0.04), 0.45)           # Defne
k.ekle(4.80, pop(480, 300, 0.14, 0.04), 0.45)           # Mert
k.ekle(6.20, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.4)   # randevu bitince
k.ekle(7.25, nefes(0.7, 400, 1300, 3.2), 0.4)           # telefon sola
k.ekle(7.50, nefes(0.8, 250, 1100, 3.6), 0.45)          # personel telefonu
k.ekle(8.30, pop(420, 260, 0.14, 0.04), 0.45)           # Kasım primim
k.ekle(9.20, pop(520, 330, 0.14, 0.04), 0.4)            # çip
k.ekle(10.10, nefes(0.75, 250, 1100, 3.6), 0.55)         # perde
for i in range(5):                                      # şerit
    k.ekle(10.75 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(11.15, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # kapanış
k.yaz(Path(__file__).with_name('efekt.wav'))
