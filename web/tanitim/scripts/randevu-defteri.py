"""Rehberdeki Excel randevu defterini üretir: public/rehber/omvila-randevu-defteri.xlsx (T-190).

Dosya depoda durur; yalnız şablon değişince elle çalıştırılır (derlemeye girmez):
    python3 -m venv /tmp/defter && /tmp/defter/bin/pip install xlsxwriter
    /tmp/defter/bin/python web/tanitim/scripts/randevu-defteri.py

Formüllerin sonucu da yazılır: indirilen dosya Excel'in korumalı görünümünde ve telefon önizlemesinde hesaplanmadan
açılır. Sağlık bilgisi yazılacak alan (not sütunu dahil) bilerek yoktur (ürün kuralı 4).
"""

import re
from datetime import date, datetime, time
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

import xlsxwriter

OUT = Path(__file__).resolve().parent.parent / "public/rehber/omvila-randevu-defteri.xlsx"
ROWS = 1500
SERVICE_ROWS = 60
STAFF_ROWS = 20
# Marka renkleri (packages/design-tokens): Excel dosyası CSS değişkeni okuyamaz.
PETROL, PETROL_SOFT, LINE, CLASH = "#0B3B37", "#EFF8F6", "#E9E9E4", "#F9D9CF"

STATUSES = ["Onay bekliyor", "Onaylandı", "Geldi", "Tamamlandı", "Gelmedi", "İptal"]
# Süreler kurulumdaki hazır listeden örnek; ücret boş, salon yazar.
SERVICES = [("Saç kesimi", 45), ("Fön", 30), ("Dip boya", 90), ("Balyaj", 180), ("Sakal tıraşı", 20)]
STAFF = ["Selin", "Kaan"]
DAY = date(2027, 1, 4)
SAMPLES = [
    (time(9, 30), "Deniz A.", "Saç kesimi", "Selin", "Geldi"),
    (time(10, 15), "Ece K.", "Dip boya", "Selin", "Onaylandı"),
    (time(10, 30), "Mert T.", "Sakal tıraşı", "Kaan", "Onaylandı"),
    (time(12, 0), "Nil S.", "Fön", "Selin", "İptal"),
]
HEADERS = [
    ("Tarih", 12), ("Saat", 8), ("Müşteri", 22), ("Telefon", 16), ("Hizmet", 20), ("Süre (dk)", 10),
    ("Bitiş", 8), ("Personel", 14), ("Ücret (₺)", 11), ("Kapora (₺)", 11), ("Durum", 15),
]
HELP = [
    "1. Hizmetler sayfasına kendi hizmetlerinizi, sürelerini ve ücretlerini yazın. Personel adlarını aynı sayfaya ekleyin.",
    "2. Randevular sayfasında her randevu için bir satır doldurun. Hizmeti, personeli ve durumu listeden seçin.",
    "3. Süre ve ücret hizmetten gelir, bitiş saati hesaplanır. O randevuya özel süre için hücreye sayıyı yazın.",
    "4. Aynı personelin iki randevusu üst üste binerse iki satır da renklenir. İptal ve Gelmedi satırları sayılmaz.",
    "5. Güne bakmak için Tarih başlığındaki oktan süzün. Örnek dört satırı silip başlayın.",
    "6. Haftada bir dosyanın kopyasını alın ve dosyayı parolayla koruyun.",
    "Hastalık, alerji, hamilelik gibi sağlık bilgilerini bu dosyaya yazmayın.",
]


def mark_empty_results() -> None:
    """Boş formül sonucunu metin olarak işaretler; yoksa telefon önizlemesi "0" ve "00:00" yazar."""
    with ZipFile(OUT) as source:
        parts = [(info, source.read(info)) for info in source.infolist()]
    with ZipFile(OUT, "w", ZIP_DEFLATED) as target:
        for info, data in parts:
            if info.filename.startswith("xl/worksheets/"):
                data = re.sub(rb'(<c r="[A-Z]+\d+"(?: s="\d+")?)(><f>[^<]*</f><v></v>)', rb'\1 t="str"\2', data)
            target.writestr(info, data, ZIP_DEFLATED)


