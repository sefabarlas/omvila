#!/usr/bin/env python3
"""tekrar-randevu/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/tekrar-randevu/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs tekrar-randevu 13.5
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(13.5)
k.ekle(0.55, nefes(0.5, 700, 2000, 2.6), 0.3)           # kart gelir
for i, an in enumerate((0.95, 1.15, 1.35)):            # Ağu, Eyl, Eki
    k.ekle(an, tik(1700 + i * 120, 0.025), 0.3)
k.ekle(2.00, pop(260, 140, 0.2, 0.06), 0.6)             # boş Kasım
k.ekle(2.50, pop(420, 260, 0.16, 0.05), 0.5)            # Randevusu yok
k.ekle(3.10, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(3.40, nefes(0.9, 250, 1100, 3.6), 0.5)           # telefon girer
k.ekle(6.40, tik(3200, 0.02), 0.5)                      # tekrar zamanı satırına dokunuş
k.ekle(6.43, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(7.80, nefes(0.45, 2200, 700, 2.8), 0.3)          # başlık değişir
k.ekle(8.40, tik(3200, 0.02), 0.5)                      # Ara
k.ekle(8.43, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(9.55, tik(3200, 0.02), 0.5)                      # Arandı
k.ekle(9.58, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(9.85, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.35)  # bildirim
k.ekle(10.05, nefes(0.4, 1600, 400, 2.4), 0.3)          # liste kalkar
k.ekle(10.25, nefes(0.75, 250, 1100, 3.6), 0.55)        # perde
for i in range(5):                                      # şerit
    k.ekle(11.0 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(11.41, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # Yakında: Si5 → Mi6
k.yaz(Path(__file__).with_name('efekt.wav'))
