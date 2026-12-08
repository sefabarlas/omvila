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
