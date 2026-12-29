"""Rehberdeki günlük kasa defteri şablonunu üretir: public/rehber/omvila-kasa-defteri.xlsx (T-190).

Çalıştırma randevu-defteri.py ile aynıdır. Müşteri adı sütunu bilerek yoktur; kasa için gerekmez.
"""

from datetime import date, datetime

from sablon_ortak import BASE, CLASH, LAST, LINE, OUT_DIR, PETROL, header, help_sheet, mark_empty_results, new_book

OUT = OUT_DIR / "omvila-kasa-defteri.xlsx"
MOVES, DAYS = 5000, 400
CASH, CARD, TRANSFER = "Nakit", "Kart", "Havale"
METHODS = [CASH, CARD, TRANSFER]
INCOME = ["Hizmet", "Ürün satışı", "Paket satışı", "Kapora", "Diğer gelir"]
EXPENSE = ["Malzeme", "Kira ve faturalar", "Personel", "Müşteriye iade", "Diğer gider"]
# Kasadan çıkar ama gider değildir; ay özetinde ayrı durur.
NEUTRAL = ["Bankaya yatırılan", "Sahibin aldığı"]
MONTHS = ["Oca", "Şub", "Mar", "Nis", "May", "Haz", "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara"]
D1, D2 = date(2027, 1, 4), date(2027, 1, 5)
# (tarih, kalem, açıklama, yöntem, giriş, çıkış)
SAMPLES = [
    (D1, "Hizmet", "Saç kesimi", CASH, 600, 0),
    (D1, "Hizmet", "Dip boya ve fön", CARD, 1800, 0),
    (D1, "Kapora", "12 Ocak balyaj", TRANSFER, 500, 0),
    (D1, "Hizmet", "Sakal tıraşı", CASH, 300, 0),
    (D1, "Malzeme", "Havlu", CASH, 0, 250),
    (D2, "Ürün satışı", "Şampuan", CASH, 450, 0),
    (D2, "Hizmet", "Manikür", CASH, 500, 0),
    (D2, "Bankaya yatırılan", "", CASH, 0, 1000),
]
OPENING = 1000
# (gün, sayılan nakit, fark açıklaması)
COUNTS = [(D1, 1600, "Bozuk para eksik"), (D2, 1550, "")]
HELP = [
    "1. Kasa sayfasında paranın girdiği veya çıktığı her işlem için bir satır açın. Kalemi ve yöntemi listeden seçin.",
    "2. Tutarı girişse Giriş, çıkışsa Çıkış sütununa yazın. İkisini aynı satırda doldurmayın; satır kırmızı olur.",
    "3. Akşam Gün sonu sayfasında günün tarihini yazın, kasadaki nakdi sayıp Sayılan nakit sütununa girin.",
    "4. İlk günün devir tutarını siz yazarsınız. Sonraki günlerde devir, bir önceki satırda saydığınız nakittir.",
    "5. Kart ve havale kasadaki nakde katılmaz, ayrı sütunda toplanır. Gri başlıklı sütunlara yazmayın.",
    "6. Ay özeti sayfasında yılı değiştirin; gelir, gider ve kalan aylara göre toplanır.",
    "7. Örnek satırları silip başlayın. Haftada bir dosyanın kopyasını alın.",
    "Bu dosya kendi takibiniz içindir; resmî defter, fiş veya fatura yerine geçmez.",
]


def at(value: date) -> datetime:
    return datetime.combine(value, datetime.min.time())


