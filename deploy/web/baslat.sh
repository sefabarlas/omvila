#!/bin/sh
# Web imajlarının başlatıcısı (ADR-0013, aynı imaj kuralı). İmaj ortamdan bağımsızdır; ortama bağlı adresler kapsayıcı
# ortamından okunur (Caddyfile'da {$API_URL}, rezervasyon sunucusunda process.env). `--`'dan önceki argümanlar zorunlu
# değişkenlerin adlarıdır: her biri `http(s)://alan.adi[:port]` biçiminde (yol ve sonda `/` yok) değilse kapsayıcı
# açılmaz, `up --wait` dağıtımı durdurur. Biçim, değerin /config.js ve /config.json yanıtlarına kaçışsız yazılmasını da
# güvenli kılar (tırnak, ters eğik çizgi, < olamaz). `--`'dan sonrası çalıştırılacak komuttur.
#   CMD ["/usr/local/bin/omvila-baslat", "API_URL", "--", "caddy", "run", "--config", "/etc/caddy/Caddyfile"]
set -eu

while [ "$#" -gt 0 ] && [ "$1" != "--" ]; do
  name=$1
  shift
  value=
  eval "value=\${$name:-}"
  if ! printf '%s\n' "$value" | grep -Eqx 'https?://[A-Za-z0-9.-]+(:[0-9]+)?'; then
    echo "$name kökeni geçersiz: '$value' (beklenen biçim: https://api.omvila.com.tr)" >&2
    exit 1
  fi
done
[ "${1:-}" = "--" ] || { echo "Kullanım: omvila-baslat DEĞİŞKEN… -- komut…" >&2; exit 2; }
shift
exec "$@"
