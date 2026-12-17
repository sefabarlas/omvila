#!/usr/bin/env python3
"""kasa/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/kasa/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs kasa 12.6
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(12.6)
k.ekle(0.50, nefes(0.5, 700, 2000, 2.6), 0.3)           # defter
k.ekle(1.50, pop(300, 170, 0.14, 0.04), 0.55)           # ? ₺
k.ekle(2.15, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(2.20, nefes(0.9, 250, 1100, 3.6), 0.5)           # telefon girer
k.ekle(2.90, nefes(0.45, 300, 1200, 3.0), 0.35)         # Ödeme al paneli
k.ekle(3.45, tik(3200, 0.02), 0.5)                      # al ve tamamla
k.ekle(3.48, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(3.80, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.4)   # kasaya yazıldı
k.ekle(4.10, nefes(0.35, 1200, 400, 2.8), 0.3)          # panel iner
for i, t in enumerate((4.40, 4.85, 5.40)):              # Nakit, Kart, Havale
    k.ekle(t, pop(420 + i * 60, 260, 0.12, 0.035), 0.45)
k.ekle(7.40, tik(3200, 0.02), 0.5)                      # Günü kapat
k.ekle(7.43, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(7.65, nefes(0.45, 300, 1200, 3.0), 0.35)         # Günü kapat paneli
k.ekle(8.05, tik(3000, 0.02), 0.4)                      # alana dokun
for i in range(5):                                      # 3.450 yazılır
    k.ekle(8.30 + i * 0.1, tik(2200 + i * 80, 0.02), 0.3)
k.ekle(9.05, zil([(1318.5, 0.0), (1760.0, 0.1), (2637.0, 0.2)], 1.4, 0.4), 0.4)  # Kasa tuttu
k.ekle(9.55, nefes(0.75, 250, 1100, 3.6), 0.55)        # perde
for i in range(5):                                      # şerit
    k.ekle(10.30 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(10.55, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # kapanış
k.yaz(Path(__file__).with_name('efekt.wav'))
