#!/usr/bin/env bash
# Canlı ortama dağıtım (docs/mimari/canli-ortam.md § 4). Geçici akış: imajlar sunucuda derlenir (test ortamındaki
# deploy/staging/deploy.sh gibi). CI'da derlenip GHCR'dan özetle çekilen onaylı akış gelince bu betik ona dönüşür.
#
#   PRODUCTION_SSH=deploy@<sunucu> deploy/production/deploy.sh <revizyon>
#
# Revizyon zorunludur ve origin/main'de olmalıdır: canlıya yalnız birleşmiş commit gider, işlenmemiş değişiklik gitmez.
# Sunucuda: $PRODUCTION_DIR/app (REVISION dosyasıyla), $PRODUCTION_DIR/production.env (600). Önceki kopya app.prev'de.
# Geri dönüş: önceki revizyonla betiği yeniden çalıştırın (migration'lar geriye uyumlu yazılır; § 4 Migration).
set -euo pipefail

: "${PRODUCTION_SSH:?PRODUCTION_SSH=deploy@<sunucu> verin}"
: "${1:?Revizyon verin (origin/main üzerindeki bir commit)}"
PRODUCTION_DIR=${PRODUCTION_DIR:-/srv/omvila}

cd "$(git rev-parse --show-toplevel)"
git fetch -q origin main
rev=$(git rev-parse --verify "$1^{commit}")
if ! git merge-base --is-ancestor "$rev" origin/main; then
  echo "Hata: $1 origin/main'de değil; canlıya yalnız birleşmiş commit gider." >&2
  exit 1
fi
short=$(git rev-parse --short=12 "$rev")

read -r -p "Canlıya dağıtılacak: $short ($(git log -1 --format=%s "$rev")). Devam? [evet/hayır] " answer
[ "$answer" = "evet" ] || { echo "Vazgeçildi."; exit 1; }

echo "Kopyalanıyor: $short → $PRODUCTION_SSH:$PRODUCTION_DIR/app.new"
git archive --format=tar "$rev" | ssh "$PRODUCTION_SSH" \
  "set -e; rm -rf '$PRODUCTION_DIR/app.new'; mkdir -p '$PRODUCTION_DIR/app.new'; tar -x -C '$PRODUCTION_DIR/app.new'; echo '$short' > '$PRODUCTION_DIR/app.new/REVISION'"

ssh "$PRODUCTION_SSH" bash -s -- "$PRODUCTION_DIR" "$short" <<'REMOTE'
set -euo pipefail
dir=$1 short=$2
export TAG=$short
compose() { docker compose -f deploy/production/compose.yml --env-file ../production.env "$@"; }
test "$(stat -c %a "$dir/production.env")" = 600 || { echo "production.env izni 600 olmalı" >&2; exit 1; }
cd "$dir/app.new"
echo "Derleniyor: $short"
compose build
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
# Caddyfile ve postgresql.conf bağlama ile takılı; app dizini yer değiştirince çalışan kapsayıcı eski dosyayı görür.
compose restart caddy >/dev/null
docker image prune -f >/dev/null
compose ps --format '{{.Service}} {{.Status}}'
echo "Dağıtıldı: $short"
REMOTE
