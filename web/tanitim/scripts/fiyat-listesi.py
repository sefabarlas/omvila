"""Rehberdeki kuaför ve berber fiyat listesi şablonunu üretir: public/rehber/omvila-fiyat-listesi.xlsx (T-190).

Çalıştırma randevu-defteri.py ile aynıdır. Fiyat sütunu boştur; fiyatı salon yazar (öneri verilmez).
"""

from datetime import datetime

from sablon_ortak import BASE, LINE, OUT_DIR, PETROL, header, help_sheet, mark_empty_results, new_book

OUT = OUT_DIR / "omvila-fiyat-listesi.xlsx"
# Liste tek A4 yaprağa sığar; Hizmetler sayfasında daha çok satır olsa da ilk LIST_ROWS hizmet yazdırılır.
ROWS, LIST_ROWS = 100, 45
SERVICES = [
    ("Kuaför", ["Saç kesimi, yıkama dâhil", "Fön, omuz hizasına kadar", "Fön, uzun saç", "Dip boya, 3 cm’ye kadar", "Tüm boya",
                "Röfle", "Balyaj, kısa saç", "Balyaj, uzun saç", "Keratin bakımı, fön dâhil", "Topuz", "Gelin saçı"]),
    ("Berber", ["Saç kesimi", "Sakal tıraşı", "Saç ve sakal", "Çocuk kesimi", "Saç yıkama", "Cilt bakımı"]),
    ("Güzellik salonu", ["Manikür", "Pedikür", "Kalıcı oje", "Kaş alma", "Kirpik lifting", "Cilt bakımı", "Ağda"]),
]
HELP = [
    "1. Hizmetler sayfasında süre ve fiyat sütunlarını doldurun. Sunmadığınız hizmetin satırını silin, yenisini alta ekleyin.",
    "2. Aynı başlığı yazdığınız hizmetler listede bir araya gelir. Başlık sırası, sayfada ilk geçtikleri sıradır.",
    "3. Liste sayfasında işletme adını ve fiyatların başladığı tarihi yazın. Hizmetler kendiliğinden gelir.",
    "4. Liste sayfasını A4 yazdırın ya da PDF olarak kaydedin. Tek yaprağa en çok 45 hizmet sığar.",
    "5. Fiyatları vergiler dâhil yazın. Fiyat değişince tarihi yenileyin ve eski çıktıyı kaldırın.",
]


def main() -> None:
    book = new_book(OUT, "Fiyat listesi", datetime(2026, 12, 27))
    cell = {**BASE, "bottom": 1, "bottom_color": LINE}
    head = header(book)
    text = book.add_format(cell)
    number = book.add_format({**cell, "num_format": "0", "align": "left"})
    money = book.add_format({**cell, "num_format": "#,##0", "align": "left"})

    services, sheet = book.add_worksheet("Hizmetler"), book.add_worksheet("Liste")

    for col, (title, width) in enumerate([("Başlık", 20), ("Hizmet", 36), ("Süre (dk)", 11), ("Fiyat (₺)", 12), ("Sıra", 8)]):
        services.set_column(col, col, width)
        services.write(0, col, title, head)
    services.set_column(4, 4, 8, None, {"hidden": True})
    items = [(group, name) for group, names in SERVICES for name in names]
    first = {group: next(i for i, item in enumerate(items, start=1) if item[0] == group) for group, _ in SERVICES}
    for row in range(1, ROWS + 1):
        n = row + 1
        group, name = items[row - 1] if row <= len(items) else (None, None)
        services.write(row, 0, group, text)
        services.write(row, 1, name, text)
        services.write_blank(row, 2, None, number)
        services.write_blank(row, 3, None, money)
        # Başlığın ilk geçtiği satır × 1000 + kendi satırı: aynı başlık bir arada, sayfadaki sırayla.
        services.write_formula(
            row, 4, f'=IF(B{n}="","",IF(A{n}="",ROW(),MATCH(A{n},$A$2:$A${ROWS + 1},0))*1000+ROW())', None,
            first[group] * 1000 + n if group else "",
        )
    services.freeze_panes(1, 0)

    sheet.hide_gridlines(2)
    for col, width in enumerate((26, 42, 12, 16)):
        sheet.set_column(col, col, width)
    sheet.set_row(0, 36)
    title = book.add_format({**BASE, "bold": True, "font_size": 22, "font_color": PETROL})
    sheet.merge_range(0, 0, 0, 3, "İşletmenizin adı", title)
    sheet.write(1, 0, "Fiyat listesi", book.add_format({**BASE, "bold": True, "font_size": 14}))
    sheet.write(2, 0, "Fiyatların başladığı tarih", book.add_format(BASE))
    sheet.write_datetime(2, 1, datetime(2027, 1, 1), book.add_format({**BASE, "num_format": "dd.mm.yyyy", "align": "left"}))
    sheet.write(3, 0, "Fiyatlara tüm vergiler dâhildir.", book.add_format(BASE))
    for col, name in enumerate(("", "Hizmet", "Süre")):
        sheet.write(5, col, name, head)
    right = header(book)
    right.set_align("right")
    sheet.write(5, 3, "Fiyat", right)
    # Çizgi yalnız dolu satırda (koşullu biçim); boş satırlar baskıda görünmez.
    plain = book.add_format(BASE)
    strong = book.add_format({**BASE, "bold": True, "font_color": PETROL})
    minutes = book.add_format({**BASE, "num_format": '0 "dk"', "align": "left"})
    price = book.add_format({**BASE, "num_format": '#,##0 "₺"', "align": "right"})
    span = "Hizmetler!${0}$2:${0}$" + str(ROWS + 1)
    sheet.write(5, 5, "Satır")
    sheet.set_column(5, 6, 8, None, {"hidden": True})
    for index in range(1, LIST_ROWS + 1):
        row, n = index + 5, index + 6
        group, name = items[index - 1] if index <= len(items) else ("", "")
        # F: Hizmetler'deki kaçıncı satır; G: o satırın başlığı.
        keys = span.format("E")
        sheet.write_formula(row, 5, f'=IFERROR(MATCH(SMALL({keys},{index}),{keys},0),"")', None, index if name else "")
        sheet.write_formula(row, 6, f'=IF(F{n}="","",INDEX({span.format("A")},F{n})&"")', None, group)
        shown = group if index == 1 or (name and items[index - 2][0] != group) else ""
        sheet.write_formula(row, 0, f'=IF(G{n}="","",IF(G{n}=G{n - 1},"",G{n}))', strong, shown)
        sheet.write_formula(row, 1, f'=IF(F{n}="","",INDEX({span.format("B")},F{n}))', plain, name)
        for col, letter, kind in ((2, "C", minutes), (3, "D", price)):
            source = f'INDEX({span.format(letter)},F{n})'
            sheet.write_formula(row, col, f'=IF(F{n}="","",IF({source}="","",{source}))', kind, "")
    sheet.conditional_format(6, 0, LIST_ROWS + 5, 3, {
        "type": "formula", "criteria": '=$F7<>""', "format": book.add_format({"bottom": 1, "bottom_color": LINE}),
    })
    sheet.set_paper(9)
    sheet.fit_to_pages(1, 1)
    sheet.center_horizontally()
    sheet.print_area(0, 0, LIST_ROWS + 5, 3)

    help_sheet(book, "Fiyat listesi şablonu nasıl kullanılır", HELP, "omvila.com.tr/rehber/kuafor-fiyat-listesi")
    book.close()
    mark_empty_results(OUT)


if __name__ == "__main__":
    main()
