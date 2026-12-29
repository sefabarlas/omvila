"""Rehberdeki Excel şablonlarının ortak parçaları (randevu-defteri.py, seans-takip.py, fiyat-listesi.py,
kasa-defteri.py; T-190)."""

import re
from datetime import datetime
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

import xlsxwriter

OUT_DIR = Path(__file__).resolve().parent.parent / "public/rehber"
# Marka renkleri (packages/design-tokens): Excel dosyası CSS değişkeni okuyamaz.
PETROL, PETROL_SOFT, LINE, CLASH, LAST = "#0B3B37", "#EFF8F6", "#E9E9E4", "#F9D9CF", "#FBEFC9"
BASE = {"font_name": "Calibri", "font_size": 11, "valign": "vcenter"}


def new_book(path: Path, title: str, created: datetime) -> xlsxwriter.Workbook:
    path.parent.mkdir(parents=True, exist_ok=True)
    book = xlsxwriter.Workbook(str(path))
    # Sabit tarih: betik yeniden çalışınca aynı dosya çıkar.
    book.set_properties({"title": title, "author": "OMVILA", "created": created})
    return book


def header(book: xlsxwriter.Workbook):
    return book.add_format({**BASE, "bold": True, "font_color": "#FFFFFF", "bg_color": PETROL, "text_wrap": True})


def help_sheet(book: xlsxwriter.Workbook, title: str, lines: list[str], address: str) -> None:
    sheet = book.add_worksheet("Nasıl kullanılır")
    sheet.hide_gridlines(2)
    sheet.set_column(0, 0, 100)
    sheet.write(0, 0, title, book.add_format({**BASE, "bold": True, "font_size": 16, "font_color": PETROL}))
    line = book.add_format({**BASE, "text_wrap": True})
    for row, sentence in enumerate(lines, start=2):
        sheet.set_row(row, 34)
        sheet.write(row, 0, sentence, line)
    note = book.add_format({**BASE, "text_wrap": True, "bg_color": PETROL_SOFT, "font_color": PETROL})
    sheet.set_row(len(lines) + 3, 34)
    sheet.write(len(lines) + 3, 0, f"Bu şablonu OMVILA hazırladı. Güncel sürümü ve kullanım yazısı: {address}", note)


def mark_empty_results(path: Path) -> None:
    """Boş formül sonucunu metin olarak işaretler; yoksa telefon önizlemesi "0" ve "00:00" yazar."""
    with ZipFile(path) as source:
        parts = [(info, source.read(info)) for info in source.infolist()]
    with ZipFile(path, "w", ZIP_DEFLATED) as target:
        for info, data in parts:
            if info.filename.startswith("xl/worksheets/"):
                data = re.sub(rb'(<c r="[A-Z]+\d+"(?: s="\d+")?)(><f>[^<]*</f><v></v>)', rb'\1 t="str"\2', data)
            target.writestr(info, data, ZIP_DEFLATED)
