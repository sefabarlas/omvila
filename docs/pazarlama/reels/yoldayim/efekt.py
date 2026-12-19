#!/usr/bin/env python3
"""yoldayim/video.html'in sesi; efekt.wav yazar. Seslendirme yok, ses üç katmandır:

1. Ortam: salonda fön uğultusu ve makas; takvim sahnesinde de sürer.
2. Olay sesleri: her mesajda bildirim, saat her atladığında hızlı tik sağanağı, kayan takvim bloklarında tok vuruşlar.
3. Ritim: saniyede bir saat tiki ve bas; bas her gecikmede yarım ton iner (La → Sol diyez → Sol → Fa diyez),
   karşı vuruş ikinci gecikmeden sonra girer. Takvim kayınca alçak akor, imzada çözülen akor.

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/yoldayim/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs yoldayim 12.5
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import ORAN, Karisim, akor, bas, fon, makas, nefes, pop, tel, tik, zil, zilcik  # noqa: E402

SURE = 12.5
SICRAMA = (2.2, 4.2, 6.0)          # saat 14:12, 14:25, 14:38'e atlar
MESAJ = (0.6, 2.45, 4.45, 6.25)    # balonlar
KAYMA = (8.6, 8.85, 9.1, 9.35)     # takvim blokları
k = Karisim(SURE)


def yumusat(ornek, giris, cikis):
    for i in range(len(ornek)):
        ornek[i] *= min(1.0, i / (giris * ORAN)) * min(1.0, (len(ornek) - i) / (cikis * ORAN))
    return ornek


# 1 · Ortam
k.ekle(0.0, yumusat(fon(10.6), 0.8, 0.4), 0.06)
for t in (1.3, 5.0, 8.1):
    k.ekle(t, makas(), 0.16)

# 3 · Ritim: saniyede bir tik ve bas; bas her gecikmede yarım ton iner
notalar = [(0.0, 110.0), (2.2, 103.83), (4.2, 98.0), (6.0, 92.5)]
for j in range(8):
    t = float(j)
    k.ekle(t, tik(2600 if j % 2 == 0 else 2000, 0.02), 0.22)
    if t >= 0.6:
        f = [n for s, n in notalar if s <= t][-1]
        k.ekle(t, bas(f, 0.6), 0.24 + 0.03 * t)
for j in range(9, 15):                                  # 4,5 sn'den: karşı vuruşta tel
    t = j * 0.5
    k.ekle(t, tel(196.0 if t < 6 else 185.0), 0.08 + 0.02 * (t - 4.5))
for j in range(10, 15):                                 # 5,0 sn'den: zilcik
    k.ekle(j * 0.5 + 0.25, zilcik(), 0.08)

# 2 · Olay sesleri
for t in MESAJ:
    k.ekle(t, zil([(1174.7, 0.0), (1568.0, 0.08)], 0.6, 0.15), 0.2)
    k.ekle(t, pop(620, 420, 0.1, 0.03), 0.28)
for t in SICRAMA:                                       # saat atlar: tik sağanağı
    for i in range(10):
        k.ekle(t - 0.3 + i * 0.03, tik(3000 + i * 60, 0.012), 0.16)
    k.ekle(t - 0.05, nefes(0.25, 900, 2600, 2.0), 0.14)

# Takvim sahnesi
k.ekle(7.6, nefes(0.45, 2200, 700, 2.8), 0.3)           # sahne kalkar
k.ekle(7.9, tik(2200, 0.025), 0.28)                     # bir gecikme
k.ekle(8.5, tik(2600, 0.025), 0.28)                     # bütün gün kayar
for i, t in enumerate(KAYMA):                           # domino: her blok biraz daha pes
    k.ekle(t + 0.35, pop(320 - i * 40, 160 - i * 20, 0.2, 0.06), 0.55)
    k.ekle(t, nefes(0.35, 1600, 600, 2.2), 0.14)
k.ekle(9.85, bas(55.0, 0.8), 0.5)                       # son blok oturur
k.ekle(9.8, akor([110.0, 130.81, 164.81], 1.0, 0.25, 0.4), 0.3)

# İmza
k.ekle(10.6, nefes(0.75, 250, 1100, 3.6), 0.5)
k.ekle(10.75, akor([146.83, 185.0, 220.0, 293.66, 369.99], 1.7, 0.25, 0.9), 0.55)
k.ekle(10.95, zil([(987.8, 0.0), (1318.5, 0.11)], 1.3, 0.45), 0.3)
for i in range(5):
    k.ekle(11.2 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.22)

k.yaz(Path(__file__).with_name('efekt.wav'))
