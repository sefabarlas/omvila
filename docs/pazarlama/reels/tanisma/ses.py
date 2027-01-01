#!/usr/bin/env python3
"""tanisma/ses.mp3'ü yayinda-uzun/ses.mp3'ten keser; yeni seslendirme gerekmez (sesler git dışındadır).

"Omvila artık yayında." ve kampanya cümlesi çıkar; ikisinin yerine sondaki tek "Omvila." girer. Kesme noktaları sessizliktedir
(silencedetect -38 dB, 0,12 sn). Kullanım: python3 docs/pazarlama/reels/tanisma/ses.py
"""
import subprocess
from pathlib import Path

BURASI = Path(__file__).resolve().parent
# (başı, sonu, yeni yeri): soru, "Omvila.", ürünün işleri, "Omvila." (sn; video 0,3 sn gecikmeyle çalar)
PARCALAR = [(0, 4.25, 0), (19.20, 19.88, 4.60), (6.10, 19.00, 8.30), (19.20, 19.88, 21.50)]

dallar = ''.join(
    f'[0:a]atrim={a}:{b},asetpts=N/SR/TB,afade=t=in:d=0.03,afade=t=out:st={b - a - 0.05:.3f}:d=0.05,'
    f'adelay={round(yer * 1000)}:all=1[p{i}];' for i, (a, b, yer) in enumerate(PARCALAR))
etiket = ''.join(f'[p{i}]' for i in range(len(PARCALAR)))
subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', '-i', str(BURASI.parent / 'yayinda-uzun/ses.mp3'), '-filter_complex',
                f'{dallar}{etiket}amix=inputs={len(PARCALAR)}:duration=longest:normalize=0[o]',
                '-map', '[o]', '-b:a', '192k', str(BURASI / 'ses.mp3')], check=True)
