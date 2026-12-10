#!/usr/bin/env bash
# Canlıya elle dağıtım (yedek yol; olağan yol GitHub Actions "canli-dagitim" iş akışı, docs/mimari/canli-ortam.md § 4).
# Sunucudaki /srv/omvila/bin/deploy komutunu (deploy/production/server/deploy.sh) çağırır: o commit'i GitHub'dan
# indirir, main'de olduğunu doğrular, imajları derler ve yığını günceller.
#
#   PRODUCTION_SSH=deploy@<sunucu> deploy/production/deploy.sh <revizyon>
set -euo pipefail

: "${PRODUCTION_SSH:?PRODUCTION_SSH=deploy@<sunucu> verin}"
: "${1:?Revizyon verin (origin/main üzerindeki bir commit)}"

cd "$(git rev-parse --show-toplevel)"
git fetch -q origin main
rev=$(git rev-parse --verify "$1^{commit}")
if ! git merge-base --is-ancestor "$rev" origin/main; then
  echo "Hata: $1 origin/main'de değil; canlıya yalnız birleşmiş commit gider." >&2
  exit 1
fi

read -r -p "Canlıya dağıtılacak: ${rev:0:12} ($(git log -1 --format=%s "$rev")). Devam? [evet/hayır] " answer
[ "$answer" = "evet" ] || { echo "Vazgeçildi."; exit 1; }

ssh "$PRODUCTION_SSH" /srv/omvila/bin/deploy "$rev"
