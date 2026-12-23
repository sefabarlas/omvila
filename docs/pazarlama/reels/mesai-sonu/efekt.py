#!/usr/bin/env python3
"""mesai-sonu/video.html'in sesi; efekt.wav yazar. Seslendirme yok, ses üç katmandır:

1. Ortam: gün bitmiş salon; alçak uğultu, uzakta tek makas.
2. Olay sesleri: 0,9 sn'de tabela döner, 1,7 sn'de kilit çevrilir; 3,6 ve 3,95 sn'de kapı çalınır; 4,4 sn'de söz
   balonu; 5,4 sn'de kilit açılır, 5,6 sn'de tabela geri döner; 6,0–7,0 sn'de saat akar (tikler), 7,1 sn'de süre rozeti.
3. Ritim: başta hafif tik; "Tam o an kapı çalınır."da asılı akor, "Beş dakika…"da tok vuruş, soruda asılı akor,
   imzada çözülen akor.

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/mesai-sonu/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs mesai-sonu 12.5
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, akor, bas, kalem, makas, nefes, pop, tel, tik, zil, zilcik  # noqa: E402

SURE = 12.5
k = Karisim(SURE)

# 1 · Ortam: gün bitmiş salon
k.ekle(0.0, nefes(10.4, 200, 380, 0.8), 0.05)
k.ekle(7.6, makas(), 0.06)

# 2 · Olaylar
k.ekle(0.9, nefes(0.4, 900, 2400, 2.4), 0.2)                          # tabela döner
k.ekle(1.35, pop(380, 300, 0.12, 0.05), 0.26)
k.ekle(1.7, tik(1300, 0.04), 0.4)                                     # kilit
k.ekle(1.78, tik(900, 0.05), 0.32)
for t in (3.6, 3.95):                                                 # kapı çalınır
    k.ekle(t, bas(70.0, 0.25), 0.55)
    k.ekle(t, pop(220, 120, 0.12, 0.06), 0.5)
k.ekle(4.4, pop(420, 560, 0.1, 0.03), 0.24)                           # söz balonu
k.ekle(5.4, tik(900, 0.05), 0.32)                                     # kilit açılır
k.ekle(5.6, nefes(0.4, 900, 2400, 2.4), 0.2)                          # tabela geri döner
for t in (6.0, 6.5, 7.0):                                             # saat akar
    k.ekle(t, tik(2600, 0.02), 0.3)
k.ekle(7.1, kalem(0.3), 0.3)                                          # 5 dk → 43 dk

# 3 · Ritim ve akorlar
for j in range(8):                                                    # 0–3,6 sn
    k.ekle(j * 0.45, tik(2400 if j % 2 == 0 else 1900, 0.02), 0.13)
    k.ekle(j * 0.45, bas(110.0, 0.35), 0.15 + 0.015 * j)
for j in range(14):
    k.ekle(j * 0.225 + 0.1, zilcik(), 0.035 + 0.004 * j)
k.ekle(1.35, tel(220.0, 0.3), 0.05)
k.ekle(2.25, tel(246.94, 0.3), 0.06)

k.ekle(3.4, nefes(0.4, 2200, 700, 2.8), 0.2)                          # "Tam o an kapı çalınır."
k.ekle(3.6, akor([130.81, 164.81, 196.0, 246.94], 2.0, 0.3, 0.6), 0.32)
for t in (3.6, 4.0):
    k.ekle(t, tik(2300, 0.025), 0.22)

k.ekle(5.8, nefes(0.4, 2200, 700, 2.8), 0.22)                         # "Beş dakika, kırk üç sürdü."
k.ekle(6.0, pop(150, 55, 0.5, 0.14), 0.8)
k.ekle(6.0, bas(55.0, 0.8), 0.45)
k.ekle(6.1, akor([110.0, 130.81, 164.81], 2.3, 0.5, 0.5), 0.3)
for t in (6.0, 6.45):
    k.ekle(t, tik(2300, 0.025), 0.22)

k.ekle(8.4, nefes(0.4, 2200, 700, 2.8), 0.22)                         # soru
k.ekle(8.65, akor([146.83, 196.0, 220.0, 293.66], 1.9, 0.5, 0.25), 0.48)

# İmza
k.ekle(10.6, nefes(0.75, 250, 1100, 3.6), 0.5)
k.ekle(10.75, akor([146.83, 185.0, 220.0, 293.66, 369.99], 1.7, 0.25, 0.9), 0.55)
k.ekle(10.95, zil([(987.8, 0.0), (1318.5, 0.11)], 1.3, 0.45), 0.3)
for i in range(5):
    k.ekle(11.2 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.22)

k.yaz(Path(__file__).with_name('efekt.wav'))
