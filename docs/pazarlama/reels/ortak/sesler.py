"""Reels ses efektleri için ortak sentez araçları (lisans gerektirmez, yalnız standart kütüphane).

Bir videonun efekt.py'si bunları içe aktarır, kendi zaman çizelgesini kurar ve efekt.wav yazar:

    from sesler import Karisim, pop, nefes, tik, zil
    k = Karisim(9.0)
    k.ekle(0.20, pop(210, 95), 0.9)
    k.yaz(Path(__file__).with_name('efekt.wav'))
"""
import math
import random
import struct
import wave

ORAN = 48000
random.seed(7)


def zarf(n, atak, sonum):
    """Yumuşak atak, üstel sönüm."""
    a = max(1, int(atak * ORAN))
    return [(i / a if i < a else 1.0) * math.exp(-(i - a) / (sonum * ORAN) if i >= a else 0) for i in range(n)]


def pop(f0, f1, sure=0.16, sonum=0.05):
    """Perdesi düşen yumuşak 'pop'."""
    n = int(sure * ORAN)
    e = zarf(n, 0.004, sonum)
    faz, cikti = 0.0, []
    for i in range(n):
        f = f1 + (f0 - f1) * math.exp(-i / (0.03 * ORAN))
        faz += 2 * math.pi * f / ORAN
        cikti.append(math.sin(faz) * e[i])
    return cikti


def nefes(sure, f_bas, f_son, kazanc=1.0):
    """Süzgeçli gürültü süpürmesi ('fwip', geçiş, perde)."""
    n = int(sure * ORAN)
    cikti, y1, y2 = [], 0.0, 0.0
    for i in range(n):
        t = i / n
        f = f_bas + (f_son - f_bas) * t
        a = min(0.99, 2 * math.pi * f / ORAN)
        x = random.uniform(-1, 1)
        y1 += a * (x - y1)
        y2 += a * (y1 - y2)
        cikti.append(y2 * math.sin(math.pi * t) ** 2 * kazanc)
    return cikti


def tik(f=2400, sure=0.03):
    n = int(sure * ORAN)
    e = zarf(n, 0.0008, 0.006)
    return [math.sin(2 * math.pi * f * i / ORAN) * e[i] for i in range(n)]


def zil(notalar, sure=1.2, sonum=0.35):
    """Onay sesi: üst üste binen notalar [(Hz, gecikme_sn)], hafif ikinci harmonik."""
    n = int(sure * ORAN)
    cikti = [0.0] * n
    for k, (f, gecikme) in enumerate(notalar):
        d = int(gecikme * ORAN)
        e = zarf(n - d, 0.003, sonum)
        for i in range(n - d):
            t = i / ORAN
            cikti[d + i] += (math.sin(2 * math.pi * f * t) + 0.25 * math.sin(4 * math.pi * f * t)) * e[i] * (0.9 if k else 1.0)
    return cikti


# Tanıdık an serisinin katmanları (ortam, olay, ritim). Kendi üretecini kullanır; böylece
# yukarıdaki gürültü üreticilerinin sırası değişmez.
rnd = random.Random(11)


def bas(f, sure=0.45):
    """Yumuşak bas vuruşu: sinüs ve hafif üst harmonik, hızlı sönüm."""
    n = int(sure * ORAN)
    e = zarf(n, 0.006, 0.12)
    return [(math.sin(2 * math.pi * f * i / ORAN) + 0.3 * math.sin(4 * math.pi * f * i / ORAN)) * e[i] for i in range(n)]


def tel(f, sure=0.3):
    """Kısa, tok tel sesi (karşı vuruş)."""
    n = int(sure * ORAN)
    e = zarf(n, 0.003, 0.07)
    return [(math.sin(2 * math.pi * f * i / ORAN) + 0.5 * math.sin(2 * math.pi * 2.01 * f * i / ORAN) + 0.2 * math.sin(2 * math.pi * 3 * f * i / ORAN)) * e[i] for i in range(n)]


def zilcik(sure=0.06):
    """Hi-hat benzeri kısa parlak gürültü."""
    n = int(sure * ORAN)
    e = zarf(n, 0.001, 0.015)
    cikti, onceki = [], 0.0
    for i in range(n):
        x = rnd.uniform(-1, 1)
        cikti.append((x - onceki) * e[i])  # yüksek geçiren: parlaklık
        onceki = x
    return cikti


