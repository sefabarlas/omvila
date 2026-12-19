#!/usr/bin/env python3
"""tekrarlayan/video.html'in efektleri; efekt.wav yazar (seslendirmenin altında, kaydet.mjs karıştırır).

Telefon girişi; müşteri kartı vurgusu; "4 haftada bir"e dokunuş ve Tekrar vurgusu; sonraki tarihler rozeti ve alt
çubuk; iptal alt sayfası açılır, "Yalnız bu randevu" vurgusu; "Bu ve sonrakiler"e dokunuş ve vurgusu; kapanışta perde ve
çözülen akor. Anlar zaman.json'dan okunur (seslendirme 0,3 sn gecikmeli).
Kullanım: python3 docs/pazarlama/reels/tekrarlayan/efekt.py
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, akor, bas, nefes, pop, tik, zil  # noqa: E402

T = json.loads(Path(__file__).with_name('zaman.json').read_text(encoding='utf-8'))
k = Karisim(20.6)

k.ekle(T['s1'], nefes(0.6, 600, 2200, 2.4), 0.3)                # telefon girer
k.ekle(T['s1b'], pop(520, 720, 0.1, 0.03), 0.22)                # müşteri kartı
k.ekle(T['s1b'], bas(98.0, 0.6), 0.2)

k.ekle(T['dort'] - .2, tik(2600, 0.02), 0.42)                   # "4 haftada bir"e dokunuş
k.ekle(T['dort'] - .1, pop(560, 760, 0.1, 0.03), 0.26)          # Tekrar vurgusu
for i in range(3):                                              # sonraki tarihler
    k.ekle(T['sonraki'] + .35 + i * .12, tik(1700 + i * 160, 0.025), 0.2)
k.ekle(T['sonraki'] + .35, zil([(1318.5, 0.0), (1760.0, 0.09)], 0.7, 0.2), 0.18)

k.ekle(T['s3'] - .2, nefes(0.45, 700, 1800, 2.4), 0.22)         # iptal alt sayfası
k.ekle(T['s3'] + .5, pop(600, 800, 0.1, 0.03), 0.24)            # "Yalnız bu randevu"
k.ekle(T['birakirsa'], tik(2600, 0.02), 0.42)                   # "Bu ve sonrakiler"e dokunuş
k.ekle(T['bu'], pop(640, 860, 0.1, 0.03), 0.28)

k.ekle(T['s4'] - .1, nefes(0.75, 250, 1100, 3.6), 0.45)         # kapanış
k.ekle(T['s4'] + .1, akor([146.83, 185.0, 220.0, 293.66, 369.99], 2.4, 0.25, 1.2), 0.45)
for i in range(5):
    k.ekle(T['s4'] + .6 + i * .08 + .04, tik(1500 + i * 90, 0.025), 0.2)

k.yaz(Path(__file__).with_name('efekt.wav'))
