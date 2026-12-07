#!/usr/bin/env bash
# N uydurma telefon için rezervasyon jetonu üretir (kod iste → sahte SMS günlüğünden kodu oku → doğrula).
# Yalnız yük testi ortamında (ortam.sh): kod infra.dev_sms_log'dan okunur. Çıktı: jetonlar.json
# Kullanım: scripts/yuk-testi/jetonlar.sh [adet] (varsayılan 50)
set -euo pipefail

API="${API_URL:-http://localhost:5090}"
N="${1:-50}"
OUT="$(dirname "$0")/jetonlar.json"
SLUG="${BRAND_SLUG:-kuafor-defne}"
PG="docker exec omvila-yuk-pg psql -U omvila_migrator -d omvila -At -c"

BRANCH="$(curl -sf "$API/api/v1/public/brands/$SLUG" | python3 -c 'import json,sys;print(json.load(sys.stdin)["branches"][0]["id"])')"

# Uydurma numaralar: +90 555 9xx xx xx (gerçek kişi yok; demo verisinin 555 000 aralığından ayrı). Telefon başına
# saatlik kod sınırına takılmamak için her çalıştırma rastgele bir başlangıçtan sayar.
BASE=$(( RANDOM * 30 % 900000 ))
phone() { printf '+905559%06d' $(( (BASE + $1) % 1000000 )); }

declare -a OTP
for i in $(seq 1 "$N"); do
  OTP[$i]="$(curl -sf -X POST "$API/api/v1/public/otp/request" -H 'Content-Type: application/json' -H 'X-Client: booking-page' \
    -d "{\"phone\":\"$(phone "$i")\",\"branchId\":\"$BRANCH\"}" | python3 -c 'import json,sys;print(json.load(sys.stdin)["challenge"]["otpId"])')"
done

sleep 3 # DispatchNotifications sahte SMS'leri yazsın

echo "[" >"$OUT"
for i in $(seq 1 "$N"); do
  p="$(phone "$i")"
  code="$($PG "SELECT substring(body from '[0-9]{6}') FROM infra.dev_sms_log WHERE phone_e164 = '$p' ORDER BY sent_utc DESC LIMIT 1")"
  token="$(curl -sf -X POST "$API/api/v1/public/otp/verify" -H 'Content-Type: application/json' -H 'X-Client: booking-page' \
    -d "{\"otpId\":\"${OTP[$i]}\",\"code\":\"$code\"}" | python3 -c 'import json,sys;print(json.load(sys.stdin)["bookingToken"])')"
  sep=","; [ "$i" -eq "$N" ] && sep=""
  echo "  \"$token\"$sep" >>"$OUT"
done
echo "]" >>"$OUT"
echo "$N jeton: $OUT"
