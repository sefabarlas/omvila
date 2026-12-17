#!/usr/bin/env bash
# Web imajlarının çalışma zamanı ayarını dener (ADR-0013): aynı imaj verilen adresle açılır ve adresi tarayıcıya verir;
# adres verilmezse açılmaz. `imajlar` iş akışı bunu GHCR'a itmeden önce çalıştırır; yerelde de çalışır.
#   deploy/web/smoke.sh <salon-panel|platform-panel|rezervasyon|tanitim> <imaj>
set -euo pipefail

service=${1:?servis}
image=${2:?imaj}
api=https://api.ornek.test
panel=https://salon.ornek.test
site=https://r.ornek.test
name=omvila-smoke-$service-$$

fail() { echo "HATA ($service): $*" >&2; docker logs "$name" 2>&1 | tail -20 >&2 || true; exit 1; }
cleanup() { docker rm -f "$name" >/dev/null 2>&1 || true; }
trap cleanup EXIT

case $service in
  salon-panel | platform-panel) port=8080 env=(-e "API_URL=$api") ;;
  tanitim) port=8080 env=(-e "API_URL=$api" -e "PANEL_URL=$panel") ;;
  rezervasyon) port=3000 env=(-e "API_URL=$api" -e "SITE_URL=$site") ;;
  *) echo "Bilinmeyen servis: $service" >&2; exit 2 ;;
esac

# Adres verilmezse kapsayıcı açılmaz (deploy/web/baslat.sh).
if docker run --rm "$image" >/dev/null 2>&1; then
  fail "API_URL olmadan açıldı"
fi

docker run -d --name "$name" -p "127.0.0.1::$port" "${env[@]}" "$image" >/dev/null
url="http://$(docker port "$name" "$port" | head -1)"
for _ in $(seq 1 30); do
  curl -fsS -o /dev/null "$url/" 2>/dev/null && break
  sleep 1
done
curl -fsS -o /dev/null "$url/" || fail "açılmadı"

expect_body() { # yol, beklenen metin
  local body
  body=$(curl -fsS "$url$1") || fail "$1 yanıt vermedi"
  grep -qF -- "$2" <<<"$body" || fail "$1 içinde yok: $2"
}

case $service in
  salon-panel | platform-panel)
    expect_body /config.js "window.__OMVILA_CONFIG__={\"apiUrl\":\"$api\"};"
    expect_body / '<script src="/config.js"></script>'
    ;;
  tanitim)
    expect_body /config.json "{\"apiUrl\":\"$api\"}"
    location=$(curl -fsS -o /dev/null -w '%{redirect_url}' "$url/giris/")
    [ "$location" = "$panel/giris" ] || fail "/giris/ → $location"
    location=$(curl -fsS -o /dev/null -w '%{redirect_url}' "$url/kayit")
    [ "$location" = "$panel/kayit" ] || fail "/kayit → $location"
    ;;
  rezervasyon)
    expect_body / "window.__OMVILA_CONFIG__={\"apiUrl\":\"$api\"}"
    ;;
esac
echo "Tamam: $service ($image)"
