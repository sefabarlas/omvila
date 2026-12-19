#!/usr/bin/env python3
"""cumartesi/video.html'in sesi; efekt.wav yazar. Seslendirme yok, ses üç katmandır:

1. Ortam: uzakta fön makinesi uğultusu, ara sıra makas. Salonda olunduğunu duyurur.
2. Olay sesleri: mesaj bildirimi, arama titreşimi, Instagram mesajı, defterde kalem.
3. Ritim: 120 vuruş/dk saat tiki; her istekle bir katman eklenir (bas, karşı vuruş, sekizlik),
   yığılmada her şey kesilir, kısa sessizlik; soruda asılı akor, imzada çözülen akor.

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/cumartesi/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs cumartesi 12.5
"""
import math
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import ORAN, Karisim, nefes, pop, tik, zil, zarf  # noqa: E402

SURE = 12.5
VURUS = 0.5  # 120 vuruş/dk; istekler 1, 2, 3, 4. saniyede vuruşa denk gelir
rnd = random.Random(11)


def bas(f, sure=0.45):
    """Yumuşak bas vuruşu: sinüs ve hafif üst harmonik, hızlı sönüm."""
    n = int(sure * ORAN)
    e = zarf(n, 0.006, 0.12)
    return [(math.sin(2 * math.pi * f * i / ORAN) + 0.3 * math.sin(4 * math.pi * f * i / ORAN)) * e[i] for i in range(n)]


def tel(f, sure=0.3):
    """Kısa, tok tel sesi (karşı vuruş)."""
    n = int(sure * ORAN)
    e = zarf(n, 0.003, 0.07)
    return [(math.sin(2 * math.pi * f * i / ORAN) + 0.5 * math.sin(2 * math.pi * 2.01 * f * i / ORAN) + 0.2 * math.sin(2 * math.pi * 3 * f * i / ORAN)) * e[i] for i in range(n)]


def zilcik(sure=0.06):
    """Hi-hat benzeri kısa parlak gürültü."""
    n = int(sure * ORAN)
    e = zarf(n, 0.001, 0.015)
    cikti, onceki = [], 0.0
    for i in range(n):
        x = rnd.uniform(-1, 1)
        cikti.append((x - onceki) * e[i])  # yüksek geçiren: parlaklık
        onceki = x
    return cikti


def akor(notalar, sure, atak=0.4, birak=0.8):
    """Yumuşak tutulan akor (pad): hafif titreşimli sinüsler, yavaş giriş ve çıkış."""
    n = int(sure * ORAN)
    a, b = int(atak * ORAN), int(birak * ORAN)
    cikti = [0.0] * n
    for f in notalar:
        for kay in (-0.6, 0.6):  # iki hafif kaymış ses: genişlik
            ff = f + kay
            for i in range(n):
                cikti[i] += math.sin(2 * math.pi * ff * i / ORAN)
    for i in range(n):
        g = min(1.0, i / a) * min(1.0, (n - i) / b)
        cikti[i] *= g / (2 * len(notalar))
    return cikti


def fon(sure):
    """Uzaktaki fön makinesi: süzgeçli gürültü ve motor tonu, yavaş dalgalanma."""
    n = int(sure * ORAN)
    cikti, y1, y2 = [], 0.0, 0.0
    a1, a2 = 2 * math.pi * 1800 / ORAN, 2 * math.pi * 300 / ORAN
    for i in range(n):
        x = rnd.uniform(-1, 1)
        y1 += a1 * (x - y1)
        y2 += a2 * (y1 - y2)
        motor = 0.25 * math.sin(2 * math.pi * 196 * i / ORAN) + 0.1 * math.sin(2 * math.pi * 392 * i / ORAN)
        dalga = 0.8 + 0.2 * math.sin(2 * math.pi * 0.4 * i / ORAN)
        cikti.append(((y1 - y2) * 2.2 + motor) * dalga)
    return cikti


def makas():
    """İki kısa metalik çıt."""
    cikti = [0.0] * int(0.2 * ORAN)
    for d in (0.0, 0.09):
        p = tik(5200, 0.025)
        q = tik(7300, 0.02)
        i0 = int(d * ORAN)
        for i, v in enumerate(p):
            cikti[i0 + i] += v
        for i, v in enumerate(q):
            cikti[i0 + i] += 0.6 * v
    return cikti


def titresim(sure=0.32):
    """Telefon titreşimi: 160 Hz uğultu, 25 Hz darbeli."""
    n = int(sure * ORAN)
    e = zarf(n, 0.01, 1.0)
    return [math.copysign(1, math.sin(2 * math.pi * 160 * i / ORAN)) * 0.35 * (0.6 + 0.4 * math.sin(2 * math.pi * 25 * i / ORAN)) * e[i] * min(1, (n - i) / (0.03 * ORAN)) for i in range(n)]


def kalem(sure=0.5):
    """Kâğıtta kalem: kısa süzgeçli gürültü vuruşları."""
    n = int(sure * ORAN)
    cikti, y = [], 0.0
    a = 2 * math.pi * 3500 / ORAN
    for i in range(n):
        x = rnd.uniform(-1, 1)
        y += a * (x - y)
        vurus = abs(math.sin(2 * math.pi * 7 * i / ORAN)) ** 3
        cikti.append((x - y) * vurus * min(1, (n - i) / (0.05 * ORAN)))
    return cikti


