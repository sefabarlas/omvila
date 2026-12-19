#!/usr/bin/env python3
"""personel/video.html'in efektleri; efekt.wav yazar (seslendirmenin altında, kaydet.mjs karıştırır).

Telefon girişi ve ekip listesi vurgusu; Takvimim'e geçiş, başlık ve kolon vurgusu; Mert'e dokunuş, rol paneli açılır;
müşteri kartına geçiş, maskeli numara rozeti; kapanışta perde ve çözülen akor. Anlar zaman.json'dan okunur
(seslendirme 0,3 sn gecikmeli).
Kullanım: python3 docs/pazarlama/reels/personel/efekt.py
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, akor, bas, nefes, pop, tik, zil  # noqa: E402

T = json.loads(Path(__file__).with_name('zaman.json').read_text(encoding='utf-8'))
k = Karisim(15.0)

k.ekle(T['s1'], nefes(0.6, 600, 2200, 2.4), 0.3)                # telefon girer
k.ekle(T['s1'] + 1.3, pop(520, 720, 0.1, 0.03), 0.24)           # ekip vurgusu
k.ekle(T['s1b'], bas(98.0, 0.6), 0.22)

k.ekle(T['s2'] + .3, nefes(0.4, 1400, 700, 2.2), 0.18)          # Takvimim'e geçiş
k.ekle(T['yalniz'], pop(560, 760, 0.1, 0.03), 0.26)             # başlık vurgusu
k.ekle(T['takvim'] + .1, zil([(1318.5, 0.0), (1760.0, 0.09)], 0.7, 0.2), 0.2)

k.ekle(T['s3'] - .1, tik(2600, 0.02), 0.42)                     # Mert'e dokunuş
k.ekle(T['s3'] + .25, nefes(0.45, 700, 1800, 2.4), 0.22)        # rol paneli
k.ekle(T['s3'] + .8, pop(600, 800, 0.1, 0.03), 0.26)
k.ekle(T['musteri'] - .2, nefes(0.4, 1400, 700, 2.2), 0.16)     # müşteri kartı
k.ekle(T['numara'], pop(640, 860, 0.1, 0.03), 0.28)             # maskeli numara

k.ekle(T['s4'] - .1, nefes(0.75, 250, 1100, 3.6), 0.45)         # kapanış
k.ekle(T['s4'] + .1, akor([146.83, 185.0, 220.0, 293.66, 369.99], 2.4, 0.25, 1.2), 0.45)
for i in range(5):
    k.ekle(T['s4'] + .6 + i * .08 + .04, tik(1500 + i * 90, 0.025), 0.2)

k.yaz(Path(__file__).with_name('efekt.wav'))
