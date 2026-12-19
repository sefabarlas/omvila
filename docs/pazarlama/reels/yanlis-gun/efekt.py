#!/usr/bin/env python3
"""yanlis-gun/video.html'in sesi; efekt.wav yazar. Seslendirme yok, ses üç katmandır:

1. Ortam: salon çalışıyor (kısık fön, makas); 0,3 sn'de kapı zili.
2. Olay sesleri: 0,7 sn'de "Randevum vardı" balonu, 1,6 sn'de 13:00'te Ece çıkar (sarsıntı), 2,6 sn'de yarının kartı
   kayarak gelir; 6,2–6,6 sn'de bugünün dolu blokları sırayla atar.
3. Ritim: başta hafif tik; "Bugün değil miydi?"de asılı soru akoru, "bugün yer yok"ta tok vuruş, soruda asılı akor,
   imzada çözülen akor.

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/yanlis-gun/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs yanlis-gun 12.5
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import ORAN, Karisim, akor, bas, fon, makas, nefes, pop, tel, tik, zil, zilcik  # noqa: E402

SURE = 12.5
k = Karisim(SURE)


def yumusat(ornek, giris, cikis):
    for i in range(len(ornek)):
        ornek[i] *= min(1.0, i / (giris * ORAN)) * min(1.0, (len(ornek) - i) / (cikis * ORAN))
    return ornek


# 1 · Ortam
k.ekle(0.0, yumusat(fon(10.6), 0.4, 1.2), 0.06)
for t in (0.9, 2.2, 4.6, 7.4):
    k.ekle(t, makas(), 0.08)
k.ekle(0.3, zil([(659.26, 0.0), (523.25, 0.32)], 1.4, 0.5), 0.34)     # kapı zili: iki nota

# 2 · Olaylar
k.ekle(0.7, pop(620, 430, 0.1, 0.03), 0.28)                          # balon
for i in range(4):                                                    # takvimde aranır
    k.ekle(1.2 + i * 0.1, tik(3000 - i * 200, 0.015), 0.12)
k.ekle(1.6, pop(260, 120, 0.28, 0.08), 0.5)                           # 13:00'te Ece var
k.ekle(1.6, bas(98.0, 0.5), 0.3)
k.ekle(2.55, nefes(0.45, 900, 2600, 2.4), 0.24)                       # yarının kartı kayar
k.ekle(3.0, pop(520, 380, 0.12, 0.04), 0.3)
k.ekle(3.0, zil([(1318.5, 0.0)], 0.6, 0.18), 0.12)
for i, t in enumerate((6.2, 6.4, 6.6)):                               # bugün dolu
    k.ekle(t, pop(300 + i * 40, 200 + i * 30, 0.14, 0.05), 0.32)
    k.ekle(t, tik(1400 + i * 200, 0.025), 0.18)

# 3 · Ritim ve akorlar
for j in range(6):                                                    # 0–2,6 sn
    k.ekle(j * 0.45, tik(2400 if j % 2 == 0 else 1900, 0.02), 0.14)
    k.ekle(j * 0.45, bas(110.0, 0.35), 0.16 + 0.02 * j)
for j in range(10):
    k.ekle(j * 0.225 + 0.1, zilcik(), 0.04 + 0.006 * j)
k.ekle(0.45, tel(220.0, 0.3), 0.05)
k.ekle(1.35, tel(246.94, 0.3), 0.06)

k.ekle(3.4, nefes(0.4, 2200, 700, 2.8), 0.2)                          # "Bugün değil miydi?"
k.ekle(3.6, akor([130.81, 164.81, 196.0, 246.94], 2.0, 0.3, 0.6), 0.34)
for t in (3.6, 4.0):
    k.ekle(t, tik(2300, 0.025), 0.22)

k.ekle(5.8, nefes(0.4, 2200, 700, 2.8), 0.22)                         # "Randevu yarın, bugün yer yok."
k.ekle(6.0, pop(150, 55, 0.5, 0.14), 0.85)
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
