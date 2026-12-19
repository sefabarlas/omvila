#!/usr/bin/env bash
# Test ortamına dağıtım (docs/mimari/test-ortami.md § Güncelleme; aynı imaj kuralı, ADR-0013).
#
#   STAGING_SSH=deploy@<sunucu> deploy/staging/deploy.sh [commit]           # olağan yol: GHCR imajları
#   STAGING_SSH=deploy@<sunucu> deploy/staging/deploy.sh --derle [revizyon] # birleşmemiş dalı denemek: sunucuda derle
#
# Olağan yol: commit (varsayılan origin/main) main'de olmalı ve `imajlar` iş akışı onun imajlarını GHCR'a itmiş olmalı.
# Sunucu imajları commit etiketiyle çeker, her imajın revizyon etiketini commit'le karşılaştırır, çekilen özetleri
# app/release.env'ye yazar ve yığını bu özetlerle açar (derleme yok). Başarılı dağıtımdan sonra GitHub'da `test`
# ortamına dağıtım kaydı açılır; kayıtta beş imajın özeti vardır. `canli-dagitim` yalnız böyle kaydı olan commit'i
# ve yalnız bu özetleri canlıya çıkarır. Kayıt için `gh` oturumu gerekir (gh auth status).
#
# --derle: eski yol. Revizyon (varsayılan HEAD) git archive ile kopyalanır, imajlar sunucuda derlenir. Kayıt açılmaz;
# bu dağıtım canlıya gidemez. İşlenmemiş yerel değişiklikler gönderilmez.
#
# Sunucuda: $STAGING_DIR/app (çalışan kopya; REVISION, release.env), $STAGING_DIR/staging.env (gizli değerler, 600).
# Migration'lar migrate hizmetiyle kendiliğinden uygulanır; demo verisine dokunulmaz.
# Geri dönüş: önceki commit'i yeniden dağıtın (GHCR'daki imajlar kalır; aynı özet yeniden çekilir).
set -euo pipefail

: "${STAGING_SSH:?STAGING_SSH=deploy@<sunucu> verin}"
STAGING_DIR=${STAGING_DIR:-/srv/omvila}
repo=sefabarlas/omvila

build=false
if [ "${1:-}" = "--derle" ]; then
  build=true
  shift
fi

cd "$(git rev-parse --show-toplevel)"
if $build; then
  rev=$(git rev-parse --verify "${1:-HEAD}^{commit}")
  if [ -z "${1:-}" ] && [ -n "$(git status --porcelain --untracked-files=no)" ]; then
    echo "Uyarı: işlenmemiş değişiklikler gönderilmez; yalnız ${rev:0:12}." >&2
  fi
else
  git fetch -q origin main
  rev=$(git rev-parse --verify "${1:-origin/main}^{commit}")
  if ! git merge-base --is-ancestor "$rev" origin/main; then
    echo "Hata: ${rev:0:12} origin/main'de değil; GHCR'da imajı yok. Birleşmemiş dal için: --derle" >&2
    exit 1
  fi
  gh auth status >/dev/null 2>&1 || { echo "Hata: gh oturumu yok (dağıtım kaydı açılamaz): gh auth login" >&2; exit 1; }
fi
short=${rev:0:12}

echo "Kopyalanıyor: $short → $STAGING_SSH:$STAGING_DIR/app.new"
git archive --format=tar "$rev" | ssh "$STAGING_SSH" \
  "set -e; rm -rf '$STAGING_DIR/app.new'; mkdir -p '$STAGING_DIR/app.new'; tar -x -C '$STAGING_DIR/app.new'; echo '$short' > '$STAGING_DIR/app.new/REVISION'"

# Hazırlık yeni kopyada yapılır (çekme veya derleme); çalışan yığın bitene kadar eski imajlarla sürer.
ssh "$STAGING_SSH" bash -s -- "$STAGING_DIR" "$rev" "$build" <<'REMOTE'
set -euo pipefail
dir=$1 rev=$2 build=$3 short=${2:0:12}
registry=ghcr.io/sefabarlas
compose() {
  if [ -f release.env ]; then
    docker compose -f deploy/staging/compose.yml --env-file ../staging.env --env-file release.env "$@"
  else
    TAG=$short docker compose -f deploy/staging/compose.yml --env-file ../staging.env "$@"
  fi
}
cd "$dir/app.new"
if [ "$build" = true ]; then
  echo "Derleniyor: $short"
  compose build
