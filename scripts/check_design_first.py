#!/usr/bin/env python3
"""Önce tasarım denetimi (docs/standartlar/tasarim-akisi.md § 4).

Bir PR görünümü değiştiren dosyalara dokunuyorsa (web ekranları ve stilleri, Flutter ekranları, ortak bileşenler)
aynı PR'da `design/ekranlar/` altında da değişiklik olmalıdır. Tasarım gerekmeyen değişiklikte (kodu tasarıma
yaklaştıran düzeltme, ses-tonu düzeltmesi, görünmeyen değişiklik; § 2 istisnaları) PR açıklamasında işaretli satır
nedeni yazar:

    - [x] Tasarım: gerekmedi, çünkü <neden>

Kullanım: check_design_first.py <taban-ref>   (PR açıklaması PR_BODY ortam değişkeninden)
"""

from __future__ import annotations

import os
import re
import subprocess
import sys

TEST_FILE = re.compile(r"(\.test\.tsx$|\.stories\.tsx$|/test/|/e2e/)")
UI_PATTERNS = [
    re.compile(r"^web/[^/]+/src/.+\.(tsx|css)$"),
    re.compile(r"^packages/ui-web/src/.+\.(tsx|css)$"),
    re.compile(r"^mobile/[^/]+/lib/(app|shared|features/[^/]+/presentation)/.+\.dart$"),
    re.compile(r"^packages/omvila_ui/lib/.+\.dart$"),
]
DESIGN = re.compile(r"^design/ekranlar/")
# "- [x] Tasarım: gerekmedi, çünkü …": neden en az 10 karakter; şablondaki "…" yer tutucusu kabul edilmez.
NOT_NEEDED = re.compile(r"^\s*[-*]\s*\[[xX]\]\s*Tasarım:\s*gerekmedi\b[^\n]*?çünkü\s+([^\n…]{10,})", re.M)


def ui_files(files: list[str]) -> list[str]:
    return [f for f in files if not TEST_FILE.search(f) and any(p.match(f) for p in UI_PATTERNS)]


def evaluate(files: list[str], body: str) -> tuple[bool, str]:
    """(geçti mi, açıklama)."""
    ui = ui_files(files)
    if not ui:
        return True, "Görünümü değiştiren dosya yok."
    if any(DESIGN.match(f) for f in files):
        return True, "Tasarım görüntüleri bu PR'da güncellenmiş."
    reason = NOT_NEEDED.search(body or "")
    if reason:
        return True, f"Tasarım gerekmedi: {reason.group(1).strip()}"
    listed = "\n".join(f"  {f}" for f in ui[:20]) + ("\n  …" if len(ui) > 20 else "")
    return False, (
        "Görünümü değiştiren dosyalar var ama design/ekranlar/ altında değişiklik yok:\n"
        f"{listed}\n\n"
        "Önce tasarımı güncelleyin (tuval + design/ekranlar/<yüzey>/<Ekran>.png, açık ve koyu; "
        "docs/standartlar/tasarim-akisi.md § 3).\n"
        "Tasarım gerekmiyorsa (§ 2 istisnaları) PR açıklamasına işaretli satırı nedeniyle yazın:\n"
        "  - [x] Tasarım: gerekmedi, çünkü <neden>"
    )


def changed_files(base: str) -> list[str]:
    out = subprocess.run(
        ["git", "diff", "--name-only", f"{base}...HEAD"], check=True, capture_output=True, text=True
    ).stdout
    return [line for line in out.splitlines() if line]


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    ok, message = evaluate(changed_files(sys.argv[1]), os.environ.get("PR_BODY", ""))
    print(message)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
