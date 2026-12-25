#!/usr/bin/env python3
"""Açılıştan önce "Yakında" ile biten bir videonun "On dört gün ücretsiz deneyin" kapanışlı eşini kurar (plan § 5, Yeniden).

Yalnız kapanış değişir: video.html'deki "Yakında" yazısı "14 gün ücretsiz" olur; seslendirmenin son cümlesi
("Omvila. Yakında.") kesilir, yerine onay/ses.mp3'teki "Omvila. On dört gün ücretsiz deneyin." eklenir (aynı ses,
aynı ayar; yeni seslendirme gerekmez). Çıktı <ad>-deneyin/ klasörüdür (git dışında); görseller asıl klasörden okunur.

Kullanım: python3 docs/pazarlama/reels/ortak/yeniden.py <ad>
          node docs/pazarlama/reels/ortak/kaydet.mjs <ad>-deneyin <süre>
Açılış kampanyasında (31 Ocak 2027'ye kadar) paylaşılanlarda bunun yerine kampanya.py kullanılır (30 gün).
Önce asıl klasörde ses.mp3 ve (varsa) efekt.wav bulunmalı (efekt.py ile). Seslendirmesiz videoda (KES değeri None)
yalnız yazı değişir, efekt.wav olduğu gibi kalır.
"""
import re
import shutil
import subprocess
import sys
from pathlib import Path

REELS = Path(__file__).resolve().parent.parent

# Asıl seslendirmede "Omvila. Yakında." cümlesinden önceki sessizliğin ortası (sn; silencedetect -38 dB, 0,12 sn).
KES = {
    'kapora': 10.98,
    'bekleme': 10.47,
    'gece-randevu': 9.66,
    'telefondan': 10.93,
    'hatirlatma': 11.71,
    'tekrar-randevu': 10.05,
    'hediye-ceki': 9.89,
    'urun-stok': 7.90,
    'sadakat': 11.00,
    'daginik-gun': None,  # seslendirme yok (yalnız efekt): yalnız yazı değişir
}
# onay/ses.mp3'te "Omvila. On dört gün ücretsiz deneyin."in başı (önündeki sessizliğin sonuna 0,15 sn kala) ve sonu.
KAPANIS = ('onay', 11.62, 14.37)


def main(ad: str) -> None:
    kaynak, hedef = REELS / ad, REELS / f'{ad}-deneyin'
    if ad not in KES:
        sys.exit(f'{ad} için kesme noktası yok: KES sözlüğüne ekleyin.')
    hedef.mkdir(exist_ok=True)

    html = (kaynak / 'video.html').read_text(encoding='utf-8')
    if html.count('<strong>Yakında</strong>') != 1:
        sys.exit('video.html\'de tek bir "<strong>Yakında</strong>" bekleniyordu.')
    html = html.replace('<strong>Yakında</strong>', '<strong>14 gün ücretsiz</strong>')
    html = re.sub(r'(src|href)="gorseller/', rf'\1="../{ad}/gorseller/', html)
    (hedef / 'video.html').write_text(html, encoding='utf-8')
    if (kaynak / 'efekt.wav').exists():  # kapora gibi eski videolarda efekt yok
        shutil.copy(kaynak / 'efekt.wav', hedef / 'efekt.wav')

    if KES[ad] is None:
        print(hedef)
        return

    k_ad, k_bas, k_son = KAPANIS
    k_ses = REELS / k_ad / 'ses-asil.mp3'  # kampanya.py onay'ın asıl kaydını buraya alır
    if not k_ses.exists():
        k_ses = REELS / k_ad / 'ses.mp3'
    subprocess.run([
        'ffmpeg', '-loglevel', 'error', '-y',
        '-i', str(kaynak / 'ses.mp3'), '-i', str(k_ses),
        '-filter_complex',
        f'[0]atrim=0:{KES[ad]},asetpts=N/SR/TB[a];[1]atrim={k_bas}:{k_son},asetpts=N/SR/TB[b];[a][b]concat=n=2:v=0:a=1,aresample=44100,asetnsamples=n=1152:p=0',
        '-c:a', 'libmp3lame', '-b:a', '192k', str(hedef / 'ses.mp3'),
    ], check=True)
    print(hedef)


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else '')
