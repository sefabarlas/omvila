#!/usr/bin/env python3
"""surukle/video.html'in efektleri; efekt.wav yazar (seslendirmenin altında). Anlar zaman.json'dan; uret.py'deki
sürükleme yoluyla aynı ofsetler: tutma s+0,06, bırakma s2+2,0 / s3+1,5, dolu saatten dönüş s3b+1,25.
Kullanım: python3 docs/pazarlama/reels/surukle/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs surukle 20.6
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, akor, bas, nefes, pop, tik, zil  # noqa: E402

T = json.loads(Path(__file__).with_name('zaman.json').read_text(encoding='utf-8'))
k = Karisim(20.6)

k.ekle(T['s1'] + .2, nefes(0.6, 600, 2200, 2.4), 0.3)           # takvim girer
k.ekle(T['s1b'] + .1, pop(520, 720, 0.1, 0.03), 0.22)           # müşterinin sorusu
k.ekle(T['s1b'] + .1, bas(98.0, 0.6), 0.2)

k.ekle(T['s2'] + .06, tik(2400, 0.02), 0.4)                     # tut
k.ekle(T['s2'] + 1.2, nefes(0.8, 900, 2400, 2.4), 0.16)         # sürükle
k.ekle(T['s2'] + 2.0, pop(560, 760, 0.1, 0.03), 0.3)            # bırak
k.ekle(T['mesaj'], zil([(1318.5, 0.0), (1760.0, 0.09)], 0.7, 0.2), 0.18)   # müşteriye mesaj

k.ekle(T['s3'] + .2, tik(2400, 0.02), 0.4)                      # tut
k.ekle(T['s3'] + .7, nefes(0.8, 900, 2400, 2.4), 0.16)
k.ekle(T['s3'] + 1.5, pop(600, 800, 0.1, 0.03), 0.3)            # Zeynep 14:00

k.ekle(T['s3b'] + .1, tik(2400, 0.02), 0.4)                     # tut
k.ekle(T['s3b'] + .4, nefes(0.7, 900, 2400, 2.4), 0.16)
k.ekle(T['s3b'] + 1.25, bas(82.0, 0.5), 0.32)                   # dolu: geri döner
k.ekle(T['s3b'] + 1.25, tik(900, 0.05), 0.3)
k.ekle(T['s3b'] + 1.75, pop(500, 640, 0.1, 0.03), 0.22)
k.ekle(T['binmez'], pop(640, 860, 0.1, 0.03), 0.24)

k.ekle(T['s4'] - .1, nefes(0.75, 250, 1100, 3.6), 0.45)         # kapanış
k.ekle(T['s4'] + .1, akor([146.83, 185.0, 220.0, 293.66, 369.99], 2.4, 0.25, 1.2), 0.45)
for i in range(5):
    k.ekle(T['omvila'] + .35 + i * .08 + .04, tik(1500 + i * 90, 0.025), 0.2)

k.yaz(Path(__file__).with_name('efekt.wav'))
