"""Rehberdeki müşteri ve seans takip şablonunu üretir: public/rehber/omvila-seans-takip.xlsx (T-190).

Çalıştırma randevu-defteri.py ile aynıdır. Serbest not alanı bilerek yoktur (sağlık bilgisi yazılmasın, ürün kuralı 4).
"""

from datetime import date, datetime

from sablon_ortak import BASE, CLASH, LAST, LINE, OUT_DIR, PETROL, header, help_sheet, mark_empty_results, new_book

OUT = OUT_DIR / "omvila-seans-takip.xlsx"
PACKAGES, SESSIONS, FORM_ROWS = 500, 3000, 12
# İlk ikisi hakkı düşer; sıra COUNTIFS ölçütleriyle birlikte değişir.
DONE, BURNED = "Yapıldı", "Gelmedi, düştü"
STATUSES = [DONE, BURNED, "Gelmedi", "Ertelendi"]
# (paket no, müşteri, paket, toplam seans, satış, son kullanma, ücret, ödenen, seans günleri)
SAMPLES = [
    ("P-001", "Nil S.", "Cilt bakımı 8 seans", 8, date(2027, 1, 4), date(2027, 7, 4), 6000, 4500,
     [date(2027, 1, 4), date(2027, 1, 18), date(2027, 2, 1)]),
    ("P-002", "Ece K.", "Manikür 6 seans", 6, date(2027, 1, 5), date(2027, 4, 5), 3000, 3000,
     [date(2027, 1, 5), date(2027, 1, 12), date(2027, 1, 19), date(2027, 1, 26), date(2027, 2, 2), date(2027, 2, 9)]),
    ("P-003", "Deniz A.", "Masaj 10 seans", 10, date(2027, 1, 6), date(2027, 12, 31), 9000, 5000, [date(2027, 1, 6)]),
]
HELP = [
    "1. Paketler sayfasında satılan her paket için bir satır açın. Her pakete ayrı bir numara verin (P-001, P-002).",
    "2. Her seansta Seanslar sayfasına tarihi, paket numarasını ve personeli yazın, durumu listeden seçin.",
    "3. Yapılan seans, kalan seans ve kalan ödeme Paketler sayfasında hesaplanır. Gri başlıklı sütunlara yazmayın.",
    "4. \"Yapıldı\" ve \"Gelmedi, düştü\" haktan düşer. \"Gelmedi\" ve \"Ertelendi\" düşmez.",
    "5. Tek seansı kalan paket sarı, süresi dolan veya hakkından fazla seans yazılan paket kırmızı görünür.",
    "6. Kâğıtla çalışıyorsanız Form sayfasını yazdırın: tek yaprakta bir müşterinin 12 seansı ve imza yeri vardır.",
    "7. Örnek satırları silip başlayın. Haftada bir dosyanın kopyasını alın ve dosyayı parolayla koruyun.",
    "Hastalık, alerji, hamilelik, ilaç gibi sağlık bilgilerini bu dosyaya yazmayın.",
]


