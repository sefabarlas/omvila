#!/usr/bin/env python3
"""onay/video.html'in efektleri; efekt.wav yazar (seslendirmenin altında, kaydet.mjs karıştırır).

Talep kartları düşerken üç bildirim; telefon girişi; anahtara dokunuş ve açılma; Onayla'ya dokunuş, "Onaylandı" ve
müşteriye giden mesaj; kapanışta perde ve çözülen akor. Anlar zaman.json'dan okunur (seslendirme 0,3 sn gecikmeli).
Kullanım: python3 docs/pazarlama/reels/onay/efekt.py
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, akor, bas, nefes, pop, tik, zil  # noqa: E402

T = json.loads(Path(__file__).with_name('zaman.json').read_text(encoding='utf-8'))
k = Karisim(15.0)

for i, d in enumerate((.9, 1.6, 2.3)):                       # talepler düşer
    t = T['s1'] + d
    k.ekle(t, zil([(1174.7, 0.0), (1568.0, 0.08)], 0.5, 0.14), 0.18)
    k.ekle(t, pop(600 + i * 50, 420 + i * 40, 0.1, 0.03), 0.3)
k.ekle(T['s1b'], bas(98.0, 0.6), 0.25)

k.ekle(T['s2'] - .15, nefes(0.6, 600, 2200, 2.4), 0.3)          # telefon girer
k.ekle(T['dokun_anahtar'], tik(2600, 0.02), 0.45)               # anahtar
k.ekle(T['dokun_anahtar'] + .1, pop(500, 700, 0.12, 0.04), 0.35)

k.ekle(T['s3'] - .1, nefes(0.35, 1800, 900, 2.2), 0.18)         # ekran değişir
k.ekle(T['dokun_onayla'], tik(2400, 0.02), 0.45)                # Onayla
k.ekle(T['dokun_onayla'] + .25, zil([(1318.5, 0.0), (1760.0, 0.09)], 0.7, 0.2), 0.3)
k.ekle(T['dokun_onayla'] + .7, nefes(0.4, 900, 2600, 2.4), 0.25)  # mesaj gider
k.ekle(T['dokun_onayla'] + .95, pop(640, 460, 0.1, 0.03), 0.28)

k.ekle(T['s4'] - .1, nefes(0.75, 250, 1100, 3.6), 0.45)         # kapanış
k.ekle(T['s4'] + .1, akor([146.83, 185.0, 220.0, 293.66, 369.99], 2.4, 0.25, 1.2), 0.45)
for i in range(5):
    k.ekle(T['s4'] + .6 + i * .08 + .04, tik(1500 + i * 90, 0.025), 0.2)

k.yaz(Path(__file__).with_name('efekt.wav'))
