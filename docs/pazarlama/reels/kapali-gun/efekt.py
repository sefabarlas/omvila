#!/usr/bin/env python3
"""kapali-gun/video.html'in sesi; efekt.wav yazar. Seslendirme yok, ses üç katmandır:

1. Ortam: salon kapalı, ev sessiz; alçak oda uğultusu (fön yerine kısık nefes), makas yok.
2. Olay sesleri: her bildirimde titreşim ve kısa pop (0,8 / 1,6 / 2,4 / 3,9 / 4,6 / 5,3 / 6,7 sn); 6,0 sn'de bütün liste
   sarsılır; 6,55 sn'de liste kayar, 21:30 mesajı düşer.
3. Ritim: başta hafif tik; "Telefon susmuyor"da asılı akor, "İzin günü, izin değil"de tok vuruş, soruda asılı akor,
   imzada çözülen akor.

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/kapali-gun/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs kapali-gun 12.5
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, akor, bas, nefes, pop, tel, tik, titresim, zil, zilcik  # noqa: E402

SURE = 12.5
k = Karisim(SURE)

# 1 · Ortam: sessiz ev
k.ekle(0.0, nefes(10.4, 180, 320, 0.6), 0.05)

# 2 · Olaylar: bildirimler
for i, t in enumerate((0.8, 1.6, 2.4, 3.9, 4.6, 5.3, 6.7)):
    k.ekle(t, titresim(0.32), 0.22 + 0.015 * i)
    k.ekle(t + 0.05, pop(640 - i * 20, 460 - i * 15, 0.1, 0.03), 0.24)
k.ekle(6.0, titresim(0.5), 0.34)                                      # liste sarsılır
k.ekle(6.55, nefes(0.4, 1400, 700, 2.2), 0.18)                        # liste kayar

# 3 · Ritim ve akorlar
for j in range(8):                                                    # 0–3,6 sn
    k.ekle(j * 0.45, tik(2400 if j % 2 == 0 else 1900, 0.02), 0.13)
    k.ekle(j * 0.45, bas(110.0, 0.35), 0.15 + 0.015 * j)
for j in range(14):
    k.ekle(j * 0.225 + 0.1, zilcik(), 0.035 + 0.004 * j)
k.ekle(0.45, tel(220.0, 0.3), 0.05)
k.ekle(1.35, tel(246.94, 0.3), 0.06)

k.ekle(3.4, nefes(0.4, 2200, 700, 2.8), 0.2)                          # "Telefon susmuyor."
k.ekle(3.6, akor([130.81, 164.81, 196.0, 246.94], 2.0, 0.3, 0.6), 0.32)
for t in (3.6, 4.0):
    k.ekle(t, tik(2300, 0.025), 0.22)

k.ekle(5.8, nefes(0.4, 2200, 700, 2.8), 0.22)                         # "İzin günü, izin değil."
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
