#!/usr/bin/env python3
"""tanisma/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/tanisma/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs tanisma 26.5
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(26.5)
k.ekle(1.60, nefes(0.5, 700, 2000, 2.6), 0.3)           # defter
k.ekle(2.50, pop(620, 420, 0.1, 0.03), 0.45)            # mesaj
k.ekle(3.55, pop(300, 170, 0.14, 0.04), 0.5)            # cevapsız arama
k.ekle(4.50, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(4.75, pop(260, 140, 0.18, 0.05), 0.6)            # logo
k.ekle(5.50, nefes(0.5, 700, 2000, 2.6), 0.3)           # kimin için
for i in range(12):                                     # işletme türleri
    k.ekle(6.30 + i * 0.13, pop(420 + i * 30, 280 + i * 20, 0.08, 0.02), 0.22)
k.ekle(8.75, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(8.80, nefes(0.8, 250, 1100, 3.6), 0.5)           # telefon
k.ekle(10.80, tik(3200, 0.02), 0.5)                      # 14:30
k.ekle(10.83, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(11.30, tik(3200, 0.02), 0.5)                      # Devam et
k.ekle(11.33, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(11.70, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.4)   # takvimde
k.ekle(12.25, nefes(0.45, 2200, 700, 2.8), 0.35)        # sahne kalkar
k.ekle(12.45, nefes(0.6, 700, 2000, 2.6), 0.35)         # sohbet
k.ekle(13.10, pop(620, 420, 0.1, 0.03), 0.5)            # SMS
k.ekle(14.25, nefes(0.45, 2200, 700, 2.8), 0.35)        # sahne kalkar
k.ekle(14.40, nefes(0.8, 250, 1100, 3.6), 0.5)          # telefon
k.ekle(17.10, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.4)  # kapora geldi
k.ekle(18.15, nefes(0.45, 2200, 700, 2.8), 0.35)        # sahne kalkar
for i, t in enumerate((18.36, 18.95, 19.50)):            # üç telefon ve etiketleri
    k.ekle(t, nefes(0.6, 300, 1200, 3.4), 0.4)
    k.ekle(t + 0.5, pop(420 + i * 60, 260 + i * 40, 0.12, 0.03), 0.4)
k.ekle(21.55, nefes(0.75, 250, 1100, 3.6), 0.55)        # perde
for i in range(5):                                      # şerit
    k.ekle(22.15 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(22.70, pop(300, 170, 0.16, 0.05), 0.45)          # çağrı
k.ekle(24.50, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # adres
k.yaz(Path(__file__).with_name('efekt.wav'))
