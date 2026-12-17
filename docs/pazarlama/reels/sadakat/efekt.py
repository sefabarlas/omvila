#!/usr/bin/env python3
"""sadakat/video.html'in ses efektleri; efekt.wav yazar (seslendirme ses.mp3'ün altında kısık çalar).

Anlar video.html'deki animation-delay değerleriyle aynıdır; biri değişirse burası da değişir.
Kullanım: python3 docs/pazarlama/reels/sadakat/efekt.py && node docs/pazarlama/reels/ortak/kaydet.mjs sadakat 14
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / 'ortak'))
from sesler import Karisim, nefes, pop, tik, zil  # noqa: E402

k = Karisim(14)
k.ekle(0.55, nefes(0.5, 700, 2000, 2.6), 0.3)           # kâğıt kart gelir
for n in range(6):                                      # damgalar basılır
    k.ekle(0.85 + n * 0.12, pop(300, 160, 0.08, 0.02), 0.45)
k.ekle(2.05, nefes(0.6, 1800, 500, 2.6), 0.45)          # kart uçar
k.ekle(2.45, pop(260, 140, 0.2, 0.06), 0.6)             # soru işareti
k.ekle(2.95, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(3.10, nefes(0.9, 250, 1100, 3.6), 0.5)           # telefon girer
k.ekle(5.00, pop(420, 260, 0.16, 0.05), 0.5)            # Randevu tamamlandı
k.ekle(5.95, pop(300, 160, 0.12, 0.03), 0.6)            # damga
k.ekle(5.98, tik(2400, 0.02), 0.4)
k.ekle(6.45, nefes(0.45, 2200, 700, 2.8), 0.35)         # sahne kalkar
k.ekle(6.80, nefes(0.85, 250, 1100, 3.6), 0.45)         # İşletme telefonu
k.ekle(7.95, tik(3200, 0.02), 0.5)                      # hediye anahtarı
k.ekle(7.98, pop(380, 220, 0.12, 0.03), 0.6)
k.ekle(9.10, nefes(0.85, 250, 1100, 3.6), 0.45)         # müşteri telefonu
k.ekle(9.55, pop(420, 260, 0.16, 0.05), 0.4)           # Müşterinin telefonu
k.ekle(11.10, nefes(0.75, 250, 1100, 3.6), 0.55)        # perde
for i in range(5):                                      # şerit
    k.ekle(11.9 + i * 0.08 + 0.04, tik(1500 + i * 90, 0.025), 0.25)
k.ekle(12.30, zil([(987.8, 0.0), (1318.5, 0.11)], 1.4, 0.5), 0.3)  # Yakında: Si5 → Mi6
k.yaz(Path(__file__).with_name('efekt.wav'))
