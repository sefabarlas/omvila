#!/usr/bin/env python3
"""son-dakika/video.html'in sesi; efekt.wav yazar. Seslendirme yok, ses üç katmandır:

1. Ortam: salon uğultusu (kısık fön, makas); 0,8 sn'de boya kasede karıştırılır.
2. Olay sesleri: 1,8 sn'de titreşim ve mesaj bildirimi; 3,0 sn'de blok sarsılır, 3,5'te boşalır.
3. Ritim: hazırlıkla yükselen bas ve tik; mesajda kesilir. Boş iki saat geçerken yalnız saat tiki ve alçak asılı ses;
   5,7 sn'de tok vuruş, soruda asılı akor, imzada çözülen akor.

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/son-dakika/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs son-dakika 12.5
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import ORAN, Karisim, akor, bas, fon, makas, nefes, pop, tel, tik, titresim, zil, zilcik  # noqa: E402

SURE = 12.5
k = Karisim(SURE)


def yumusat(ornek, giris, cikis):
    for i in range(len(ornek)):
        ornek[i] *= min(1.0, i / (giris * ORAN)) * min(1.0, (len(ornek) - i) / (cikis * ORAN))
    return ornek


# 1 · Ortam: salon çalışıyor (Ece'nin kesimi); mesajdan sonra kısılır
k.ekle(0.0, yumusat(fon(3.2), 0.4, 0.8), 0.1)
k.ekle(3.0, yumusat(fon(7.6), 0.8, 1.5), 0.04)
for t in (0.3, 1.2, 2.4):
    k.ekle(t, makas(), 0.1)
for i in range(6):                                          # boya kasede karıştırılır
    k.ekle(0.8 + i * 0.11, tik(900 + (i % 2) * 260, 0.035), 0.16)
k.ekle(0.8, pop(520, 380, 0.12, 0.04), 0.22)                # "Boya karıştırıldı"

# 2 · Mesaj
k.ekle(1.65, titresim(), 0.3)
k.ekle(1.8, zil([(1174.7, 0.0), (1568.0, 0.08)], 0.6, 0.16), 0.2)
k.ekle(1.8, pop(640, 440, 0.1, 0.03), 0.28)
k.ekle(3.0, pop(260, 110, 0.3, 0.09), 0.55)                 # blok sarsılır
k.ekle(3.0, bas(73.42, 0.6), 0.4)
k.ekle(3.5, nefes(0.5, 1800, 500, 2.4), 0.22)               # boşalır
k.ekle(3.7, pop(300, 200, 0.14, 0.05), 0.3)

# 3 · Ritim: hazırlıkta yükselir, mesajda kesilir
for j in range(4):                                          # 0–1,8 sn
    k.ekle(j * 0.45, bas(110.0, 0.4), 0.22 + 0.03 * j)
    k.ekle(j * 0.45 + 0.225, tik(2400, 0.02), 0.14)
for j in range(7):
    k.ekle(j * 0.225 + 0.1, zilcik(), 0.05 + 0.01 * j)
k.ekle(0.4, tel(220.0, 0.3), 0.06)
k.ekle(1.3, tel(246.94, 0.3), 0.07)

# Boş iki saat geçer: yalnız saat tiki ve alçak asılı ses
for t in (4.6, 5.0, 5.45, 5.85):
    k.ekle(t, tik(1800, 0.03), 0.26)
k.ekle(4.2, akor([98.0, 116.54, 146.83], 1.6, 0.6, 0.6), 0.2)

# İki saat boş kaldı
k.ekle(5.5, nefes(0.4, 2200, 700, 2.8), 0.22)
k.ekle(5.7, pop(150, 55, 0.5, 0.14), 0.85)
k.ekle(5.7, bas(55.0, 0.8), 0.45)
k.ekle(5.9, akor([110.0, 130.81, 164.81], 2.4, 0.5, 0.5), 0.3)
for t in (5.75, 6.2):
    k.ekle(t, tik(2300, 0.025), 0.24)

# Soru: asılı akor
k.ekle(8.4, nefes(0.4, 2200, 700, 2.8), 0.22)
k.ekle(8.65, akor([146.83, 196.0, 220.0, 293.66], 1.9, 0.5, 0.25), 0.48)

# İmza
k.ekle(10.6, nefes(0.75, 250, 1100, 3.6), 0.5)
k.ekle(10.75, akor([146.83, 185.0, 220.0, 293.66, 369.99], 1.7, 0.25, 0.9), 0.55)
k.ekle(10.95, zil([(987.8, 0.0), (1318.5, 0.11)], 1.3, 0.45), 0.3)
for i in range(5):
    k.ekle(11.2 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.22)

k.yaz(Path(__file__).with_name('efekt.wav'))
