#!/usr/bin/env python3
"""Backend testlerinin bir parçasını koşar (ci.yml `api-test` işi; docs/standartlar/test-stratejisi.md).

Süre neredeyse tamamen Omvila.Api.IntegrationTests'tedir: testleri tek veritabanını paylaşır ve sırayla koşar.
Bu yüzden o projenin test metotları süreçlere bölünür (her sürecin kendi Testcontainers veritabanı olur); öteki test
projeleri bölünmeden tek öğe olarak bir sürece girer.

- Metot listesi derlenmiş testten okunur (`-list full/json`), öteki projeler api/tests/ altından bulunur: yeni test
  veya proje kendiliğinden bir parçaya girer, elle tutulan liste yoktur.
- Dağıtım yalnız (liste, toplam, süreç) girdisine bağlıdır; bütün parçalar aynı sonucu hesaplar, her öğe tam bir
  sürece düşer.
- Koşan metotlar rapordan okunur; atanan bir metot veya proje koşmadıysa parça düşer.

Kullanım (önce `dotnet build Omvila.slnx`):
  python3 scripts/api_test_parcasi.py --parca 0 --toplam 1 --surec 4   # bütün testler, dört süreçte
"""

from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys
import time
import xml.etree.ElementTree as ET
from collections import Counter
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

API = Path(__file__).resolve().parent.parent / "api"
BOLUNEN = "Omvila.Api.IntegrationTests"
DIGER = "(öteki test projeleri)"
# Yalnız dengeleme içindir, birim sıradan bir entegrasyon testi (ölçüm 2026-12-29). Eksik veya eski değer test
# atlatmaz, yalnız parçaların süresini açar.
DIGER_YUKU = 30
AGIR_SINIFLAR = {f"{BOLUNEN}.DemoSeedTests": 4}


def dll(proje: str) -> Path:
    return API / "tests" / proje / "bin/Debug/net10.0" / f"{proje}.dll"


def projeler() -> list[str]:
    adlar = sorted(p.stem for p in (API / "tests").glob("*/*Tests.csproj"))
    eksik = [ad for ad in adlar if not dll(ad).is_file()]
    if BOLUNEN not in adlar or eksik:
        sys.exit(f"Derlenmiş test bulunamadı: {', '.join(eksik) or BOLUNEN}")
    return adlar


def metotlar() -> dict[str, int]:
    """Bölünen projenin test metotları ve dengeleme ağırlıkları."""
    cikti = subprocess.run(
        ["dotnet", str(dll(BOLUNEN)), "-list", "full/json"], cwd=API, check=True, capture_output=True, text=True
    ).stdout
    return {f"{t['Class']}.{t['Method']}": AGIR_SINIFLAR.get(t["Class"], 1) for t in json.loads(cikti)}


def dagit(agirlik: dict[str, int], adet: int) -> list[list[str]]:
    """Ağırdan hafife, her öğe o an en hafif öbeğe. Eşitlikte ad ve sıra belirler; sonuç her makinede aynıdır."""
    obekler: list[list[str]] = [[] for _ in range(adet)]
    yuk = [0] * adet
    for ad in sorted(agirlik, key=lambda a: (-agirlik[a], a)):
        hedef = yuk.index(min(yuk))
        obekler[hedef].append(ad)
        yuk[hedef] += agirlik[ad]
    return obekler


def kos(komut: list[str], sonuc: Path) -> tuple[bool, str, Counter[str], set[str]]:
    """dotnet test'i koşar; (geçti mi, çıktı, metot başına koşan test, koşan projeler)."""
    surec = subprocess.run(
        ["dotnet", "test", *komut, "--results-directory", str(sonuc), "--results-directory-layout", "per-module",
         "--report-xunit-xml", "--no-progress"],
        cwd=API, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
    )  # fmt: skip
    kosan: Counter[str] = Counter()
    kosan_projeler = set()
    for rapor in sonuc.rglob("*.xml"):
        for derleme in ET.parse(rapor).getroot().iter("assembly"):
            testler = Counter(f"{t.get('type')}.{t.get('method')}" for t in derleme.iter("test"))
            kosan += testler
            if testler:
                kosan_projeler.add(Path(derleme.get("name", "")).stem)
    return surec.returncode == 0, surec.stdout, kosan, kosan_projeler


