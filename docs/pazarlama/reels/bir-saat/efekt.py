#!/usr/bin/env python3
"""bir-saat/video.html'in sesi; efekt.wav yazar. Konuşma yok: saat tıkırtısı, geri sarma, ardından ısınan akorlar.

Anlar video.html'deki iz() değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/bir-saat/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs bir-saat 29
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, akor, bas, kalem, nefes, pop, tel, tik, titresim, yukselen, zil  # noqa: E402

k = Karisim(29)

# 1 · bekleyiş: yalnız saat; sonra alçak bir akor
for i in range(10):
    k.ekle(0.15 + i * 0.5, tik(2100 if i % 2 else 2600, 0.03), 0.5)
k.ekle(2.5, akor([110.0, 130.8, 164.8], 2.7, 0.3, 1.0), 0.3)
k.ekle(2.8, kalem(0.4), 0.5)                            # adın üstü çizilir
# geri sarma: hızlanan tıkırtı
k.ekle(4.9, yukselen(1.9), 0.55)
t, ara = 5.0, 0.16
while t < 6.8:
    k.ekle(t, tik(3000, 0.02), 0.3)
    t, ara = t + ara, max(0.045, ara * 0.88)
k.ekle(6.9, bas(73.4, 0.6), 0.6)

# 2–6 · akorlar: gece sakin, müşteri gelince açılır (Re majör)
for bas_an, sure, notalar, guc in (
    (6.9, 4.4, [146.8, 220.0, 277.2], 0.24),
    (11.0, 3.7, [123.5, 185.0, 220.0], 0.24),
    (14.6, 2.5, [98.0, 146.8, 185.0], 0.24),
    (16.8, 3.6, [110.0, 164.8, 220.0, 277.2], 0.26),
    (20.1, 3.3, [146.8, 220.0, 293.7, 370.0], 0.32),
    (23.1, 2.7, [98.0, 196.0, 246.9, 293.7], 0.32),
    (25.4, 3.5, [146.8, 220.0, 293.7, 370.0], 0.34),
):
    k.ekle(bas_an, akor(notalar, sure, 0.35, 0.9), guc)
dizi = [293.7, 370.0, 440.0, 370.0]
for i in range(18):                                     # bekleme listesinden sonra yürüyen tel sesi
    an = 16.8 + i * 0.5
    k.ekle(an, tel(dizi[i % 4], 0.3), 0.14 + 0.004 * i)
    if i % 2 == 0:
        k.ekle(an, bas(73.4 if i % 4 else 55.0, 0.4), 0.28)

k.ekle(8.00, tik(3200, 0.02), 0.5)                      # gece dokunuş
k.ekle(8.03, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(8.20, nefes(0.5, 300, 1400, 3.0), 0.4)           # kart dolar
k.ekle(9.00, zil([(1174.7, 0.0), (1760.0, 0.1)]), 0.3)  # onaylandı
k.ekle(10.3, nefes(0.9, 300, 1500, 2.8), 0.35)          # sabah olur
k.ekle(11.70, titresim(0.3), 0.2)                       # hatırlatma
k.ekle(11.75, pop(620, 420, 0.1, 0.03), 0.5)
k.ekle(14.0, nefes(0.7, 1500, 500, 2.6), 0.3)
k.ekle(15.0, nefes(0.5, 2000, 500, 2.8), 0.4)           # ad gider
k.ekle(15.30, pop(300, 150, 0.16, 0.05), 0.5)           # iptal
k.ekle(16.6, nefes(0.5, 500, 1600, 2.6), 0.3)           # bekleme listesi
k.ekle(17.4, nefes(0.8, 400, 2000, 3.0), 0.45)          # Buse karta uçar
k.ekle(18.45, pop(380, 220, 0.14, 0.04), 0.6)
k.ekle(18.55, zil([(1174.7, 0.0), (1480.0, 0.09), (1760.0, 0.18)]), 0.32)
k.ekle(19.3, nefes(0.9, 400, 1800, 2.8), 0.35)          # ertesi gün
k.ekle(20.60, pop(420, 260, 0.12, 0.03), 0.5)           # geldi
k.ekle(21.65, zil([(1480.0, 0.0), (2349.3, 0.1)]), 0.28)  # tamamlandı
k.ekle(22.8, nefes(0.7, 1800, 400, 2.8), 0.4)           # kart takvime iner
for i in range(5):                                      # günün öteki saatleri
    k.ekle(23.25 + i * 0.14, pop(360 + i * 70, 240 + i * 45, 0.1, 0.03), 0.35)
k.ekle(25.25, nefes(0.75, 250, 1100, 3.6), 0.5)         # perde
k.ekle(25.9, bas(73.4, 0.6), 0.5)
k.ekle(26.90, zil([(1174.7, 0.0), (1480.0, 0.11), (1760.0, 0.22)], 1.6, 0.5), 0.3)  # çağrı
k.yaz(Path(__file__).with_name('efekt.wav'))
