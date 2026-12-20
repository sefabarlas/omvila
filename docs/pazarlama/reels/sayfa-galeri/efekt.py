#!/usr/bin/env python3
"""sayfa-galeri/video.html'in efektleri; efekt.wav yazar (seslendirmenin altında). Anlar zaman.json'dan; uret.py'deki
ofsetlerle aynı: fotoğraflar s2+0,55'ten 0,45 sn arayla, kapak rengi dokunuşu kapak+0,3.
Kullanım: python3 docs/pazarlama/reels/sayfa-galeri/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs sayfa-galeri 18.8
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, akor, bas, nefes, pop, tik, zil  # noqa: E402

T = json.loads(Path(__file__).with_name('zaman.json').read_text(encoding='utf-8'))
k = Karisim(18.8)

k.ekle(T['s1'], nefes(0.6, 600, 2200, 2.4), 0.3)                # telefon girer
k.ekle(T['s1b'] + .2, bas(98.0, 0.6), 0.2)                      # boş yer

k.ekle(T['s2'] - .2, nefes(0.45, 700, 1800, 2.4), 0.2)          # ayar ekranı
for i in range(5):                                              # fotoğraflar
    k.ekle(T['s2'] + .55 + i * .45, tik(2400, 0.02), 0.34)
    k.ekle(T['s2'] + .7 + i * .45, pop(520 + i * 60, 720 + i * 60, 0.1, 0.03), 0.22)
k.ekle(T['sirala'], pop(600, 800, 0.1, 0.03), 0.22)
k.ekle(T['kapak'] + .3, tik(2600, 0.02), 0.42)                  # kapak rengi
k.ekle(T['kapak'] + .4, zil([(1318.5, 0.0), (1760.0, 0.09)], 0.7, 0.2), 0.16)

k.ekle(T['s3'] - .2, nefes(0.45, 700, 1800, 2.4), 0.22)         # müşterinin sayfası
k.ekle(T['s3'] + .3, pop(560, 760, 0.1, 0.03), 0.26)
k.ekle(T['s3b'] + .1, pop(640, 860, 0.1, 0.03), 0.26)

k.ekle(T['s4'] - .1, nefes(0.75, 250, 1100, 3.6), 0.45)         # kapanış
k.ekle(T['s4'] + .1, akor([146.83, 185.0, 220.0, 293.66, 369.99], 2.4, 0.25, 1.2), 0.45)
for i in range(5):
    k.ekle(T['omvila'] + .35 + i * .08 + .04, tik(1500 + i * 90, 0.025), 0.2)

k.yaz(Path(__file__).with_name('efekt.wav'))