def obegi_kos(obek: list[str], sonuc: Path) -> tuple[bool, str, int]:
    gecti, cikti, toplam = True, "", 0
    if DIGER in obek:
        beklenen = {p for p in projeler() if p != BOLUNEN}
        moduller = ";".join(str(dll(p).relative_to(API)) for p in sorted(beklenen))
        tamam, metin, kosan, kosan_projeler = kos(["--test-modules", moduller], sonuc / "diger")
        gecti, cikti, toplam = tamam, metin, sum(kosan.values())
        if eksik := beklenen - kosan_projeler:
            gecti, cikti = False, cikti + f"\nKoşmayan proje: {', '.join(sorted(eksik))}\n"
    if atanan := {m for m in obek if m != DIGER}:
        komut = ["--test-modules", str(dll(BOLUNEN).relative_to(API)), "--filter-method", *sorted(atanan)]
        tamam, metin, kosan, _ = kos(komut, sonuc / "bolunen")
        gecti, cikti, toplam = gecti and tamam, cikti + metin, toplam + sum(kosan.values())
        if fark := atanan ^ set(kosan):
            gecti, cikti = False, cikti + f"\nAtanan ile koşan metotlar farklı: {', '.join(sorted(fark))}\n"
    return gecti, cikti, toplam


def main() -> int:
    ayrac = argparse.ArgumentParser(description="Backend testlerinin bir parçasını koşar.")
    ayrac.add_argument("--parca", type=int, required=True, help="0'dan başlayan parça sırası")
    ayrac.add_argument("--toplam", type=int, required=True, help="parça sayısı")
    ayrac.add_argument("--surec", type=int, default=1, help="parça başına yan yana süreç")
    ayrac.add_argument("--sonuc", type=Path, default=API / "artifacts/test-parcalari")
    secenek = ayrac.parse_args()
    if not 0 <= secenek.parca < secenek.toplam or secenek.surec < 1:
        ayrac.error("0 <= parca < toplam ve surec >= 1 olmalı")

    projeler()
    obekler = dagit({**metotlar(), DIGER: DIGER_YUKU}, secenek.toplam * secenek.surec)
    benim = [o for o in obekler[secenek.parca :: secenek.toplam] if o]
    shutil.rmtree(secenek.sonuc, ignore_errors=True)

    hepsi_gecti, toplam, satirlar = True, 0, []
    basla = time.monotonic()
    with ThreadPoolExecutor(len(benim) or 1) as havuz:
        isler = {havuz.submit(obegi_kos, o, (secenek.sonuc / str(i)).resolve()): (i, o) for i, o in enumerate(benim)}
        for is_ in as_completed(isler):
            sira, obek = isler[is_]
            gecti, cikti, adet = is_.result()
            sure = round(time.monotonic() - basla)
            satir = f"Süreç {sira}: {adet} test, {len(obek)} öğe, {sure} sn, {'geçti' if gecti else 'DÜŞTÜ'}"
            print(f"::group::{satir}\n{cikti}\n::endgroup::" if gecti else f"{cikti}\n{satir}", flush=True)
            hepsi_gecti, toplam = hepsi_gecti and gecti, toplam + adet
            satirlar.append(satir)

    ozet = "\n".join([*sorted(satirlar), f"Parça {secenek.parca + 1}/{secenek.toplam} toplamı: {toplam} test"])
    print(ozet)
    if hedef := os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(hedef, "a", encoding="utf-8") as dosya:
            dosya.write("\n".join(f"- {s}" for s in ozet.splitlines()) + "\n")
    return 0 if hepsi_gecti else 1


if __name__ == "__main__":
    sys.exit(main())