else
  echo "Çekiliyor: $short"
  {
    echo "# $short; deploy/staging/deploy.sh yazdı (ADR-0013)"
    for service in api salon-panel platform-panel rezervasyon tanitim; do
      ref=$registry/omvila-$service:$rev
      docker pull -q "$ref" >/dev/null || { echo "Çekilemedi: $ref (imajlar iş akışı bitti mi, paket herkese açık mı?)" >&2; exit 1; }
      label=$(docker image inspect -f '{{index .Config.Labels "org.opencontainers.image.revision"}}' "$ref")
      [ "$label" = "$rev" ] || { echo "$ref revizyon etiketi '$label', beklenen $rev" >&2; exit 1; }
      digest=$(docker image inspect -f '{{range .RepoDigests}}{{println .}}{{end}}' "$ref" | grep -m1 "^$registry/omvila-$service@sha256:")
      var=$(echo "$service" | tr 'a-z-' 'A-Z_')_IMAGE
      echo "$var=$digest"
    done
  } > release.env.tmp
  mv release.env.tmp release.env
fi
cd "$dir"
rm -rf app.prev
[ -d app ] && mv app app.prev
mv app.new app
cd app
echo "Başlatılıyor: $short"
if ! compose up -d --no-build --remove-orphans --wait --wait-timeout 300; then
  echo "Yığın sağlıklı açılmadı. Günlük: cd $dir/app && docker compose -f deploy/staging/compose.yml --env-file ../staging.env --env-file release.env logs migrate api worker" >&2
  exit 1
fi
# Caddyfile ve izleme yapılandırmaları bağlama ile takılı; app dizini yer değiştirince çalışan kapsayıcı eski dosyayı görür.
# Eski bir commit'e geri dönüşte izleme hizmetleri tanımlı olmayabilir: yalnız tanımlı olanlar.
monitoring=$(compose config --services | grep -xE 'otel-collector|prometheus|loki|alertmanager|grafana' || true)
# shellcheck disable=SC2086 # hizmet adları boşlukla ayrık liste
compose restart caddy $monitoring >/dev/null
docker image prune -f >/dev/null
# Derleme önbelleği yalnız --derle içindir (olağan dağıtım GHCR'dan çeker); 7 günden eskisi silinir (2026-12-19: 66 GB birikmişti).
docker builder prune -af --filter until=168h >/dev/null
compose ps --format '{{.Service}} {{.Status}}'
echo "Dağıtıldı: $short"
REMOTE

$build && exit 0

# Dağıtım kaydı (GitHub › Environments › test): canli-dagitim özetleri buradan okur.
images=$(ssh "$STAGING_SSH" cat "$STAGING_DIR/app/release.env" | python3 -c '
import json, re, sys
images = {}
for line in sys.stdin:
    m = re.fullmatch(r"([A-Z_]+)_IMAGE=ghcr\.io/sefabarlas/omvila-([a-z-]+)@(sha256:[0-9a-f]{64})", line.strip())
    if m:
        images[m.group(2)] = m.group(3)
if sorted(images) != ["api", "platform-panel", "rezervasyon", "salon-panel", "tanitim"]:
    sys.exit(f"release.env eksik: {sorted(images)}")
print(json.dumps(images))
')
id=$(python3 -c 'import json, sys; print(json.dumps({"ref": sys.argv[1], "environment": "test", "auto_merge": False,
  "required_contexts": [], "production_environment": False, "description": "deploy/staging/deploy.sh (ADR-0013)",
  "payload": {"images": json.loads(sys.argv[2])}}))' "$rev" "$images" \
  | gh api -X POST "repos/$repo/deployments" --input - --jq .id)
gh api -X POST "repos/$repo/deployments/$id/statuses" -f state=success \
  -f environment_url=https://salon.test.omvila.com.tr -f description="$short" >/dev/null
echo "Dağıtım kaydı açıldı (test, #$id): $short canlıya çıkabilir (canli-dagitim)."
