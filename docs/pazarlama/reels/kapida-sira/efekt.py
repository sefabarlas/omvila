#!/usr/bin/env python3
"""kapida-sira/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/kapida-sira/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs kapida-sira 13.2
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(13.2)
k.ekle(0.45, nefes(0.5, 700, 2000, 2.6), 0.3)           # zemin
for i in range(3):                                      # bekleyenler
    k.ekle(0.60 + i * 0.1, pop(300 + i * 40, 180, 0.12, 0.035), 0.4)
k.ekle(1.60, pop(520, 300, 0.12, 0.035), 0.4)           # yeni gelen
k.ekle(2.20, pop(300, 170, 0.14, 0.04), 0.55)           # ? dk
k.ekle(2.95, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(3.00, nefes(0.9, 250, 1100, 3.6), 0.5)           # telefon girer
k.ekle(3.90, pop(420, 260, 0.14, 0.04), 0.45)           # BEKLEYEN
k.ekle(5.60, pop(480, 300, 0.14, 0.04), 0.45)           # ~35 dk
k.ekle(6.15, tik(3200, 0.02), 0.5)                      # Sıraya ekle
k.ekle(6.18, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(6.40, nefes(0.45, 300, 1200, 3.0), 0.35)         # panel
k.ekle(6.80, pop(520, 330, 0.14, 0.04), 0.4)            # tahmini bekleme
k.ekle(7.75, nefes(0.35, 1200, 400, 2.8), 0.3)          # panel iner
k.ekle(8.40, tik(3200, 0.02), 0.5)                      # Başlat
k.ekle(8.43, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(9.10, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.4)   # takvimde
k.ekle(10.10, nefes(0.75, 250, 1100, 3.6), 0.55)        # perde
for i in range(5):                                      # şerit
    k.ekle(10.75 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(11.15, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # kapanış
k.yaz(Path(__file__).with_name('efekt.wav'))
