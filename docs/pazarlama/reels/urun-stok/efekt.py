#!/usr/bin/env python3
"""urun-stok/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/urun-stok/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs urun-stok 11
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(11)
for i, an in enumerate((0.60, 0.70, 0.80)):            # şişeler rafa
    k.ekle(an, tik(1500 + i * 150, 0.03), 0.35)
k.ekle(1.80, nefes(0.4, 600, 1600, 2.4), 0.25)          # boş yerler
k.ekle(2.15, pop(260, 140, 0.2, 0.06), 0.6)             # Sayılmadı
k.ekle(2.55, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(2.60, nefes(0.9, 250, 1100, 3.6), 0.5)           # telefon girer
k.ekle(4.55, tik(3200, 0.02), 0.5)                      # al ve tamamla
k.ekle(4.58, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(4.85, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.35)  # stoktan düştü
k.ekle(5.70, nefes(0.45, 2200, 700, 2.8), 0.35)         # başlık değişir
for i, an in enumerate((6.4, 7.1, 7.35)):              # işaretler
    k.ekle(an, pop(320 + i * 40, 180, 0.12, 0.03), 0.5)
k.ekle(8.05, nefes(0.75, 250, 1100, 3.6), 0.55)        # perde
for i in range(5):                                      # şerit
    k.ekle(8.75 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(9.24, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # Yakında: Si5 → Mi6
k.yaz(Path(__file__).with_name('efekt.wav'))