def akor(notalar, sure, atak=0.4, birak=0.8):
    """Yumuşak tutulan akor (pad): hafif titreşimli sinüsler, yavaş giriş ve çıkış."""
    n = int(sure * ORAN)
    a, b = int(atak * ORAN), int(birak * ORAN)
    cikti = [0.0] * n
    for f in notalar:
        for kay in (-0.6, 0.6):  # iki hafif kaymış ses: genişlik
            ff = f + kay
            for i in range(n):
                cikti[i] += math.sin(2 * math.pi * ff * i / ORAN)
    for i in range(n):
        g = min(1.0, i / a) * min(1.0, (n - i) / b)
        cikti[i] *= g / (2 * len(notalar))
    return cikti


def fon(sure):
    """Uzaktaki fön makinesi: süzgeçli gürültü ve motor tonu, yavaş dalgalanma."""
    n = int(sure * ORAN)
    cikti, y1, y2 = [], 0.0, 0.0
    a1, a2 = 2 * math.pi * 1800 / ORAN, 2 * math.pi * 300 / ORAN
    for i in range(n):
        x = rnd.uniform(-1, 1)
        y1 += a1 * (x - y1)
        y2 += a2 * (y1 - y2)
        motor = 0.25 * math.sin(2 * math.pi * 196 * i / ORAN) + 0.1 * math.sin(2 * math.pi * 392 * i / ORAN)
        dalga = 0.8 + 0.2 * math.sin(2 * math.pi * 0.4 * i / ORAN)
        cikti.append(((y1 - y2) * 2.2 + motor) * dalga)
    return cikti


def makas():
    """İki kısa metalik çıt."""
    cikti = [0.0] * int(0.2 * ORAN)
    for d in (0.0, 0.09):
        p = tik(5200, 0.025)
        q = tik(7300, 0.02)
        i0 = int(d * ORAN)
        for i, v in enumerate(p):
            cikti[i0 + i] += v
        for i, v in enumerate(q):
            cikti[i0 + i] += 0.6 * v
    return cikti


def titresim(sure=0.32):
    """Telefon titreşimi: 160 Hz uğultu, 25 Hz darbeli."""
    n = int(sure * ORAN)
    e = zarf(n, 0.01, 1.0)
    return [math.copysign(1, math.sin(2 * math.pi * 160 * i / ORAN)) * 0.35 * (0.6 + 0.4 * math.sin(2 * math.pi * 25 * i / ORAN)) * e[i] * min(1, (n - i) / (0.03 * ORAN)) for i in range(n)]


def kalem(sure=0.5):
    """Kâğıtta kalem: kısa süzgeçli gürültü vuruşları."""
    n = int(sure * ORAN)
    cikti, y = [], 0.0
    a = 2 * math.pi * 3500 / ORAN
    for i in range(n):
        x = rnd.uniform(-1, 1)
        y += a * (x - y)
        vurus = abs(math.sin(2 * math.pi * 7 * i / ORAN)) ** 3
        cikti.append((x - y) * vurus * min(1, (n - i) / (0.05 * ORAN)))
    return cikti


def yukselen(sure):
    """Yığılmadan önce yükselen gürültü (riser)."""
    n = int(sure * ORAN)
    cikti, y = [], 0.0
    for i in range(n):
        t = i / n
        a = 2 * math.pi * (400 + 5000 * t * t) / ORAN
        x = rnd.uniform(-1, 1)
        y += a * (x - y)
        cikti.append(y * t ** 2)
    return cikti


class Karisim:
    def __init__(self, sure):
        self.tampon = [0.0] * int(ORAN * sure)

    def ekle(self, baslangic, ornekler, kazanc=1.0):
        i0 = int(baslangic * ORAN)
        for i, v in enumerate(ornekler):
            if 0 <= i0 + i < len(self.tampon):
                self.tampon[i0 + i] += v * kazanc

    def yaz(self, yol, tepe_dbfs=-3):
        """Hafif yankı (oda hissi) ekler, tepeyi normalleştirir, mono 16 bit WAV yazar."""
        t = self.tampon
        for gecikme, kazanc in ((0.061, 0.22), (0.113, 0.14), (0.171, 0.08)):
            d = int(gecikme * ORAN)
            for i in range(len(t) - 1, d - 1, -1):
                t[i] += t[i - d] * kazanc
        olcek = 10 ** (tepe_dbfs / 20) / (max(abs(v) for v in t) or 1.0)
        with wave.open(str(yol), 'wb') as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(ORAN)
            w.writeframes(b''.join(struct.pack('<h', int(max(-1, min(1, v * olcek)) * 32767)) for v in t))
        print(yol)
