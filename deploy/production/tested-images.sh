#!/usr/bin/env bash
# Bir commit'in test sunucusunda denenmiş imaj özetleri (aynı imaj kuralı, ADR-0013). deploy/staging/deploy.sh başarılı
# her dağıtımdan sonra GitHub'da `test` ortamına bir dağıtım kaydı açar; kaydın payload.images'ı beş servisin özetidir.
# Bu betik commit'in son başarılı `test` kaydını bulur ve canlı dağıtım komutunun argümanlarını yazar:
#   api=sha256:… salon-panel=sha256:… platform-panel=sha256:… rezervasyon=sha256:… tanitim=sha256:…
# Kayıt yoksa (commit testte denenmediyse) hata verir. `gh` oturumu gerekir (Actions'ta GH_TOKEN, deployments: read).
#   deploy/production/tested-images.sh <40 haneli commit>
set -euo pipefail

rev=${1:-}
repo=${GITHUB_REPOSITORY:-sefabarlas/omvila}
[[ $rev =~ ^[0-9a-f]{40}$ ]] || { echo "Kullanım: tested-images.sh <40 haneli commit>" >&2; exit 2; }

# Kayıtlar yeniden eskiye; payload'ı biçimi bozuk olan atlanır.
format='.payload.images // {} | [to_entries[] | select(.key | test("^(api|salon-panel|platform-panel|rezervasyon|tanitim)$"))
  | select(.value | test("^sha256:[0-9a-f]{64}$")) | "\(.key)=\(.value)"] | select(length == 5) | sort | join(" ")'
for id in $(gh api "repos/$repo/deployments?environment=test&sha=$rev&per_page=100" --jq '.[].id'); do
  state=$(gh api "repos/$repo/deployments/$id/statuses?per_page=1" --jq '.[0].state // ""')
  [ "$state" = success ] || continue
  images=$(gh api "repos/$repo/deployments/$id" --jq "$format")
  if [ -n "$images" ]; then
    echo "$images"
    exit 0
  fi
done

echo "${rev:0:12} test ortamında denenmemiş (başarılı dağıtım kaydı yok). Önce: deploy/staging/deploy.sh $rev" >&2
exit 1
