#!/usr/bin/env python3
"""Bitmiş pazarlama ve satış dosyalarını Google Drive'daki OMVILA klasörüne koyar (kural: AGENTS.md).

    python3 docs/pazarlama/drive-aktar.py          # ne yapılacağını gösterir, yazmaz
    python3 docs/pazarlama/drive-aktar.py --yaz    # aktarır

Drive masaüstü uygulaması kurulu ve OMVILA klasörü "Drive'ım" altında olmalı. Klasör kendiliğinden bulunur; birden
çok hesap varsa OMVILA_DRIVE ile yolu verilir. Aktarım tek yönlüdür ve Drive'dan hiçbir şey silmez.
"""
import filecmp
import os
import shutil
import sys
from pathlib import Path

KAYNAK = Path(__file__).resolve().parent
TAKIP = "salon-takip.xlsx"
GONDERI = ("bilgi-", "sablon-", "soru-")


def drive_koku() -> Path:
    if verilen := os.environ.get("OMVILA_DRIVE"):
        kok = Path(verilen).expanduser()
        if not kok.is_dir():
            sys.exit(f"OMVILA_DRIVE klasörü yok: {kok}")
        return kok
    bulunan = sorted((Path.home() / "Library/CloudStorage").glob("GoogleDrive-*/*/OMVILA"))
    if not bulunan:
        sys.exit("Drive'daki OMVILA klasörü bulunamadı. Drive masaüstü uygulaması kurulu ve oturum açık mı?")
    if len(bulunan) > 1:
        sys.exit("Birden çok OMVILA klasörü var; OMVILA_DRIVE ile birini seçin:\n" + "\n".join(map(str, bulunan)))
    return bulunan[0]


def eslesmeler() -> list[tuple[Path, str]]:
    """(kaynak dosya, Drive'daki göreli yol). Deneme klasörleri ve ara dosyalar (ses, efekt) aktarılmaz."""
    liste: list[tuple[Path, str]] = []
    for klasor in sorted(p for p in (KAYNAK / "reels").iterdir() if p.is_dir()):
        ad = klasor.name
        if ad.endswith("-deneyin") or ad == "ortak":
            continue
        if ad == "one-cikanlar":
            liste += [(p, f"Pazarlama/Reels/Öne Çıkanlar/{p.name}") for p in sorted(klasor.glob("*.png"))]
            continue
        if (video := klasor / f"{ad}.mp4").exists():
            liste.append((video, f"Pazarlama/Reels/{ad}.mp4"))
            if (kapak := klasor / "kapak.png").exists():
                liste.append((kapak, f"Pazarlama/Reels/Kapaklar/{ad}.png"))
        if ad.startswith(GONDERI) or ad == "yilbasi":
            sayfalar = sorted(klasor.glob("[0-9][0-9].png"))
            liste += [(p, f"Pazarlama/Gönderiler/{ad}/{p.name}") for p in sayfalar]
    for yol in (
        "salon-sunumu/OMVILA-salon-sunumu.pdf",
        "satis-gorusmesi/OMVILA-satis-gorusmesi.pdf",
        "satis-gorusmesi/takip-metinleri.md",
    ):
        if (dosya := KAYNAK / yol).exists():
            liste.append((dosya, f"Satış/Belgeler/{dosya.name}"))
    return liste


def takip_tasi(kok: Path, yaz: bool) -> None:
    """Takip tablosunun aslı Drive'dadır: yalnız orada yoksa bir kez taşınır, var olanın üstüne asla yazılmaz."""
    yerel, hedef = KAYNAK / "satis-gorusmesi" / TAKIP, kok / "Satış/Salon takibi" / TAKIP
    if not yerel.exists():
        return
    if hedef.exists():
        print(f"UYARI: {TAKIP} Drive'da zaten var, dokunulmadı. Yereldeki kopyayı kontrol edip silin.")
        return
    print(f"taşı   Satış/Salon takibi/{TAKIP}")
    if yaz:
        hedef.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(yerel, hedef)
        if not filecmp.cmp(yerel, hedef, shallow=False):
            sys.exit(f"{TAKIP} doğrulanamadı; yereldeki dosya duruyor.")
        yerel.unlink()


def main() -> None:
    if sys.argv[1:] not in ([], ["--yaz"]):
        sys.exit(__doc__)
    yaz = "--yaz" in sys.argv
    kok = drive_koku()
    yeni = guncel = ayni = 0
    for kaynak, goreli in eslesmeler():
        hedef = kok / goreli
        if hedef.exists() and filecmp.cmp(kaynak, hedef, shallow=False):
            ayni += 1
            continue
        if hedef.exists():
            guncel += 1
            print(f"güncelle {goreli}")
        else:
            yeni += 1
            print(f"ekle   {goreli}")
        if yaz:
            hedef.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(kaynak, hedef)
    takip_tasi(kok, yaz)
    print(f"{'Aktarıldı' if yaz else 'Aktarılacak'}: {yeni} yeni, {guncel} güncel; {ayni} dosya aynı.")
    if not yaz:
        print("Yazmak için: --yaz")


if __name__ == "__main__":
    main()
