#!/usr/bin/env bash
# gorusme-kagidi.html → OMVILA-satis-gorusmesi.pdf (A4 dikey, tek sayfa). Chrome yüklü olmalı.
set -euo pipefail
cd "$(dirname "$0")"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
"$CHROME" --headless=new --disable-gpu --no-pdf-header-footer --allow-file-access-from-files \
  --virtual-time-budget=5000 --print-to-pdf="$PWD/OMVILA-satis-gorusmesi.pdf" "file://$PWD/gorusme-kagidi.html" 2>/dev/null
echo "OMVILA-satis-gorusmesi.pdf üretildi"
