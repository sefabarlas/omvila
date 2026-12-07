#!/usr/bin/env python3
"""gece-randevu/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/gece-randevu/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs gece-randevu 12.5
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(12.5)
k.ekle(0.20, nefes(1.2, 180, 500, 3.0), 0.35)           # gece, saat belirir
k.ekle(2.30, tik(700, 0.05), 0.5)                       # Sessiz çipi: kısık, boğuk
k.ekle(2.36, tik(520, 0.05), 0.35)
k.ekle(3.20, nefes(0.7, 300, 1600, 3.4), 0.5)           # gece kalkar
k.ekle(3.40, nefes(0.9, 250, 1100, 3.6), 0.4)           # telefon girer
k.ekle(4.60, tik(3200, 0.02), 0.5)                      # 14:30'a dokunuş
k.ekle(4.63, pop(380, 220, 0.12, 0.03), 0.55)
k.ekle(5.60, tik(3200, 0.02), 0.5)                      # Devam et
k.ekle(5.63, pop(380, 220, 0.12, 0.03), 0.55)
k.ekle(6.00, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.4)  # Randevunuz onaylandı: Mi6 → Si6
k.ekle(6.90, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(7.20, pop(420, 260, 0.18, 0.05), 0.6)            # takvim açılır
for i in range(4):                                      # satırlar
    k.ekle(7.5 + i * 0.2 + 0.05, tik(2200 + i * 160), 0.35)
k.ekle(9.10, pop(520, 330, 0.16, 0.045), 0.55)          # Online etiketi
k.ekle(9.70, nefes(0.75, 250, 1100, 3.6), 0.55)         # perde
for i in range(5):                                      # şerit
    k.ekle(10.7 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(10.95, zil([(987.8, 0.0), (1318.5, 0.11)], 1.3, 0.5), 0.3)  # Yakında: Si5 → Mi6
k.yaz(Path(__file__).with_name('efekt.wav'))
