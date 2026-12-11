#!/usr/bin/env bash
# Canlı sunucudaki dağıtım komutu (docs/mimari/canli-ortam.md § 4). Sunucuda /srv/omvila/bin/deploy olarak kuruludur;
# her başarılı dağıtımın sonunda kendini yeni sürümden günceller.
#
# İki yoldan çağrılır:
#  - GitHub Actions (canli-dagitim iş akışı, Environment "production" onayıyla): yalnız bu komuta yetkili anahtar,
#    authorized_keys'te command="/srv/omvila/bin/deploy" ile; commit SSH_ORIGINAL_COMMAND'den gelir.
#  - Elle: deploy/production/deploy.sh (geliştirici bilgisayarından) → ssh deploy@<sunucu> /srv/omvila/bin/deploy <commit>
#
# Yalnız main'e birleşmiş, 40 haneli bir commit kabul edilir. Kaynak GitHub'dan o commit'in arşivi olarak indirilir
# (depo herkese açık), imajlar sunucuda derlenir; çalışan yığın derleme bitene kadar eski imajlarla sürer.
# Geri dönüş: önceki commit'le yeniden dağıtın (migration'lar geriye uyumlu yazılır).
set -euo pipefail

repo=sefabarlas/omvila
dir=/srv/omvila
rev=${1:-${SSH_ORIGINAL_COMMAND:-}}
rev=${rev//[[:space:]]/}

if [[ ! $rev =~ ^[0-9a-f]{40}$ ]]; then
  echo "Kullanım: deploy <40 haneli commit>" >&2
  exit 2
fi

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

export TAG=$short
compose() { docker compose -f deploy/production/compose.yml --env-file ../production.env "$@"; }

cd "$dir/app.new"
echo "Derleniyor: $short"
compose build --quiet
cd "$dir"
rm -rf app.prev
[ -d app ] && mv app app.prev
mv app.new app
cd app
echo "Başlatılıyor: $short"
if ! compose up -d --remove-orphans --wait --wait-timeout 300; then
  echo "Yığın sağlıklı açılmadı. Günlük: cd $dir/app && TAG=$short docker compose -f deploy/production/compose.yml --env-file ../production.env logs migrate api worker" >&2
  exit 1
fi
# Caddyfile, postgresql.conf ve izleme yapılandırmaları bağlama ile takılı; app dizini yer değiştirince çalışan kapsayıcı
# eski dosyayı görür. postgres yeniden başlatılmaz (kesinti); izleme hizmetleri ve Caddy yeni dosyayı okusun diye başlar.
# Eski bir commit'e geri dönüşte izleme hizmetleri tanımlı olmayabilir: yalnız tanımlı olanlar.
monitoring=$(compose config --services | grep -xE 'otel-collector|prometheus|loki|alertmanager|grafana' || true)
# shellcheck disable=SC2086 # hizmet adları boşlukla ayrık liste
compose restart caddy $monitoring >/dev/null
docker image prune -f >/dev/null
compose ps --format '{{.Service}} {{.Status}}'
# Komutun kendisi de sürümle gelir; eski bir commit geri dağıtılırsa (dosya yoksa) mevcut komut kalır.
if [ -f "$dir/app/deploy/production/server/deploy.sh" ]; then
  install -m 0755 "$dir/app/deploy/production/server/deploy.sh" "$dir/bin/deploy"
fi
echo "Dağıtıldı: $short"
