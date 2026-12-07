#!/usr/bin/env python3
"""bekleme/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/bekleme/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs bekleme 13.5
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(13.5)
k.ekle(0.55, nefes(0.4, 700, 2000, 2.6), 0.3)           # kart gelir
k.ekle(1.20, pop(200, 90, 0.22, 0.07), 0.8)             # İptal çipi
k.ekle(2.15, nefes(0.5, 1600, 400, 2.4), 0.3)           # kart siner, boş saat
k.ekle(2.95, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(3.35, nefes(0.9, 250, 1100, 3.6), 0.5)           # telefon girer
k.ekle(6.40, pop(520, 330, 0.16, 0.045), 0.55)          # 15 dk etiketi
for i in range(4):                                      # geri sayım
    k.ekle(6.75 + i * 0.25, tik(1900, 0.025), 0.22)
k.ekle(7.80, tik(3200, 0.02), 0.5)                      # dokunuş
k.ekle(7.83, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(8.30, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(8.55, nefes(0.4, 700, 2000, 2.6), 0.3)           # kart gelir
k.ekle(9.60, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.42)  # Onaylandı: Mi6 → Si6
k.ekle(9.95, pop(420, 260, 0.16, 0.05), 0.4)            # bildirim
k.ekle(10.30, nefes(0.75, 250, 1100, 3.6), 0.55)        # perde
for i in range(5):                                      # şerit
    k.ekle(11.4 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(11.75, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # Yakında: Si5 → Mi6
k.yaz(Path(__file__).with_name('efekt.wav'))
