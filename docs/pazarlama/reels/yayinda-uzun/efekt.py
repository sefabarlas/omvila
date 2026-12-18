#!/usr/bin/env python3
"""yayinda-uzun/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/yayinda-uzun/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs yayinda-uzun 24.5
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(24.5)
k.ekle(1.60, nefes(0.5, 700, 2000, 2.6), 0.3)           # defter
k.ekle(2.50, pop(620, 420, 0.1, 0.03), 0.45)            # mesaj
k.ekle(3.55, pop(300, 170, 0.14, 0.04), 0.5)            # cevapsız arama
k.ekle(4.50, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(4.75, pop(260, 140, 0.18, 0.05), 0.6)            # logo
k.ekle(5.40, zil([(987.8, 0.0), (1318.5, 0.11)], 1.2, 0.4), 0.35)  # artık yayında
k.ekle(6.55, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(6.60, nefes(0.8, 250, 1100, 3.6), 0.5)           # telefon
k.ekle(8.60, tik(3200, 0.02), 0.5)                      # 14:30
k.ekle(8.63, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(9.10, tik(3200, 0.02), 0.5)                      # Devam et
k.ekle(9.13, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(9.50, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.4)   # takvimde
k.ekle(10.05, nefes(0.45, 2200, 700, 2.8), 0.35)        # sahne kalkar
k.ekle(10.25, nefes(0.6, 700, 2000, 2.6), 0.35)         # sohbet
k.ekle(10.90, pop(620, 420, 0.1, 0.03), 0.5)            # SMS
k.ekle(12.05, nefes(0.45, 2200, 700, 2.8), 0.35)        # sahne kalkar
k.ekle(12.20, nefes(0.8, 250, 1100, 3.6), 0.5)          # telefon
k.ekle(14.90, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.4)  # kapora geldi
k.ekle(15.95, nefes(0.45, 2200, 700, 2.8), 0.35)        # sahne kalkar
for i, t in enumerate((16.16, 16.75, 17.30)):            # üç telefon ve etiketleri
    k.ekle(t, nefes(0.6, 300, 1200, 3.4), 0.4)
    k.ekle(t + 0.5, pop(420 + i * 60, 260 + i * 40, 0.12, 0.03), 0.4)
k.ekle(19.35, nefes(0.75, 250, 1100, 3.6), 0.55)        # perde
for i in range(5):                                      # şerit
    k.ekle(19.95 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(20.50, pop(300, 170, 0.16, 0.05), 0.45)          # deneme çağrısı
k.ekle(22.30, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # kart bilgisi gerekmez
k.yaz(Path(__file__).with_name('efekt.wav'))