def main() -> None:
    book = new_book(OUT, "Müşteri ve seans takibi", datetime(2026, 12, 27))
    cell = {**BASE, "bottom": 1, "bottom_color": LINE}

    def fmt(**extra: object):
        return book.add_format({**cell, **extra})

    head = header(book)
    auto = book.add_format({**BASE, "bold": True, "bg_color": LINE, "text_wrap": True})
    text, day = fmt(num_format="@"), fmt(num_format="dd.mm.yyyy", align="left")
    number, money = fmt(num_format="0", align="left"), fmt(num_format="#,##0", align="left")

    packages, sessions, form = (book.add_worksheet(name) for name in ("Paketler", "Seanslar", "Form"))

    columns = [
        ("Paket no", 10, text), ("Müşteri", 20, text), ("Telefon", 16, text), ("Paket", 24, text),
        ("Toplam seans", 9, number), ("Satış tarihi", 12, day), ("Geçerlilik tarihi", 16, day), ("Ücret (₺)", 11, money),
        ("Ödenen (₺)", 11, money), ("Kalan ödeme (₺)", 13, money), ("Yapılan seans", 10, number), ("Kalan seans", 9, number),
    ]
    packages.set_row(0, 32)
    for col, (title, width, kind) in enumerate(columns):
        packages.set_column(col, col, width)
        packages.write(0, col, title, auto if col > 8 else head)
        for row in range(1, PACKAGES + 1):
            packages.write_blank(row, col, None, kind)
    used = "Seanslar!$B$2:$B${0},$A{1},Seanslar!$E$2:$E${0}"
    for row in range(1, PACKAGES + 1):
        n = row + 1
        due = done = left = ""
        if row <= len(SAMPLES):
            code, customer, name, total, sold, expires, price, paid, days = SAMPLES[row - 1]
            for col, value in ((0, code), (1, customer), (3, name)):
                packages.write_string(row, col, value, text)
            for col, value in ((5, sold), (6, expires)):
                packages.write_datetime(row, col, datetime.combine(value, datetime.min.time()), day)
            packages.write_number(row, 4, total, number)
            packages.write_number(row, 7, price, money)
            packages.write_number(row, 8, paid, money)
            due, done, left = price - paid, len(days), total - len(days)
        span = used.format(SESSIONS + 1, n)
        packages.write_formula(row, 9, f'=IF(H{n}="","",H{n}-I{n})', money, due)
        packages.write_formula(
            row, 10, f'=IF(A{n}="","",COUNTIFS({span},"{DONE}")+COUNTIFS({span},"{BURNED}"))', number, done
        )
        packages.write_formula(row, 11, f'=IF(OR(A{n}="",E{n}=""),"",E{n}-K{n})', number, left)
    for criteria, color in (
        ('AND($L2<>"",OR($L2<0,AND($L2>0,$G2<>"",$G2<TODAY())))', CLASH),
        ('AND($L2<>"",$L2=1)', LAST),
    ):
        packages.conditional_format(1, 0, PACKAGES, 11, {
            "type": "formula", "criteria": f"={criteria}", "format": book.add_format({"bg_color": color}), "stop_if_true": True,
        })
    packages.data_validation(1, 0, PACKAGES, 0, {
        "validate": "custom", "value": f"=COUNTIF($A$2:$A${PACKAGES + 1},A2)=1",
        "error_title": "Paket no", "error_message": "Bu numara başka bir pakette var.",
    })
    packages.freeze_panes(1, 2)
    packages.autofilter(0, 0, PACKAGES, 11)

    for col, (title, width) in enumerate([("Tarih", 12), ("Paket no", 10), ("Müşteri", 20), ("Personel", 16), ("Durum", 18)]):
        sessions.set_column(col, col, width)
        sessions.write(0, col, title, auto if col == 2 else head)
    rows = sorted((when, s[0], s[1]) for s in SAMPLES for when in s[8])
    for row in range(1, SESSIONS + 1):
        n = row + 1
        sample = rows[row - 1] if row <= len(rows) else None
        for col, kind in ((0, day), (1, text), (3, text), (4, text)):
            sessions.write_blank(row, col, None, kind)
        if sample:
            sessions.write_datetime(row, 0, datetime.combine(sample[0], datetime.min.time()), day)
            sessions.write_string(row, 1, sample[1], text)
            sessions.write_string(row, 3, "Selin", text)
            sessions.write_string(row, 4, DONE, text)
        sessions.write_formula(
            row, 2, f'=IF(B{n}="","",IFERROR(VLOOKUP(B{n},Paketler!$A$2:$B${PACKAGES + 1},2,FALSE),"Paket yok"))',
            text, sample[2] if sample else "",
        )
    # Durumların birinde virgül var; Excel'in satır içi listesi virgülde böler, o yüzden gizli sütundan okunur.
    sessions.write_column(1, 7, STATUSES)
    sessions.set_column(7, 7, 16, None, {"hidden": True})
    sessions.data_validation(1, 4, SESSIONS, 4, {
        "validate": "list", "source": f"=$H$2:$H${len(STATUSES) + 1}",
        "error_title": "Durum", "error_message": "Durumu listeden seçin.",
    })
    sessions.data_validation(1, 1, SESSIONS, 1, {
        "validate": "list", "source": f"=Paketler!$A$2:$A${PACKAGES + 1}",
        "error_title": "Paket no", "error_message": "Bu numara Paketler sayfasında yok.",
    })
    sessions.freeze_panes(1, 0)
    sessions.autofilter(0, 0, SESSIONS, 4)
    for sheet in (packages, sessions):
        sheet.set_landscape()
        sheet.set_paper(9)
        sheet.fit_to_pages(1, 0)
        sheet.repeat_rows(0)

    form.hide_gridlines(2)
    form.set_paper(9)
    form.fit_to_pages(1, 1)
    form.center_horizontally()
    for col, width in enumerate((8, 16, 24, 20, 24)):
        form.set_column(col, col, width)
    label = book.add_format({**BASE, "bold": True})
    blank = book.add_format({**BASE, "bottom": 1})
    box = book.add_format({**BASE, "border": 1, "align": "center"})
    form.set_row(0, 30)
    form.write(0, 0, "Seans takip formu", book.add_format({**BASE, "bold": True, "font_size": 18, "font_color": PETROL}))
    fields = [("İşletme", "Paket no"), ("Müşteri", "Telefon"), ("Paket", "Toplam seans"), ("Satış tarihi", "Geçerlilik tarihi"),
              ("Ücret", "Ödenen")]
    for row, (left_label, right_label) in enumerate(fields, start=2):
        form.set_row(row, 26)
        form.merge_range(row, 0, row, 0 + 1, left_label, label)
        form.write_blank(row, 2, None, blank)
        form.write(row, 3, right_label, label)
        form.write_blank(row, 4, None, blank)
    top = len(fields) + 3
    form.set_row(top, 24)
    for col, title in enumerate(("Seans", "Tarih", "Yapan personel", "Durum", "Müşteri imzası")):
        form.write(top, col, title, head)
    for index in range(1, FORM_ROWS + 1):
        form.set_row(top + index, 30)
        form.write_number(top + index, 0, index, box)
        for col in range(1, 5):
            form.write_blank(top + index, col, None, box)
    row = top + FORM_ROWS + 2
    form.write(row, 0, "Paket satılırken kararlaştırılanlar", label)
    for offset, question in enumerate((
        "Paketin geçerlilik tarihi", "Seansa gelinmezse seans düşer mi", "Seans en geç ne zaman ertelenebilir",
        "Paket başkasına devredilebilir mi",
    ), start=1):
        form.set_row(row + offset, 26)
        form.merge_range(row + offset, 0, row + offset, 2, question, book.add_format(BASE))
        form.merge_range(row + offset, 3, row + offset, 4, "", blank)
    form.set_row(row + 6, 26)
    form.merge_range(row + 6, 0, row + 6, 1, "İşletme imzası", label)
    form.write_blank(row + 6, 2, None, blank)
    form.write(row + 6, 3, "Müşteri imzası", label)
    form.write_blank(row + 6, 4, None, blank)
    form.print_area(0, 0, row + 6, 4)

    help_sheet(book, "Seans takip şablonu nasıl kullanılır", HELP, "omvila.com.tr/rehber/musteri-takip-formu")
    book.close()
    mark_empty_results(OUT)


if __name__ == "__main__":
    main()
