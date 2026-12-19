#!/usr/bin/env python3
"""fiyat-ne/video.html'in sesi; efekt.wav yazar. Seslendirme yok, ses üç katmandır:

1. Fön: işin kendisi. Her mesajda düğme sesiyle durur, cevap yazılınca yeniden çalışır; 4,8 sn'den sonra susar.
2. Olay sesleri: her mesajda bildirim; aralar kısaldıkça telaş artar.
3. Ritim: mesajlarla sıklaşan bas ve tik; 6,2 sn'de tok vuruş ve alçak akor, soruda asılı akor, imzada çözülen akor.

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/fiyat-ne/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs fiyat-ne 12.5
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import ORAN, Karisim, akor, bas, fon, makas, nefes, pop, tel, tik, zil, zilcik  # noqa: E402

SURE = 12.5
MESAJ = (0.8, 1.8, 2.7, 3.5, 4.2, 4.8)
DEVAM = (1.3, 2.3, 3.2, 4.0, 4.7)     # cevap yazılır, fön yeniden çalışır
k = Karisim(SURE)


def yumusat(ornek, giris, cikis):
    for i in range(len(ornek)):
        ornek[i] *= min(1.0, i / (giris * ORAN)) * min(1.0, (len(ornek) - i) / (cikis * ORAN))
    return ornek


def dugme():
    """Fön düğmesi: kısa, tok çıt."""
    return [a + 0.6 * b for a, b in zip(tik(900, 0.03), tik(1700, 0.03))]


# 1 · Fön: çalış, dur, çalış…
araliklar = [(0.0, MESAJ[0])] + [(d, m) for d, m in zip(DEVAM, MESAJ[1:])]
for bas_t, son_t in araliklar:
    k.ekle(bas_t, yumusat(fon(son_t - bas_t + 0.05), 0.12 if bas_t else 0.4, 0.05), 0.16)
for t in MESAJ:
    k.ekle(t, dugme(), 0.4)                                 # fön kapanır
for t in DEVAM:
    k.ekle(t, dugme(), 0.32)                                # fön açılır
    for i in range(4):                                      # cevap yazılır
        k.ekle(t - 0.42 + i * 0.09, tik(4200 + i * 150, 0.012), 0.1)
k.ekle(0.4, makas(), 0.12)

# 2 · Mesajlar
for i, t in enumerate(MESAJ):
    k.ekle(t, zil([(1174.7, 0.0), (1568.0, 0.08)], 0.55, 0.14), 0.16 + 0.02 * i)
    k.ekle(t, pop(600 + i * 40, 400 + i * 30, 0.1, 0.03), 0.26 + 0.03 * i)

# 3 · Ritim: her mesajla sıklaşır
for j in range(13):                                         # 0–6 sn, yarım saniyede bir tik
    k.ekle(j * 0.5, tik(2600 if j % 2 == 0 else 2000, 0.02), 0.18)
for i, t in enumerate(MESAJ):
    k.ekle(t, bas(110.0 if i < 3 else 98.0, 0.5), 0.26 + 0.04 * i)
for j in range(5, 12):                                      # 2,7 sn'den karşı vuruş
    k.ekle(j * 0.5 + 0.25, tel(220.0 if j < 8 else 196.0, 0.3), 0.06 + 0.012 * (j - 5))
for j in range(16, 25):                                     # 4,0 sn'den sekizlik zilcik
    k.ekle(j * 0.25, zilcik(), 0.08 + 0.01 * (j - 16))

# Yarıda kaldı, her şey susar
k.ekle(5.2, pop(240, 120, 0.25, 0.08), 0.4)
k.ekle(6.2, nefes(0.4, 2200, 700, 2.8), 0.25)
k.ekle(6.3, pop(150, 55, 0.5, 0.14), 0.9)
k.ekle(6.3, bas(55.0, 0.8), 0.45)
k.ekle(6.5, akor([110.0, 130.81, 164.81], 2.1, 0.5, 0.4), 0.3)
for t in (6.45, 6.9):
    k.ekle(t, tik(2300, 0.025), 0.25)

# Soru: asılı akor
k.ekle(8.5, nefes(0.4, 2200, 700, 2.8), 0.22)
k.ekle(8.75, akor([146.83, 196.0, 220.0, 293.66], 1.9, 0.5, 0.25), 0.48)

# İmza
k.ekle(10.6, nefes(0.75, 250, 1100, 3.6), 0.5)
k.ekle(10.75, akor([146.83, 185.0, 220.0, 293.66, 369.99], 1.7, 0.25, 0.9), 0.55)
k.ekle(10.95, zil([(987.8, 0.0), (1318.5, 0.11)], 1.3, 0.45), 0.3)
for i in range(5):
    k.ekle(11.2 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.22)

k.yaz(Path(__file__).with_name('efekt.wav'))
