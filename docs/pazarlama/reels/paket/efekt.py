#!/usr/bin/env python3
"""paket/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/paket/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs paket 12.3
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(12.3)
k.ekle(0.50, nefes(0.5, 700, 2000, 2.6), 0.3)           # kart
for i in range(6):                                      # tikler
    k.ekle(1.00 + i * 0.1, tik(2000 + i * 100, 0.02), 0.3)
k.ekle(2.00, pop(300, 170, 0.14, 0.04), 0.55)           # ?
k.ekle(2.55, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(2.60, nefes(0.9, 250, 1100, 3.6), 0.5)           # telefon girer
k.ekle(3.50, tik(3200, 0.02), 0.5)                      # al ve paketi tanımla
k.ekle(3.53, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(5.55, nefes(0.4, 1800, 600, 2.6), 0.35)          # seans düşer
k.ekle(5.65, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.4)   # seans düştü
k.ekle(6.55, nefes(0.7, 400, 1300, 3.2), 0.4)           # telefon sola
k.ekle(6.85, nefes(0.8, 250, 1100, 3.6), 0.45)          # müşteri telefonu girer
k.ekle(7.60, pop(420, 260, 0.14, 0.04), 0.45)           # Fön paketi
k.ekle(8.45, pop(520, 330, 0.14, 0.04), 0.4)            # Müşterinin telefonu
k.ekle(9.55, nefes(0.75, 250, 1100, 3.6), 0.55)         # perde
for i in range(5):                                      # şerit
    k.ekle(10.20 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(10.45, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # kapanış
k.yaz(Path(__file__).with_name('efekt.wav'))
