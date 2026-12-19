#!/usr/bin/env python3
"""gecen-sefer/video.html'in sesi; efekt.wav yazar. Seslendirme yok, ses üç katmandır:

1. Ortam: salon çalışıyor (kısık fön, makas).
2. Olay sesleri: 0,6 sn'de Melis'in balonu, 1,0 sn'de defter açılır ve sayfalar çevrilir, 2,0 sn'de 5 Ekim satırı
   bulunur, 2,4 sn'de "Yazılmamış"; 3,6 sn'de mesajlar gelir, 4,3 sn'de "renk" yazılır, 4,75 sn'de "Sonuç yok";
   6,1 sn'de boş satırlı kart, 6,7 sn'de Buse'nin balonu.
3. Ritim: başta hafif tik; her "yok"ta inen tok vuruş, "Kimse hatırlamıyor"da asılı akor, soruda asılı akor,
   imzada çözülen akor.

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/gecen-sefer/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs gecen-sefer 12.5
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
for t in (0.3, 3.1, 5.2, 8.0):
    k.ekle(t, makas(), 0.08)

# 2 · Olaylar
k.ekle(0.6, pop(620, 430, 0.1, 0.03), 0.28)                          # Melis'in balonu
k.ekle(1.0, nefes(0.3, 700, 2200, 2.0), 0.2)                          # defter açılır
for i in range(4):                                                    # sayfalar çevrilir
    k.ekle(1.25 + i * 0.16, nefes(0.12, 1800, 3600, 1.6), 0.14)
k.ekle(2.0, pop(260, 120, 0.28, 0.08), 0.45)                          # 5 Ekim, Melis
k.ekle(2.4, pop(200, 90, 0.3, 0.1), 0.5)                              # renk yazılmamış
k.ekle(2.4, bas(98.0, 0.5), 0.3)
k.ekle(3.55, nefes(0.45, 900, 2600, 2.4), 0.24)                       # mesajlar kayar
for i in range(4):                                                    # "renk" yazılır
    k.ekle(4.0 + i * 0.08, tik(3000 - i * 150, 0.015), 0.14)
k.ekle(4.75, pop(200, 90, 0.3, 0.1), 0.5)                             # sonuç yok
k.ekle(4.75, bas(87.3, 0.5), 0.32)
k.ekle(6.1, pop(420, 300, 0.14, 0.05), 0.28)                          # boş satırlı kart
k.ekle(6.7, pop(560, 400, 0.1, 0.03), 0.28)                           # Buse'nin balonu

# 3 · Ritim ve akorlar
for j in range(8):                                                    # 0–3,6 sn
    k.ekle(j * 0.45, tik(2400 if j % 2 == 0 else 1900, 0.02), 0.14)
    k.ekle(j * 0.45, bas(110.0, 0.35), 0.16 + 0.015 * j)
for j in range(14):
    k.ekle(j * 0.225 + 0.1, zilcik(), 0.04 + 0.004 * j)
k.ekle(0.45, tel(220.0, 0.3), 0.05)
k.ekle(1.35, tel(246.94, 0.3), 0.06)

k.ekle(3.4, nefes(0.4, 2200, 700, 2.8), 0.2)                          # "Defterde yok, mesajlarda yok."
k.ekle(3.6, akor([130.81, 164.81, 196.0], 2.0, 0.3, 0.6), 0.3)
for t in (3.6, 4.0):
    k.ekle(t, tik(2300, 0.025), 0.22)

k.ekle(5.8, nefes(0.4, 2200, 700, 2.8), 0.22)                         # "Kimse hatırlamıyor."
k.ekle(6.0, pop(150, 55, 0.5, 0.14), 0.8)
k.ekle(6.0, bas(55.0, 0.8), 0.45)
k.ekle(6.1, akor([110.0, 130.81, 164.81, 196.0], 2.3, 0.5, 0.5), 0.3)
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
