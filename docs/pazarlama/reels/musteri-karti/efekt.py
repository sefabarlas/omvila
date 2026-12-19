#!/usr/bin/env python3
"""musteri-karti/video.html'in efektleri; efekt.wav yazar (seslendirmenin altında, kaydet.mjs karıştırır).

Soru kartları düşer; telefon girişi; geçmişe dokunuş ve vurgu; ekran kayar (Not); Paketler sekmesine dokunuş; ziyaret
sayısı vurgusu; kapanışta perde ve çözülen akor. Anlar zaman.json'dan okunur (seslendirme 0,3 sn gecikmeli).
Kullanım: python3 docs/pazarlama/reels/musteri-karti/efekt.py
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, akor, bas, nefes, pop, tik, zil  # noqa: E402

T = json.loads(Path(__file__).with_name('zaman.json').read_text(encoding='utf-8'))
k = Karisim(15.0)

k.ekle(T['s1'] + .2, pop(620, 430, 0.1, 0.03), 0.26)           # Selin'in balonu
for i, d in enumerate((.7, 1.5, 2.2)):                         # soru kartları
    k.ekle(T['s1'] + d, pop(520 - i * 40, 360 - i * 30, 0.12, 0.04), 0.3)
k.ekle(T['s1b'], bas(98.0, 0.6), 0.22)

k.ekle(T['s2'] - .15, nefes(0.6, 600, 2200, 2.4), 0.3)          # telefon girer
k.ekle(T['hizmet'] - .25, tik(2600, 0.02), 0.42)               # geçmişe dokunuş
k.ekle(T['hizmet'], pop(500, 700, 0.12, 0.04), 0.3)
k.ekle(T['orada'], zil([(1318.5, 0.0), (1760.0, 0.09)], 0.7, 0.2), 0.22)

k.ekle(T['s3'], nefes(0.5, 1400, 700, 2.2), 0.2)                # ekran kayar, Not
k.ekle(T['s3'] + .5, pop(560, 760, 0.1, 0.03), 0.26)
k.ekle(T['paket'] - .2, tik(2400, 0.02), 0.42)                  # Paketler
k.ekle(T['paket'] + .2, pop(600, 800, 0.1, 0.03), 0.26)
k.ekle(T['ziyaret'] + .05, pop(640, 860, 0.1, 0.03), 0.26)      # ziyaret sayısı

k.ekle(T['s4'] - .1, nefes(0.75, 250, 1100, 3.6), 0.45)         # kapanış
k.ekle(T['s4'] + .1, akor([146.83, 185.0, 220.0, 293.66, 369.99], 2.4, 0.25, 1.2), 0.45)
for i in range(5):
    k.ekle(T['s4'] + .6 + i * .08 + .04, tik(1500 + i * 90, 0.025), 0.2)

k.yaz(Path(__file__).with_name('efekt.wav'))