def main() -> None:
    book = new_book(OUT, "Günlük kasa defteri", datetime(2026, 12, 29))
    cell = {**BASE, "bottom": 1, "bottom_color": LINE}

    def fmt(**extra: object):
        return book.add_format({**cell, **extra})

    head = header(book)
    auto = book.add_format({**BASE, "bold": True, "bg_color": LINE, "text_wrap": True})
    text, day = fmt(num_format="@"), fmt(num_format="dd.mm.yyyy", align="left")
    money = fmt(num_format="#,##0.00", align="right")
    moves, days, months = (book.add_worksheet(name) for name in ("Kasa", "Gün sonu", "Ay özeti"))

    columns = [("Tarih", 12, day), ("Kalem", 20, text), ("Açıklama", 30, text), ("Yöntem", 11, text),
               ("Giriş (₺)", 13, money), ("Çıkış (₺)", 13, money)]
    for col, (title, width, kind) in enumerate(columns):
        moves.set_column(col, col, width)
        moves.write(0, col, title, head)
        for row in range(1, MOVES + 1):
            moves.write_blank(row, col, None, kind)
    for row, (when, item, note, method, received, spent) in enumerate(SAMPLES, start=1):
        moves.write_datetime(row, 0, at(when), day)
        for col, value in ((1, item), (2, note), (3, method)):
            moves.write_string(row, col, value, text) if value else None
        for col, value in ((4, received), (5, spent)):
            moves.write_number(row, col, value, money) if value else None
    items = INCOME + EXPENSE + NEUTRAL
    moves.write_column(1, 8, items)
    moves.set_column(8, 8, 16, None, {"hidden": True})
    for col, source, title in (
        (1, f"=$I$2:$I${len(items) + 1}", "Kalem"),
        (3, METHODS, "Yöntem"),
    ):
        moves.data_validation(1, col, MOVES, col, {
            "validate": "list", "source": source, "error_title": title, "error_message": f"{title} alanını listeden seçin.",
        })
    moves.data_validation(1, 4, MOVES, 5, {
        "validate": "decimal", "criteria": ">=", "value": 0,
        "error_title": "Tutar", "error_message": "Tutarı eksi işareti koymadan yazın; çıkışsa Çıkış sütununa.",
    })
    # Gelir kalemi Çıkış'a, gider kalemi Giriş'e yazılırsa veya ikisi birden doluysa.
    last_income = len(INCOME) + 1
    moves.conditional_format(1, 0, MOVES, 5, {
        "type": "formula",
        "criteria": f'=OR(AND($E2<>"",$F2<>""),AND($F2<>"",COUNTIF($I$2:$I${last_income},$B2)>0),'
                    f'AND($E2<>"",COUNTIF($I${last_income + 1}:$I${len(items) + 1},$B2)>0))',
        "format": book.add_format({"bg_color": CLASH}),
    })
    moves.freeze_panes(1, 0)
    moves.autofilter(0, 0, MOVES, 5)

    day_columns = [("Tarih", 12, day), ("Devir (₺)", 12, money), ("Nakit giriş (₺)", 12, money), ("Nakit çıkış (₺)", 12, money),
                   ("Kasada olması gereken (₺)", 15, money), ("Sayılan nakit (₺)", 12, money), ("Fark (₺)", 11, money),
                   ("Fark açıklaması", 28, text), ("Kart (₺)", 12, money), ("Havale (₺)", 12, money)]
    days.set_row(0, 48)
    for col, (title, width, _) in enumerate(day_columns):
        days.set_column(col, col, width)
        days.write(0, col, title, head if col in (0, 5, 7) else auto)

    def total(column: str, n: int, method: str) -> str:
        last = MOVES + 1
        return f"SUMIFS(Kasa!${column}$2:${column}${last},Kasa!$A$2:$A${last},$A{n},Kasa!$D$2:$D${last},\"{method}\")"

    def summed(when: date, method: str, index: int) -> int:
        return sum(s[index] for s in SAMPLES if s[0] == when and s[3] == method)

    carried = OPENING
    for row in range(1, DAYS + 1):
        n = row + 1
        values: list[object] = [""] * 6
        for col in (0, 5, 7):
            days.write_blank(row, col, None, day_columns[col][2])
        if row <= len(COUNTS):
            when, counted, note = COUNTS[row - 1]
            received, spent = summed(when, CASH, 4), summed(when, CASH, 5)
            expected = carried + received - spent
            days.write_datetime(row, 0, at(when), day)
            days.write_number(row, 5, counted, money)
            if note:
                days.write_string(row, 7, note, text)
            values = [carried, received, spent, expected, counted - expected]
            values += [summed(when, CARD, 4) - summed(when, CARD, 5), summed(when, TRANSFER, 4) - summed(when, TRANSFER, 5)]
            carried = counted
        else:
            values = [""] * 7
        if row == 1:
            days.write_number(row, 1, OPENING, money)
        else:
            days.write_formula(row, 1, f'=IF(A{n}="","",IF(F{row}="",E{row},F{row}))', money, values[0])
        for col, formula, value in (
            (2, total("E", n, CASH), values[1]),
            (3, total("F", n, CASH), values[2]),
            (4, f"B{n}+C{n}-D{n}", values[3]),
            (8, f'{total("E", n, CARD)}-{total("F", n, CARD)}', values[5]),
            (9, f'{total("E", n, TRANSFER)}-{total("F", n, TRANSFER)}', values[6]),
        ):
            days.write_formula(row, col, f'=IF(A{n}="","",{formula})', money, value)
        days.write_formula(row, 6, f'=IF(OR(A{n}="",F{n}=""),"",F{n}-E{n})', money, values[4])
    days.conditional_format(1, 6, DAYS, 6, {
        "type": "formula", "criteria": '=AND($G2<>"",ROUND($G2,2)<>0)', "format": book.add_format({"bg_color": CLASH}),
    })
    days.conditional_format(1, 5, DAYS, 5, {
        "type": "formula", "criteria": '=AND($A2<>"",$F2="")', "format": book.add_format({"bg_color": LAST}),
    })
    days.data_validation(1, 0, DAYS, 0, {
        "validate": "custom", "value": f"=COUNTIF($A$2:$A${DAYS + 1},A2)=1",
        "error_title": "Tarih", "error_message": "Bu gün için zaten bir satır var.",
    })
    days.freeze_panes(1, 1)

    months.set_column(0, 0, 22)
    months.set_column(1, 13, 10.5)
    label, bold = fmt(), fmt(bold=True)
    sum_money = fmt(bold=True, num_format="#,##0", align="right")
    plain_money = fmt(num_format="#,##0;-#,##0;-", align="right")
    months.write(0, 0, "Yıl", bold)
    months.write_number(0, 1, D1.year, fmt(bold=True, num_format="0", align="left", bg_color=LAST))
    months.write(2, 0, "Kalem", head)
    for col, name in enumerate([*MONTHS, "Toplam"], start=1):
        months.write(2, col, name, head)

    def month_sum(item: str, month: int) -> int:
        return sum(s[4] + s[5] for s in SAMPLES if s[1] == item and s[0].month == month)

    def letter(col: int) -> str:
        return "ABCDEFGHIJKLMN"[col]

    row = 3
    totals: dict[str, tuple[int, list[int]]] = {}
    for group, names, column in (("Gelir", INCOME, "E"), ("Gider", EXPENSE, "F"), ("Gider sayılmayan", NEUTRAL, "F")):
        first = row
        for item in names:
            months.write(row, 0, item, label)
            for month in range(1, 13):
                last = MOVES + 1
                months.write_formula(
                    row, month,
                    f"=SUMIFS(Kasa!${column}$2:${column}${last},Kasa!$B$2:$B${last},$A{row + 1},"
                    f'Kasa!$A$2:$A${last},">="&DATE($B$1,{month},1),Kasa!$A$2:$A${last},"<"&DATE($B$1,{month + 1},1))',
                    plain_money, month_sum(item, month),
                )
            months.write_formula(row, 13, f"=SUM(B{row + 1}:M{row + 1})", sum_money, sum(month_sum(item, m) for m in range(1, 13)))
            row += 1
        months.write(row, 0, f"{group} toplamı", bold)
        sums = [sum(month_sum(i, m) for i in names) for m in range(1, 13)]
        sums.append(sum(sums))
        for col in range(1, 14):
            months.write_formula(row, col, f"=SUM({letter(col)}{first + 1}:{letter(col)}{row})", sum_money, sums[col - 1])
        totals[group] = (row + 1, sums)
        row += 2
    months.write(row, 0, "Kalan (gelir - gider)", book.add_format({**BASE, "bold": True, "font_color": PETROL, "top": 1}))
    result = book.add_format({**BASE, "bold": True, "font_color": PETROL, "top": 1, "num_format": "#,##0", "align": "right"})
    (income_row, income), (expense_row, expense) = totals["Gelir"], totals["Gider"]
    for col in range(1, 14):
        months.write_formula(
            row, col, f"={letter(col)}{income_row}-{letter(col)}{expense_row}", result, income[col - 1] - expense[col - 1]
        )
    months.freeze_panes(3, 1)
    for sheet in (moves, days, months):
        sheet.set_landscape()
        sheet.set_paper(9)
        sheet.fit_to_pages(1, 0)
    for sheet in (moves, days):
        sheet.repeat_rows(0)

    help_sheet(book, "Kasa defteri şablonu nasıl kullanılır", HELP, "omvila.com.tr/rehber/gunluk-kasa-defteri")
    book.close()
    mark_empty_results(OUT)


if __name__ == "__main__":
    main()
