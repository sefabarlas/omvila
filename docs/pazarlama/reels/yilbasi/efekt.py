#!/usr/bin/env python3
"""yilbasi/video.html'in sesi; efekt.wav yazar. Seslendirme yok; ses efekt ve Jingle Bells nakaratından oluşur (sentez, lisans gerekmez):

0–3 sn: saniyede bir saat tiki (her biri biraz daha güçlü), altta kısık müzik kutusu ve yükselen gerilim.
3,0 sn: gece yarısı. Tok vuruş, kâğıt yırtılır, ışıltılarda çın sesleri.
3,4–9 sn: Jingle Bells nakaratı (Re majör, 120 vuruş/dk): kızak çıngırağı sekizlik, çan tınısında melodi,
altta bas ve yumuşak akorlar (Re, Re, Re–La7, Re); 7,4 sn'de Re majörde çözülür ve imzaya kadar tınlar.
Kendi motifimizle olan seçilmeyen sürüm: efekt.py ozgun.

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/yilbasi/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs yilbasi 9
"""
import math
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import ORAN, Karisim, akor, bas, nefes, pop, tik, yukselen, zil  # noqa: E402

SURE = 9.0
BAS_T = 3.4          # melodinin başladığı an
SEKIZLIK = 0.25      # 120 vuruş/dk
k = Karisim(SURE)
rnd = random.Random(2027)

NOTA = {'D5': 587.33, 'E5': 659.26, 'F#5': 739.99, 'G5': 783.99, 'A5': 880.0, 'B5': 987.77, 'D6': 1174.66,
        'A4': 440.0, 'F#4': 369.99, 'D4': 293.66}


def can(f, sure=0.9, sonum=0.32):
    """Çan / çelesta tınısı: temel ses ve iki çan üst sesi, hızlı atak, üstel sönüm."""
    n = int(sure * ORAN)
    cikti = []
    for i in range(n):
        t = i / ORAN
        e = min(1.0, i / (0.002 * ORAN)) * math.exp(-t / sonum)
        cikti.append((math.sin(2 * math.pi * f * t) + 0.28 * math.sin(2 * math.pi * 3.0 * f * t) * math.exp(-t / 0.08)
                      + 0.12 * math.sin(2 * math.pi * 4.2 * f * t) * math.exp(-t / 0.05)) * e)
    return cikti


def cingirak(sure=0.16):
    """Kızak çıngırağı: birkaç yüksek metalik kısmi ses ve kısa parlak gürültü."""
    n = int(sure * ORAN)
    kismiler = [(rnd.uniform(5200, 9000), rnd.uniform(0.3, 1.0)) for _ in range(5)]
    cikti, onceki = [], 0.0
    for i in range(n):
        t = i / ORAN
        e = min(1.0, i / (0.001 * ORAN)) * math.exp(-t / 0.035)
        x = rnd.uniform(-1, 1)
        g = x - onceki
        onceki = x
        cikti.append((sum(a * math.sin(2 * math.pi * f * t) for f, a in kismiler) * 0.25 + g * 0.6) * e)
    return cikti


# 0–3 sn: son saniyeler
for i, t in enumerate((0.0, 1.0, 2.0)):
    k.ekle(t, tik(2200, 0.03), 0.3 + 0.12 * i)
    k.ekle(t + 0.5, tik(1700, 0.02), 0.14 + 0.05 * i)
for i, n in enumerate(['A5', 'F#5', 'D5', 'F#5', 'A5', 'B5']):      # müzik kutusu, kısık
    k.ekle(0.25 + i * 0.5, can(NOTA[n], 0.8, 0.4), 0.07)
k.ekle(0.0, akor([110.0, 146.83, 164.81], 3.1, 0.8, 0.15), 0.16)
k.ekle(1.4, yukselen(1.6), 0.32)

# 3,0 sn: gece yarısı
k.ekle(3.0, pop(150, 55, 0.5, 0.14), 0.8)
k.ekle(3.0, bas(73.42, 0.9), 0.5)
k.ekle(3.05, nefes(0.35, 3200, 1400, 2.6), 0.4)                     # kâğıt yırtılır
for i in range(7):
    k.ekle(3.05 + i * 0.035 + rnd.uniform(0, 0.015), tik(rnd.uniform(2500, 4200), 0.01), 0.14)
