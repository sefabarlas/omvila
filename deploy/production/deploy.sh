#!/usr/bin/env bash
# Canlıya elle dağıtım (yedek yol; olağan yol GitHub Actions "canli-dagitim" iş akışı, docs/mimari/canli-ortam.md § 4).
# Commit'in testte denenmiş imaj özetlerini bulur (tested-images.sh) ve sunucudaki /srv/omvila/bin/deploy komutunu
# (deploy/production/server/deploy.sh) onlarla çağırır: imajları GHCR'dan özetle çeker ve yığını günceller.
#
#   PRODUCTION_SSH=deploy@<sunucu> deploy/production/deploy.sh [commit]   # boş: testte en son denenen commit
set -euo pipefail

: "${PRODUCTION_SSH:?PRODUCTION_SSH=deploy@<sunucu> verin}"

cd "$(git rev-parse --show-toplevel)"
git fetch -q origin main
if [ -n "${1:-}" ]; then
  rev=$(git rev-parse --verify "$1^{commit}")
else
  rev=$(deploy/production/tested-images.sh --son)
fi
if ! git merge-base --is-ancestor "$rev" origin/main; then
  echo "Hata: ${rev:0:12} origin/main'de değil; canlıya yalnız birleşmiş commit gider." >&2
  exit 1
fi
images=$(deploy/production/tested-images.sh "$rev")
echo "Testte denenmiş özetler:"
tr ' ' '\n' <<<"$images" | sed 's/^/  /'

read -r -p "Canlıya dağıtılacak: ${rev:0:12} ($(git log -1 --format=%s "$rev")). Devam? [evet/hayır] " answer
[ "$answer" = "evet" ] || { echo "Vazgeçildi."; exit 1; }

# shellcheck disable=SC2086 # özetler ayrı argüman olarak gider
ssh "$PRODUCTION_SSH" /srv/omvila/bin/deploy "$rev" $images