def main() -> None:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    book = xlsxwriter.Workbook(str(OUT))
    # Sabit tarih: betik yeniden çalışınca aynı dosya çıkar.
    book.set_properties({"title": "Randevu defteri", "author": "OMVILA", "created": datetime(2026, 12, 26)})
    base = {"font_name": "Calibri", "font_size": 11, "valign": "vcenter"}
    cell = {**base, "bottom": 1, "bottom_color": LINE}

    def fmt(**extra: object):
        return book.add_format({**cell, **extra})

    head = book.add_format({**base, "bold": True, "font_color": "#FFFFFF", "bg_color": PETROL})
    text, day, clock = fmt(), fmt(num_format="dd.mm.yyyy", align="left"), fmt(num_format="hh:mm", align="left")
    phone, number, money = fmt(num_format="@"), fmt(num_format="0", align="left"), fmt(num_format="#,##0", align="left")

    book_sheet = book.add_worksheet("Randevular")
    services = book.add_worksheet("Hizmetler")
    guide = book.add_worksheet("Nasıl kullanılır")

    last = ROWS + 1
    for col, (title, width) in enumerate(HEADERS):
        kind = [day, clock, text, phone, text, number, clock, text, money, money, text][col]
        book_sheet.set_column(col, col, width)
        book_sheet.write(0, col, title, head)
        for row in range(1, last):
            book_sheet.write_blank(row, col, None, kind)
    # Çakışma denetimi tam sayı dakikayla yapılır; saat kesirleri bitişik randevuyu çakışmış gösterebilir.
    book_sheet.write_row(0, 11, ["Başlangıç dk", "Bitiş dk"], head)
    book_sheet.set_column(11, 12, 10, None, {"hidden": True})

    minutes = dict(SERVICES)
    lookup = f"Hizmetler!$A$2:$C${SERVICE_ROWS + 1}"
    for row in range(1, last):
        n = row + 1
        sample = SAMPLES[row - 1] if row <= len(SAMPLES) else None
        start = duration = end = ""
        if sample:
            at, customer, service, staff, status = sample
            duration = minutes[service]
            start = at.hour * 60 + at.minute
            end = start + duration
            book_sheet.write_datetime(row, 0, datetime.combine(DAY, time()), day)
            book_sheet.write_datetime(row, 1, at, clock)
            for col, value in ((2, customer), (4, service), (7, staff), (10, status)):
                book_sheet.write_string(row, col, value, text)
        book_sheet.write_formula(row, 5, f'=IF(E{n}="","",IFERROR(VLOOKUP(E{n},{lookup},2,FALSE),""))', number, duration)
        book_sheet.write_formula(row, 6, f'=IF(M{n}="","",M{n}/1440)', clock, end / 1440 if sample else "")
        book_sheet.write_formula(
            row, 8, f'=IF(E{n}="","",IFERROR(IF(VLOOKUP(E{n},{lookup},3,FALSE)="","",VLOOKUP(E{n},{lookup},3,FALSE)),""))', money, ""
        )
        book_sheet.write_formula(row, 11, f'=IF(OR(A{n}="",B{n}=""),"",ROUND(B{n}*1440,0))', None, start)
        book_sheet.write_formula(row, 12, f'=IF(OR(L{n}="",F{n}=""),"",L{n}+F{n})', None, end)

    book_sheet.freeze_panes(1, 0)
    book_sheet.autofilter(0, 0, ROWS, 10)
    warn = {"error_type": "warning", "error_title": "Listede yok"}
    book_sheet.data_validation(1, 0, ROWS, 0, {
        "validate": "date", "criteria": ">=", "value": date(2020, 1, 1),
        "error_title": "Tarih", "error_message": "Tarihi 04.01.2027 biçiminde yazın.",
    })
    book_sheet.data_validation(1, 1, ROWS, 1, {
        "validate": "time", "criteria": "between", "minimum": time(0, 0), "maximum": time(23, 59),
        "error_title": "Saat", "error_message": "Saati 14:30 biçiminde yazın.",
    })
    book_sheet.data_validation(1, 4, ROWS, 4, {
        "validate": "list", "source": f"=Hizmetler!$A$2:$A${SERVICE_ROWS + 1}", **warn,
        "error_message": "Bu hizmet Hizmetler sayfasında yok; süre hesaplanmaz.",
    })
    book_sheet.data_validation(1, 7, ROWS, 7, {
        "validate": "list", "source": f"=Hizmetler!$E$2:$E${STAFF_ROWS + 1}", **warn,
        "error_message": "Bu ad Hizmetler sayfasındaki personel listesinde yok.",
    })
    book_sheet.data_validation(1, 10, ROWS, 10, {
        "validate": "list", "source": STATUSES, "error_title": "Durum", "error_message": "Durumu listeden seçin.",
    })

    def column(letter: str) -> str:
        return f"${letter}$2:${letter}${last}"

    # Aynı gün, aynı personel: benden önce başlayıp ben başladıktan sonra biten satır; kendisi dahil birden çoksa çakışma.
    clash = (
        'AND($H2<>"",$M2<>"",$K2<>"İptal",$K2<>"Gelmedi",'
        f'COUNTIFS({column("A")},$A2,{column("H")},$H2,{column("L")},"<"&$M2,{column("M")},">"&$L2,'
        f'{column("K")},"<>İptal",{column("K")},"<>Gelmedi")>1)'
    )
    book_sheet.conditional_format(1, 0, ROWS, 10, {
        "type": "formula", "criteria": f"={clash}", "format": book.add_format({"bg_color": CLASH}),
    })
    book_sheet.set_landscape()
    book_sheet.set_paper(9)
    book_sheet.fit_to_pages(1, 0)
    book_sheet.repeat_rows(0)

    services.set_column(0, 0, 28)
    services.set_column(1, 2, 12)
    services.set_column(3, 3, 4)
    services.set_column(4, 4, 18)
    for col, title in ((0, "Hizmet"), (1, "Süre (dk)"), (2, "Ücret (₺)"), (4, "Personel")):
        services.write(0, col, title, head)
    for row in range(1, SERVICE_ROWS + 1):
        name, length = SERVICES[row - 1] if row <= len(SERVICES) else ("", None)
        services.write(row, 0, name or None, text)
        services.write(row, 1, length, number)
        services.write_blank(row, 2, None, money)
        if row <= STAFF_ROWS:
            services.write(row, 4, STAFF[row - 1] if row <= len(STAFF) else None, text)
    services.freeze_panes(1, 0)

    guide.hide_gridlines(2)
    guide.set_column(0, 0, 100)
    guide.write(0, 0, "Randevu defteri nasıl kullanılır", book.add_format({**base, "bold": True, "font_size": 16, "font_color": PETROL}))
    line = book.add_format({**base, "text_wrap": True})
    for row, sentence in enumerate(HELP, start=2):
        guide.set_row(row, 34)
        guide.write(row, 0, sentence, line)
    note = book.add_format({**base, "text_wrap": True, "bg_color": PETROL_SOFT, "font_color": PETROL})
    guide.set_row(len(HELP) + 3, 34)
    guide.write(len(HELP) + 3, 0, "Bu şablonu OMVILA hazırladı. Güncel sürümü ve kullanım yazısı: omvila.com.tr/rehber/randevu-defteri-excel", note)

    book.close()
    mark_empty_results()


if __name__ == "__main__":
    main()