def yukselen(sure):
    """Yığılmadan önce yükselen gürültü (riser)."""
    n = int(sure * ORAN)
    cikti, y = [], 0.0
    for i in range(n):
        t = i / n
        a = 2 * math.pi * (400 + 5000 * t * t) / ORAN
        x = rnd.uniform(-1, 1)
        y += a * (x - y)
        cikti.append(y * t ** 2)
    return cikti


k = Karisim(SURE)

# 1 · Ortam: fön 0–6 sn ve 6,6–10,8 sn (yığılmada o da susar), makas arada
f = fon(6.0)
for i in range(len(f)):
    f[i] *= min(1.0, i / (0.8 * ORAN)) * min(1.0, (len(f) - i) / (0.08 * ORAN))
k.ekle(0.0, f, 0.07)
f = fon(4.2)
for i in range(len(f)):
    f[i] *= min(1.0, i / (0.6 * ORAN)) * min(1.0, (len(f) - i) / (0.5 * ORAN))
k.ekle(6.6, f, 0.035)
for t in (0.55, 3.3, 7.4, 9.6):
    k.ekle(t, makas(), 0.18)

# 3 · Ritim: saat tiki baştan; her istekle bir katman
for j in range(int(5.95 / VURUS) + 1):
    t = j * VURUS
    k.ekle(t, tik(2600 if j % 2 == 0 else 2000, 0.02), 0.22)
notalar = {1: 110.0, 2: 110.0, 3: 87.31, 4: 87.31}  # La, La, Fa, Fa (her saniye yeni ölçü)
for j in range(2, 12):                                     # 1,0–5,5 sn: bas her vuruşta
    t = j * VURUS
    k.ekle(t, bas(notalar[min(4, int(t))]), 0.22 + 0.05 * (t - 1))  # her saniye biraz daha güçlü
for j in range(4, 12):                                     # 2,0 sn'den: karşı vuruşta tel
    t = j * VURUS + VURUS / 2
    k.ekle(t, tel(440.0 if t < 3 else 349.23), 0.08 + 0.02 * (t - 2))
for j in range(12, 24):                                    # 3,0 sn'den: sekizlik zilcik
    k.ekle(j * VURUS / 2, zilcik(), 0.14)
for j in range(32, 47):                                    # 4,0 sn'den: on altılık, gerilim
    k.ekle(j * VURUS / 4, zilcik(0.04), 0.12)
k.ekle(4.4, yukselen(1.55), 0.42)                          # 4,4–5,95 sn yükselir

# 2 · Olay sesleri (istekler)
k.ekle(1.0, zil([(1174.7, 0.0), (1568.0, 0.08)], 0.6, 0.15), 0.2)  # mesaj bildirimi
k.ekle(1.0, pop(620, 420, 0.1, 0.03), 0.3)
k.ekle(2.0, titresim(), 0.32)                                         # arama: iki titreşim
k.ekle(2.45, titresim(), 0.28)
k.ekle(2.0, pop(300, 170, 0.14, 0.04), 0.35)
k.ekle(3.0, pop(760, 520, 0.09, 0.025), 0.4)                         # Instagram mesajı
k.ekle(3.08, pop(900, 640, 0.08, 0.02), 0.3)
k.ekle(4.0, nefes(0.3, 900, 2600, 2.2), 0.22)                        # defter
k.ekle(4.15, kalem(0.55), 0.18)
for t in (5.45, 5.55, 5.65, 5.75):                                   # yığılır
    k.ekle(t, nefes(0.4, 1800, 500, 2.4), 0.2)

# Yığılma: tok vuruş, sonra sessizlik (6,0–6,6 sn yalnız vuruşun kuyruğu)
k.ekle(6.0, pop(150, 55, 0.5, 0.14), 1.0)
k.ekle(6.0, bas(55.0, 0.8), 0.5)

# Saat bir, isteyen dört: altta alçak, karanlık akor (La minör), tek tük tik
k.ekle(6.5, akor([110.0, 130.81, 164.81], 2.3, 0.6, 0.5), 0.32)
for t in (6.25, 6.75, 7.75, 8.75, 9.75):
    k.ekle(t, tik(2300, 0.02), 0.2)

# Soru: asılı akor (Re sus4), çözülmeden kesilir
k.ekle(8.6, nefes(0.4, 2200, 700, 2.8), 0.22)
k.ekle(8.8, akor([146.83, 196.0, 220.0, 293.66], 1.95, 0.5, 0.25), 0.5)

# İmza: perde, çözülen akor (Re majör), zil, şerit
k.ekle(10.7, nefes(0.75, 250, 1100, 3.6), 0.5)
k.ekle(10.85, akor([146.83, 185.0, 220.0, 293.66, 369.99], 1.65, 0.25, 0.9), 0.55)
k.ekle(11.05, zil([(987.8, 0.0), (1318.5, 0.11)], 1.3, 0.45), 0.3)
for i in range(5):
    k.ekle(11.3 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.22)

k.yaz(Path(__file__).with_name('efekt.wav'))
