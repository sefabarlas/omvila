#!/usr/bin/env python3
"""telefondan/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/telefondan/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs telefondan 14
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(14)
k.ekle(0.55, nefes(0.5, 700, 2000, 2.6), 0.3)           # bilgisayar çerçevesi gelir
k.ekle(1.90, nefes(0.35, 2400, 900, 3.0), 0.35)         # üstü çizilir
k.ekle(2.12, pop(420, 260, 0.16, 0.05), 0.6)            # Gerek yok
k.ekle(2.80, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(3.20, nefes(0.9, 250, 1100, 3.6), 0.5)           # telefon girer
k.ekle(4.20, tik(3200, 0.02), 0.5)                      # dokunuş
k.ekle(4.23, pop(380, 220, 0.12, 0.03), 0.6)
for i, an in enumerate((4.73, 5.51, 6.29)):           # Saatler, Hizmetler, Ekibiniz
    k.ekle(an, pop(520 + i * 70, 330 + i * 50, 0.16, 0.045), 0.5)
k.ekle(8.25, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
for an in (8.77, 9.35, 9.92):                          # üç telefon
    k.ekle(an, nefes(0.7, 250, 1100, 3.6), 0.38)
k.ekle(10.90, nefes(0.75, 250, 1100, 3.6), 0.55)        # perde
for i in range(5):                                      # şerit
    k.ekle(11.85 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(12.21, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # Yakında: Si5 → Mi6
k.yaz(Path(__file__).with_name('efekt.wav'))
