#!/usr/bin/env python3
"""ozel-gun/video.html'in efektleri; efekt.wav yazar (seslendirmenin altında, kaydet.mjs karıştırır).

Telefon girişi; "Özel gün ekle"ye dokunuş, Kapalı sayfası açılır, ad ve Kapalı vurgusu, müşteri rozeti; "Özel saat"e
dokunuş, saat alanları vurgusu, ikinci rozet; listeye dönüş ve iki özel gün vurgusu; kapanışta perde ve çözülen akor.
Anlar zaman.json'dan okunur (seslendirme 0,3 sn gecikmeli).
Kullanım: python3 docs/pazarlama/reels/ozel-gun/efekt.py
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, akor, bas, nefes, pop, tik, zil  # noqa: E402

T = json.loads(Path(__file__).with_name('zaman.json').read_text(encoding='utf-8'))
k = Karisim(15.0)

k.ekle(T['s1'], nefes(0.6, 600, 2200, 2.4), 0.3)                # telefon girer
k.ekle(T['s1b'], bas(98.0, 0.6), 0.22)

k.ekle(T['s2'] + .1, tik(2600, 0.02), 0.42)                     # "Özel gün ekle"ye dokunuş
k.ekle(T['s2'] + .45, nefes(0.45, 700, 1800, 2.4), 0.22)        # Kapalı sayfası
k.ekle(T['s2'] + .8, pop(520, 720, 0.1, 0.03), 0.24)            # ad vurgusu
k.ekle(T['kapanir'], pop(560, 760, 0.1, 0.03), 0.26)            # Kapalı vurgusu
k.ekle(T['kapanir'] + .35, zil([(1318.5, 0.0), (1760.0, 0.09)], 0.7, 0.2), 0.2)   # müşteri rozeti

k.ekle(T['s3'] - .1, tik(2600, 0.02), 0.42)                     # "Özel saat"e dokunuş
k.ekle(T['s3'] + .2, pop(600, 800, 0.1, 0.03), 0.24)
k.ekle(T['saat'], pop(640, 860, 0.1, 0.03), 0.28)               # saat alanları
k.ekle(T['saat'] + .35, zil([(1174.7, 0.0), (1568.0, 0.09)], 0.7, 0.2), 0.18)    # ikinci rozet
k.ekle(T['liste'] - .15, nefes(0.4, 1400, 700, 2.2), 0.16)      # listeye dönüş
k.ekle(T['liste'] + .2, pop(560, 780, 0.1, 0.03), 0.24)

k.ekle(T['s4'] - .1, nefes(0.75, 250, 1100, 3.6), 0.45)         # kapanış
k.ekle(T['s4'] + .1, akor([146.83, 185.0, 220.0, 293.66, 369.99], 2.4, 0.25, 1.2), 0.45)
for i in range(5):
    k.ekle(T['s4'] + .6 + i * .08 + .04, tik(1500 + i * 90, 0.025), 0.2)

k.yaz(Path(__file__).with_name('efekt.wav'))
