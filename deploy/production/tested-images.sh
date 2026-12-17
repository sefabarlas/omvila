#!/usr/bin/env bash
# Bir commit'in test sunucusunda denenmiş imaj özetleri (aynı imaj kuralı, ADR-0013). deploy/staging/deploy.sh başarılı
# her dağıtımdan sonra GitHub'da `test` ortamına bir dağıtım kaydı açar; kaydın payload.images'ı beş servisin özetidir.
# Bu betik commit'in son başarılı `test` kaydını bulur ve canlı dağıtım komutunun argümanlarını yazar:
#   api=sha256:… salon-panel=sha256:… platform-panel=sha256:… rezervasyon=sha256:… tanitim=sha256:…
# Kayıt yoksa (commit testte denenmediyse) hata verir. `gh` oturumu gerekir (Actions'ta GH_TOKEN, deployments: read).
# Bir kez `success` almış kayıt yeter: GitHub yeni kayıt açılınca öncekini `inactive` yapar, ama o imajlar testte
# denenmiştir (geri dönüş bunlarla yapılır).
#   deploy/production/tested-images.sh <40 haneli commit>
#   deploy/production/tested-images.sh --son    # testte en son başarıyla denenen commit'in kimliği
set -euo pipefail

repo=${GITHUB_REPOSITORY:-sefabarlas/omvila}

# Kayıt geçerliyse beş özeti yazar: en az bir `success` durumu ve beş servisin özeti.
format='.payload.images // {} | [to_entries[] | select(.key | test("^(api|salon-panel|platform-panel|rezervasyon|tanitim)$"))
  | select(.value | test("^sha256:[0-9a-f]{64}$")) | "\(.key)=\(.value)"] | select(length == 5) | sort | join(" ")'
tested() {
  local id=$1
  [ "$(gh api "repos/$repo/deployments/$id/statuses?per_page=100" --jq 'any(.[]; .state == "success")')" = true ] \
    && gh api "repos/$repo/deployments/$id" --jq "$format"
}

# Kayıtlar yeniden eskiye; biçimi bozuk olan atlanır.
if [ "${1:-}" = "--son" ]; then
  while read -r id sha; do
    if [ -n "$(tested "$id" || true)" ]; then
      echo "$sha"
      exit 0
    fi
  done < <(gh api "repos/$repo/deployments?environment=test&per_page=30" --jq '.[] | "\(.id) \(.sha)"')
  echo "Test ortamında başarılı dağıtım kaydı yok. Önce: deploy/staging/deploy.sh" >&2
  exit 1
fi

rev=${1:-}
[[ $rev =~ ^[0-9a-f]{40}$ ]] || { echo "Kullanım: tested-images.sh <40 haneli commit> | --son" >&2; exit 2; }
for id in $(gh api "repos/$repo/deployments?environment=test&sha=$rev&per_page=100" --jq '.[].id'); do
  images=$(tested "$id" || true)
  if [ -n "$images" ]; then
    echo "$images"
    exit 0
  fi
done

echo "${rev:0:12} test ortamında denenmemiş (başarılı dağıtım kaydı yok). Önce: deploy/staging/deploy.sh $rev" >&2
exit 1
