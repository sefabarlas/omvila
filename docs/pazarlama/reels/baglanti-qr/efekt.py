#!/usr/bin/env python3
"""baglanti-qr/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/baglanti-qr/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs baglanti-qr 13.2
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(13.2)
for i, t in enumerate((0.6, 1.0, 1.5, 1.9, 2.3)):       # mesaj balonları
    k.ekle(t, pop(620 + (i % 2) * 120, 420, 0.1, 0.03), 0.4)
k.ekle(3.10, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(3.20, nefes(0.9, 250, 1100, 3.6), 0.5)           # telefon girer
k.ekle(3.90, pop(420, 260, 0.14, 0.04), 0.45)           # bağlantı kartı
k.ekle(4.40, tik(3200, 0.02), 0.5)                      # Hikâye görseli
k.ekle(4.43, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(4.75, nefes(0.7, 400, 1300, 3.2), 0.4)           # telefon sola
k.ekle(4.95, nefes(0.8, 250, 1100, 3.6), 0.45)          # hikâye görseli girer
k.ekle(6.20, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(6.50, nefes(0.5, 700, 2000, 2.6), 0.3)           # tezgâh
k.ekle(6.65, pop(260, 140, 0.18, 0.05), 0.6)            # QR kartı
k.ekle(7.85, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(8.00, nefes(0.9, 250, 1100, 3.6), 0.5)           # müşteri telefonu
k.ekle(8.90, tik(3200, 0.02), 0.5)                     # 14:30
k.ekle(8.93, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(9.40, tik(3200, 0.02), 0.5)                     # Devam et
k.ekle(9.43, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(9.75, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.4)  # üyelik gerekmez
k.ekle(10.10, nefes(0.75, 250, 1100, 3.6), 0.55)        # perde
for i in range(5):                                      # şerit
    k.ekle(10.75 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(11.17, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # kapanış
k.yaz(Path(__file__).with_name('efekt.wav'))
