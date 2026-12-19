#!/usr/bin/env python3
"""gece-mesaj/video.html'in sesi; efekt.wav yazar. Seslendirme yok, ses iki karşıt bölümdür:

Gece (0–6,6 sn): sessiz oda uğultusu, yavaş saat tiki, alçak karanlık akor; her mesajda telefon titreşimi ve
kısık bildirim; "Mesai bitmedi" altında tok bas.
Sabah (6,75–10,6 sn): kuş cıvıltısı, aydınlık tel arpeji (Re majör), takvim satırlarında yükselen pop'lar.
İmza: çözülen akor, zil, şerit.

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/gece-mesaj/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs gece-mesaj 12.5
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import ORAN, Karisim, akor, bas, nefes, pop, tel, tik, titresim, zil, zilcik  # noqa: E402

SURE = 12.5
MESAJ = (1.3, 2.5, 3.7)
SATIR = (8.3, 8.65, 9.0)
k = Karisim(SURE)


def oda(sure):
    """Gece odası: çok alçak, yumuşak uğultu."""
    n = int(sure * ORAN)
    return [0.5 * math.sin(2 * math.pi * 55 * i / ORAN) * (0.7 + 0.3 * math.sin(2 * math.pi * 0.25 * i / ORAN)) for i in range(n)]


def kus():
    """Kısa kuş cıvıltısı: üç hızlı, yukarı kayan ıslık."""
    cikti = [0.0] * int(0.5 * ORAN)
    for d, f0, f1 in ((0.0, 2600, 3900), (0.12, 2900, 4200), (0.26, 3100, 3600)):
        n = int(0.08 * ORAN)
        faz = 0.0
        for i in range(n):
            t = i / n
            faz += 2 * math.pi * (f0 + (f1 - f0) * t) / ORAN
            cikti[int(d * ORAN) + i] += math.sin(faz) * math.sin(math.pi * t) ** 2
    return cikti


def yumusat(ornek, giris, cikis):
    for i in range(len(ornek)):
        ornek[i] *= min(1.0, i / (giris * ORAN)) * min(1.0, (len(ornek) - i) / (cikis * ORAN))
    return ornek


# Gece
k.ekle(0.0, yumusat(oda(6.9), 0.6, 0.5), 0.08)
k.ekle(0.0, akor([110.0, 130.81, 164.81], 6.8, 1.2, 0.6), 0.22)          # La minör, alçak
for j in range(7):
    k.ekle(j + 0.5, tik(1800, 0.02), 0.14)                               # yavaş saat
k.ekle(0.15, nefes(0.8, 250, 1100, 3.6), 0.3)                            # telefon girer
for i, t in enumerate(MESAJ):
    k.ekle(t, titresim(0.36), 0.42 + 0.06 * i)                           # her mesajda biraz daha güçlü
    k.ekle(t + 0.02, zil([(880.0, 0.0), (1174.7, 0.07)], 0.5, 0.12), 0.12)
    k.ekle(t, pop(520, 340, 0.1, 0.03), 0.22)
k.ekle(4.9, bas(55.0, 0.9), 0.55)                                        # mesai bitmedi
k.ekle(4.9, pop(150, 60, 0.4, 0.12), 0.5)

# Sabah
k.ekle(6.6, nefes(0.5, 600, 3200, 2.6), 0.3)                            # ışık açılır
for t in (6.9, 7.9, 9.4):
    k.ekle(t, kus(), 0.12)
arpej = [293.66, 369.99, 440.0, 587.33]                                  # Re majör
for j in range(12):
    t = 7.0 + j * 0.25
    k.ekle(t, tel(arpej[j % 4], 0.35), 0.10)
for j in range(6):
    k.ekle(7.5 + j * 0.5, zilcik(0.05), 0.06)
k.ekle(7.1, tik(2600, 0.025), 0.22)                                      # bağlantınız
k.ekle(7.6, tik(3000, 0.025), 0.22)                                      # gece de çalışır
for i, t in enumerate(SATIR):
    k.ekle(t, pop(420 + i * 90, 280 + i * 60, 0.12, 0.03), 0.45)
k.ekle(9.3, zil([(1318.5, 0.0), (1975.5, 0.09)]), 0.3)

# İmza
k.ekle(10.6, nefes(0.75, 250, 1100, 3.6), 0.5)
k.ekle(10.75, akor([146.83, 185.0, 220.0, 293.66, 369.99], 1.7, 0.25, 0.9), 0.55)
k.ekle(10.95, zil([(987.8, 0.0), (1318.5, 0.11)], 1.3, 0.45), 0.3)
for i in range(5):
    k.ekle(11.2 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.22)

k.yaz(Path(__file__).with_name('efekt.wav'))
