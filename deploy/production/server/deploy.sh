#!/usr/bin/env bash
# Canlı sunucudaki dağıtım komutu (docs/mimari/canli-ortam.md § 4; aynı imaj kuralı, ADR-0013). Sunucuda
# /srv/omvila/bin/deploy olarak kuruludur; her başarılı dağıtımın sonunda kendini yeni sürümden günceller.
#
#   deploy <40 haneli commit> api=sha256:… salon-panel=sha256:… platform-panel=sha256:… rezervasyon=sha256:… tanitim=sha256:…
#
# İki yoldan çağrılır:
#  - GitHub Actions (canli-dagitim iş akışı, Environment "production" onayıyla): yalnız bu komuta yetkili anahtar,
#    authorized_keys'te command="/srv/omvila/bin/deploy" ile; argümanlar SSH_ORIGINAL_COMMAND'den gelir.
#  - Elle: deploy/production/deploy.sh (geliştirici bilgisayarından) → ssh deploy@<sunucu> /srv/omvila/bin/deploy …
# İki yol da özetleri commit'in test ortamındaki dağıtım kaydından alır (deploy/production/tested-images.sh).
#
# Yalnız main'e birleşmiş commit ve bilinen beş servisin sha256 özeti kabul edilir; imaj adını komut kurar
# (ghcr.io/sefabarlas/omvila-<servis>@<özet>), çekilen imajın revizyon etiketi commit'le karşılaştırılır. Uygulama
# derlenmez. Kaynak arşivi compose, Caddyfile, izleme ve yedek dosyaları için indirilir. İmajlar çekilip denetlenene
# kadar çalışan yığına dokunulmaz.
# Geri dönüş: önceki commit'le yeniden dağıtın (migration'lar geriye uyumlu yazılır).
set -euo pipefail

repo=sefabarlas/omvila
registry=ghcr.io/sefabarlas
services=(api salon-panel platform-panel rezervasyon tanitim)
dir=/srv/omvila

usage() {
  echo "Kullanım: deploy <40 haneli commit> api=sha256:<64> salon-panel=… platform-panel=… rezervasyon=… tanitim=…" >&2
  exit 2
}

if [ "$#" -eq 0 ]; then
  # Zorunlu komut (authorized_keys command=): argümanlar istemcinin gönderdiği satırda. Kelimelere bölünür, joker yok.
  set -f
  # shellcheck disable=SC2086 # kelimelere bölünmesi istenir; her parça aşağıda biçimle denetlenir
  set -- ${SSH_ORIGINAL_COMMAND:-}
  set +f
fi
[ "$#" -eq $((1 + ${#services[@]})) ] || usage
rev=$1
shift
[[ $rev =~ ^[0-9a-f]{40}$ ]] || usage

declare -A digests=()
for arg in "$@"; do
  [[ $arg =~ ^([a-z-]+)=(sha256:[0-9a-f]{64})$ ]] || usage
  service=${BASH_REMATCH[1]}
  [[ " ${services[*]} " == *" $service "* ]] || { echo "Bilinmeyen servis: $service" >&2; exit 2; }
  [ -z "${digests[$service]:-}" ] || { echo "Servis iki kez verildi: $service" >&2; exit 2; }
  digests[$service]=${BASH_REMATCH[2]}
done

exec 9> "$dir/deploy.lock"
flock -n 9 || { echo "Başka bir dağıtım sürüyor." >&2; exit 3; }

# compare/<commit>...main: "ahead" (main önde) veya "identical" ise commit main'in atasıdır.
status=$(curl -fsS -H 'Accept: application/vnd.github+json' "https://api.github.com/repos/$repo/compare/$rev...main" \
  | python3 -c 'import json, sys; print(json.load(sys.stdin)["status"])')
case $status in
  ahead | identical) ;;
  *) echo "Commit main'de değil (durum: $status); canlıya yalnız birleşmiş commit gider." >&2; exit 4 ;;
esac

short=${rev:0:12}
test "$(stat -c %a "$dir/production.env")" = 600 || { echo "production.env izni 600 olmalı" >&2; exit 1; }

echo "İndiriliyor: $short"
rm -rf "$dir/app.new"
mkdir -p "$dir/app.new"
curl -fsSL "https://codeload.github.com/$repo/tar.gz/$rev" | tar -xz -C "$dir/app.new" --strip-components=1
echo "$short" > "$dir/app.new/REVISION"

echo "Çekiliyor: $short"
{
  echo "# $short; /srv/omvila/bin/deploy yazdı (ADR-0013)"
  for service in "${services[@]}"; do
    ref=$registry/omvila-$service@${digests[$service]}
    docker pull -q "$ref" >/dev/null || { echo "Çekilemedi: $ref" >&2; exit 1; }
    label=$(docker image inspect -f '{{index .Config.Labels "org.opencontainers.image.revision"}}' "$ref")
    [ "$label" = "$rev" ] || { echo "$ref revizyon etiketi '$label', beklenen $rev" >&2; exit 1; }
    echo "$(echo "$service" | tr 'a-z-' 'A-Z_')_IMAGE=$ref"
  done
} > "$dir/app.new/release.env"

compose() { docker compose -f deploy/production/compose.yml --env-file ../production.env --env-file release.env "$@"; }

cd "$dir"
rm -rf app.prev
[ -d app ] && mv app app.prev
mv app.new app
cd app
echo "Başlatılıyor: $short"
# Canlı compose'ta `build` bölümü yok: uygulama imajları release.env'deki özetlerle, postgres compose'taki özetle gelir.
if ! compose up -d --remove-orphans --wait --wait-timeout 300; then
  echo "Yığın sağlıklı açılmadı. Günlük: cd $dir/app && docker compose -f deploy/production/compose.yml --env-file ../production.env --env-file release.env logs migrate api worker" >&2
  exit 1
fi
# Caddyfile, postgresql.conf ve izleme yapılandırmaları bağlama ile takılı; app dizini yer değiştirince çalışan kapsayıcı
# eski dosyayı görür. postgres yeniden başlatılmaz (kesinti); izleme hizmetleri ve Caddy yeni dosyayı okusun diye başlar.
monitoring=$(compose config --services | grep -xE 'otel-collector|prometheus|loki|alertmanager|grafana' || true)
# shellcheck disable=SC2086 # hizmet adları boşlukla ayrık liste
compose restart caddy $monitoring >/dev/null
docker image prune -f >/dev/null
# Canlıda imaj derlenmez (A9, ADR-0013); A9 öncesi derlemelerden kalan önbellek diski doldurmuştu (2026-12-19, 44 GB).
docker builder prune -af >/dev/null
compose ps --format '{{.Service}} {{.Status}}'
# Komutun kendisi de sürümle gelir.
install -m 0755 "$dir/app/deploy/production/server/deploy.sh" "$dir/bin/deploy"
echo "Dağıtıldı: $short"
