#!/usr/bin/env python3
"""Kök alan adının yol listesi denetimi (ürün sahibi kararı 2026-12-19, KARAR-GUNLUGU).

Tanıtım sitesi ve rezervasyon sayfası omvila.com.tr'yi paylaşır: kenardaki Caddy tanıtım sitesinin yollarını tek tek
sayar, geri kalan her yol rezervasyona (salon adresi /{slug}) gider. Tanıtım sitesine yeni üst düzey yol eklenip
aşağıdaki yerlerden biri unutulursa ya sayfa rezervasyona düşer ya da bir salon o adı alıp sayfayı gölgeler. Betik
tanıtım sitesinin üst düzey yollarını web/tanitim'den çıkarır ve şunları denetler:

- deploy/production/Caddyfile ve deploy/staging/Caddyfile: `@tanitim path …` satırı her yolu kapsar, ikisi aynıdır.
- api/…/Tenancy/Domain/Slug.cs: her bölüm ayrılmış salon adıdır.
- web/rezervasyon/src/lib/app-links.ts ve mobile/musteri/…/brand_link.dart: siteSegments listesi bölümlerle aynıdır
  (uygulama bu yolları açmaz, tarayıcıya bırakır).

Sorun bulursa listeyi yazar ve 1 ile çıkar.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TANITIM = ROOT / "web/tanitim"
CADDYFILES = [ROOT / "deploy/production/Caddyfile", ROOT / "deploy/staging/Caddyfile"]
SLUG = ROOT / "api/src/Modules/Tenancy/Omvila.Modules.Tenancy/Domain/Slug.cs"
APP_LINKS = ROOT / "web/rezervasyon/src/lib/app-links.ts"
BRAND_LINK = ROOT / "mobile/musteri/lib/features/brands/domain/brand_link.dart"

# Tanıtım kapsayıcısının kendi Caddyfile'ı yönlendirir (web/tanitim/Caddyfile): /giris, /kayit panele.
CONTAINER_SEGMENTS = {"giris", "kayit"}
# Next'in ürettiği dosyalar: kökteki app/ meta dosyası → yayımlanan ad.
METADATA_FILES = {"robots.ts": "robots.txt", "sitemap.ts": "sitemap.xml", "icon.svg": "icon.svg"}
# Next'in kök dışı dosyaları (layout, sayfa, stil, test) yol değildir.
NON_ROUTE = re.compile(r"^(layout|page|not-found|error|loading|template|global)\b|\.(test|module)\.|\.css$")


def tanitim_entries() -> tuple[set[str], set[str], set[str]]:
    """(sayfa bölümleri, dosya klasörleri, dosyalar): tanıtım sitesinin üst düzey yolları."""
    segments = set(CONTAINER_SEGMENTS)
    folders: set[str] = set()
    files: set[str] = set()

    def walk_app(directory: Path) -> None:
        for entry in sorted(directory.iterdir()):
            name = entry.name
            if entry.is_dir():
                if name.startswith("(") and name.endswith(")"):
                    walk_app(entry)  # rota grubu adrese girmez
                elif not name.startswith("_"):
                    segments.add(name)
            elif name in METADATA_FILES:
                files.add(METADATA_FILES[name])
            elif not NON_ROUTE.search(name):
                raise SystemExit(f"web/tanitim/src/app/{name}: tanınmayan kök dosya; betiğe ekleyin")

    walk_app(TANITIM / "src/app")
    for entry in (TANITIM / "public").iterdir():
        (folders if entry.is_dir() else files).add(entry.name)
    return segments, folders, files


def caddy_paths(path: Path) -> set[str]:
    match = re.search(r"^\s*@tanitim path (.+)$", path.read_text(encoding="utf-8"), re.MULTILINE)
    if not match:
        raise SystemExit(f"{path.relative_to(ROOT)}: '@tanitim path' satırı yok")
    return set(match.group(1).split())


def quoted_set(path: Path, pattern: str) -> set[str]:
    match = re.search(pattern, path.read_text(encoding="utf-8"), re.DOTALL)
    if not match:
        raise SystemExit(f"{path.relative_to(ROOT)}: liste bulunamadı")
    return set(re.findall(r"""['"]([a-z0-9-]+)['"]""", match.group(1)))


def main() -> int:
    pages, folders, files = tanitim_entries()
    segments = pages | folders
    problems: list[str] = []

    caddy = {path: caddy_paths(path) for path in CADDYFILES}
    for path, paths in caddy.items():
        name = path.relative_to(ROOT)
        for segment in sorted(pages):
            for needed in (f"/{segment}", f"/{segment}/*"):
                if needed not in paths and not (segment in CONTAINER_SEGMENTS and f"/{segment}/" in paths):
                    problems.append(f"{name}: @tanitim yolu eksik: {needed}")
        expected = ["/", "/_next/*", *sorted(f"/{folder}/*" for folder in folders), *sorted(f"/{file}" for file in files)]
        for needed in expected:
            if needed not in paths:
                problems.append(f"{name}: @tanitim yolu eksik: {needed}")
    first, *rest = caddy.values()
    for path, paths in zip(CADDYFILES[1:], rest):
        if paths != first:
            problems.append(f"{path.relative_to(ROOT)}: @tanitim yolları canlıdakiyle aynı değil")

    reserved = quoted_set(SLUG, r"ReservedNames = new\(StringComparer\.Ordinal\)\s*\{(.*?)\};")
    for segment in sorted(segments - reserved):
        problems.append(f"{SLUG.relative_to(ROOT)}: ayrılmış ad eksik: {segment}")

    for path, pattern in (
        (APP_LINKS, r"export const siteSegments = \[(.*?)\]"),
        (BRAND_LINK, r"const siteSegments = \{(.*?)\};"),
    ):
        listed = quoted_set(path, pattern)
        if listed != segments:
            problems.append(
                f"{path.relative_to(ROOT)}: siteSegments {sorted(listed)} ≠ tanıtım bölümleri {sorted(segments)}"
            )

    if problems:
        print("Kök alan adı yol listesi tutarsız (scripts/check_kok_yollari.py):")
        for problem in problems:
            print(f"  {problem}")
        return 1
    print(f"Kök alan adı yolları tutarlı: {len(segments)} bölüm, {len(files)} dosya.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
