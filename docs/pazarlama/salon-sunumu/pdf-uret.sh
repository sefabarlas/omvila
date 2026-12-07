#!/usr/bin/env bash
# sunum.html → OMVILA-salon-sunumu.pdf (A4 yatay). Chrome yüklü olmalı.
# İletişim bilgisi depoda yazılmaz: ILETISIM_EPOSTA (zorunlu), ILETISIM_AD ve ILETISIM_TELEFON
# (isteğe bağlı; boşsa satırda yer almaz) ortamdan ya da bu klasördeki iletisim.env'den (git'e girmez) okunur.
set -euo pipefail
cd "$(dirname "$0")"
[ -f iletisim.env ] && . ./iletisim.env
: "${ILETISIM_EPOSTA:?ILETISIM_EPOSTA tanımlı değil}"
export ILETISIM_AD="${ILETISIM_AD:-}" ILETISIM_TELEFON="${ILETISIM_TELEFON:-}" ILETISIM_EPOSTA
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
GECICI=".sunum-uretim.html"
trap 'rm -f "$GECICI"' EXIT
python3 - "$GECICI" <<'PY'
import html, os, sys
e = {k: html.escape(os.environ[k]) for k in ("ILETISIM_AD", "ILETISIM_TELEFON", "ILETISIM_EPOSTA")}
s = open("sunum.html", encoding="utf-8").read()
ad = e["ILETISIM_AD"]
s = s.replace("{AD}", f'<p style="font-size:17px; font-weight:600; margin-top:10px">{ad}</p>' if ad else "")
s = s.replace("{ILETISIM}", " · ".join(x for x in (e["ILETISIM_TELEFON"], e["ILETISIM_EPOSTA"]) if x))
open(sys.argv[1], "w", encoding="utf-8").write(s)
PY
"$CHROME" --headless=new --disable-gpu --no-pdf-header-footer --allow-file-access-from-files \
  --virtual-time-budget=5000 --print-to-pdf="${CIKTI:-$PWD/OMVILA-salon-sunumu.pdf}" "file://$PWD/$GECICI" 2>/dev/null
echo "OMVILA-salon-sunumu.pdf üretildi"
