#!/usr/bin/env python3
"""Yasaklı ad taraması (T-133): ürün sahibinin kararıyla demo, test, belge ve örnek verilerde kullanılmayan adlar.

Depodaki izlenen metin dosyalarında adı büyük/küçük harfe duyarsız arar. Python, kabuk ve YAML dosyalarındaki
dil anahtar sözcüğü (koşul dalı anahtar sözcüğü ve ardından boşluk) ve adı içinde taşıyan Türkçe kelimeler (ör. "telif") sayılmaz. İkili dosyalar
(tasarım ekran görüntüleri dahil) taranmaz. Bulursa dosya:satır listesini yazar ve 1 ile çıkar.
"""

from __future__ import annotations

import re
import subprocess
import sys

# Ad, bu dosyanın kendisi eşleşmesin diye parçalı yazılır.
FORBIDDEN = ["E" + "lif"]
# Adı içinde taşıyan, yasak olmayan kelimeler.
ALLOWED_WORDS = {"telif"}
KEYWORD_EXTENSIONS = (".py", ".sh", ".bash", ".yml", ".yaml")


def tracked_text_matches(name: str) -> list[str]:
    result = subprocess.run(
        ["git", "grep", "-n", "-I", "-i", "-e", name, "-e", name.upper().replace("I", "İ")],
        capture_output=True,
        text=True,
        check=False,
    )
    return result.stdout.splitlines()


def is_violation(path: str, text: str, name: str) -> bool:
    pattern = re.compile(r"[\wçğıöşüÇĞİÖŞÜ]*(" + name + r"|" + name.upper().replace("I", "İ") + r")[\wçğıöşüÇĞİÖŞÜ]*", re.IGNORECASE)
    for match in pattern.finditer(text):
        word = match.group(0)
        if word.lower() in ALLOWED_WORDS:
            continue
        if path.endswith(KEYWORD_EXTENSIONS) and word == name.lower():
            after = text[match.end() : match.end() + 1]
            if after == "" or after.isspace():
                continue
        return True
    return False


def main() -> int:
    violations: list[str] = []
    for name in FORBIDDEN:
        for line in tracked_text_matches(name):
            path, _, rest = line.partition(":")
            _, _, text = rest.partition(":")
            if is_violation(path, text, name):
                violations.append(line[:200])
    if violations:
        print("Yasaklı ad bulundu (T-133; yerine uydurma 'Defne' kullanın):")
        print("\n".join(violations))
        return 1
    print("Yasaklı ad yok.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