k.ekle(3.1, nefes(0.7, 2400, 600, 2.8), 0.22)                       # yaprak uçar
for i in range(7):                                                   # ışıltılar
    f = rnd.choice([1174.7, 1318.5, 1480.0, 1760.0, 2349.3])
    k.ekle(3.45 + i * 0.09 + rnd.uniform(0, 0.04), zil([(f, 0.0)], 0.5, 0.12), 0.05)

# 3,4–9 sn: melodi. Varsayılan (paylaşılan): Jingle Bells nakaratı (J. Pierpont, 1857; kamu
# malı beste, kayıt burada sentezlenir). "ozgun" ile: kendi motifimiz. Nakarat dört ölçü, her vuruş bir sekizlik süresinde (0,25 sn).
JINGLE = 'ozgun' not in sys.argv[1:]
if JINGLE:
    nakarat = [('F#5', 1), ('F#5', 1), ('F#5', 2), ('F#5', 1), ('F#5', 1), ('F#5', 2),
               ('F#5', 1), ('A5', 1), ('D5', 1.5), ('E5', 0.5), ('F#5', 4)]
    t = BAS_T
    for i, (n, d) in enumerate(nakarat):
        k.ekle(t, can(NOTA[n], 0.35 + d * 0.3, 0.18 + d * 0.1), 0.34 if i in (0, 3, 6, 10) else 0.27)
        t += d * SEKIZLIK
else:
    motif = ['D5', 'F#5', 'A5', 'F#5', 'B5', 'A5', 'F#5', 'D5',
             'E5', 'F#5', 'G5', 'A5', 'F#5', 'E5', 'D5', None]
    for i, n in enumerate(motif):
        if n:
            k.ekle(BAS_T + i * SEKIZLIK, can(NOTA[n]), 0.34 if i % 2 == 0 else 0.26)
son = BAS_T + 16 * SEKIZLIK                                          # 7,4 sn: çözülüş
for n, g in (('D5', 0.3), ('F#5', 0.2), ('A5', 0.2), ('D6', 0.24)):
    k.ekle(son, can(NOTA[n], 1.6, 0.6), g)

# Çıngırak: sekizlik, vuruşlarda daha güçlü; çözülüşte sallanarak söner
for i in range(16):
    k.ekle(BAS_T + i * SEKIZLIK, cingirak(), 0.2 if i % 2 == 0 else 0.12)
for i in range(6):
    k.ekle(son + i * 0.06, cingirak(0.12), 0.16 * (1 - i / 6))

# Bas ve akorlar: (an, süre, bas, akor)
RE = (73.42, [146.83, 185.0, 220.0])
if JINGLE:                                  # Re, Re, Re–La7, Re
    LA7 = (55.0, [110.0, 138.59, 164.81, 196.0])
    uyum = [(3.4, 1.0, *RE), (4.4, 1.0, *RE), (5.4, 0.5, *RE), (5.9, 0.5, *LA7), (6.4, 1.0, *RE)]
else:                                       # Re, Si minör, Mi minör, La
    uyum = [(3.4, 1.0, *RE), (4.4, 1.0, 61.74, [123.47, 146.83, 185.0]),
            (5.4, 1.0, 82.41, [164.81, 196.0, 246.94]), (6.4, 1.0, 55.0, [110.0, 138.59, 164.81])]
for t, d, b, ak in uyum:
    k.ekle(t, bas(b * 2, 0.5), 0.32)
    if d >= 1.0:
        k.ekle(t + 0.5, bas(b * 2, 0.35), 0.18)
    k.ekle(t, akor(ak, d, 0.05, 0.3 * d), 0.14)
k.ekle(son, bas(146.83, 1.2), 0.32)
k.ekle(son, akor([146.83, 185.0, 220.0, 293.66], 1.6, 0.05, 1.0), 0.2)

# Dilek ve imza: tikler müziğin altında kısık
for t in (4.6, 5.0, 5.4):
    k.ekle(t, tik(2600, 0.02), 0.1)
for i in range(5):
    k.ekle(6.7 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.02), 0.12)

k.yaz(Path(__file__).with_name('efekt.wav'))
