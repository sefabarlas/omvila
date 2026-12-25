#!/usr/bin/env python3
"""Açılış kampanyasında (26 Aralık 2026 – 31 Ocak 2027) paylaşılan videoların kapanış seslendirmesini kurar.

Her seslendirme "Omvila. <son cümle>" ile biter ("On dört gün ücretsiz deneyin." ya da "Yakında."). Son cümle kesilir,
yerine ortak/teklif-30gun.mp3 gelir: "Otuz bir Ocak'a kadar kaydolun, otuz gün ücretsiz kullanın." Kesme noktası son
cümleden önceki sessizliktir (silencedetect). Asıl kayıt <ad>/ses-asil.mp3 olarak saklanır; betik hep ondan okur,
tekrar çalıştırılabilir. Sesler git dışındadır.

YENIDEN listesindeki videolar açılıştan önce "Yakında" ile paylaşıldı: eşi <ad>-deneyin/ klasörüne kurulur (yeniden.py
gibi). 1 Şubat 2027'den sonra paylaşılanlar 14 günle kalır; onlar için yeniden.py kullanılır.

Kullanım: python3 docs/pazarlama/reels/ortak/kampanya.py <ad> [<ad> …]
          node docs/pazarlama/reels/ortak/kaydet.mjs <yazılan klasör> <yazılan süre>
"""
import re
import shutil
import subprocess
import sys
from pathlib import Path

REELS = Path(__file__).resolve().parent.parent
TEKLIF = Path(__file__).resolve().parent / 'teklif-30gun.mp3'
TEKLIF_SON = 3.95   # konuşmanın bittiği an (sn)
SES_GECIKME = 0.3   # video.html'lerdeki ses-gecikme
KUYRUK = 1.1        # cümleden sonra kapanışın ekranda kaldığı süre
KAPANIS = '<strong>31 Ocak’a kadar 30 gün ücretsiz</strong><br>omvila.com.tr'
YENIDEN = {'kapora', 'hatirlatma', 'gece-randevu', 'bekleme', 'telefondan', 'tekrar-randevu'}


def son_cumle(ses: Path) -> tuple[float, float]:
    """Son cümleden önceki sessizliğin başı ve sonu."""
    cikti = subprocess.run(['ffmpeg', '-hide_banner', '-i', str(ses), '-af', 'silencedetect=-38dB:d=0.12', '-f', 'null', '-'],
                           capture_output=True, text=True, check=True).stderr
    bas = [float(x) for x in re.findall(r'silence_start: (-?[\d.]+)', cikti)]
    son = [float(x) for x in re.findall(r'silence_end: ([\d.]+)', cikti)]
    return bas[-2], son[-2]


def kur(ad: str) -> None:
    kaynak = REELS / ad
    asil = kaynak / 'ses-asil.mp3'
    if not asil.exists():
        shutil.copy(kaynak / 'ses.mp3', asil)
    hedef = kaynak
    if ad in YENIDEN:
        hedef = REELS / f'{ad}-deneyin'
        hedef.mkdir(exist_ok=True)
        html = (kaynak / 'video.html').read_text(encoding='utf-8')
        eski = '<strong>Yakında</strong> · omvila.com.tr'
        if html.count(eski) != 1:
            sys.exit(f'{ad}: video.html\'de tek bir "{eski}" bekleniyordu.')
        html = re.sub(r'(src|href)="gorseller/', rf'\1="../{ad}/gorseller/', html.replace(eski, KAPANIS))
        (hedef / 'video.html').write_text(html, encoding='utf-8')
        if (kaynak / 'efekt.wav').exists():
            shutil.copy(kaynak / 'efekt.wav', hedef / 'efekt.wav')
    elif KAPANIS not in (kaynak / 'video.html').read_text(encoding='utf-8'):
        sys.exit(f'{ad}: video.html kapanışında kampanya metni yok.')

    bas, son = son_cumle(asil)
    kes = bas + min(0.12, (son - bas) / 2)
    subprocess.run([
        'ffmpeg', '-loglevel', 'error', '-y', '-i', str(asil), '-i', str(TEKLIF), '-filter_complex',
        f'[0:a]atrim=0:{kes:.3f},afade=t=out:st={kes - 0.05:.3f}:d=0.05[a];'
        f'[1:a]atrim=0:{TEKLIF_SON},adelay=delays={round(son * 1000)}:all=1[b];'
        '[a][b]amix=inputs=2:duration=longest:normalize=0[o]',
        '-map', '[o]', '-b:a', '192k', str(hedef / 'ses.mp3'),
    ], check=True)
    print(f'{hedef.name} {SES_GECIKME + son + TEKLIF_SON + KUYRUK:.1f}')


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    for ad in sys.argv[1:]:
        kur(ad)
