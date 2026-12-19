#!/usr/bin/env bash
# Aylık geri yükleme provası (docs/mimari/canli-ortam.md § 5). Canlı sunucuda, canlıdan yalıtılmış geçici kapsayıcılarda:
#  1. Canlıda tablo satır sayıları ve hedef an alınır, WAL kapatılıp arşivlenir.
#  2. Son tam yedek boş bir birime çekilir (backup-fetch), hedef ana PITR yapılır (ayrı ağ, port yok, arşiv kapalı).
#  3. Satır sayıları karşılaştırılır; aynı api imajıyla migrate ("yeni migration yok") ve api /health/ready 200 denenir;
#     şifreli IBAN'lar canlının anahtarıyla çözülür (değer yazdırılmaz, yalnız sayı; sunucuda python3-cryptography).
#  4. Süre yazılır, geçici kapsayıcı, birim ve dosyalar silinir.
# Veri sunucudan çıkmaz (yurt dışı aktarım yok); WAL-G'nin mevcut anahtarı kullanılır. Prova api'si worker çalıştırmaz.
# Fark: hedef andan sonraki milisaniyelerde yazılan kayıt (ör. infra.job_runs) kaynak sayımına girebilir; PITR doğrudur.
#
#   ssh deploy@<sunucu> /srv/omvila/app/deploy/production/backup/prova.sh
set -euo pipefail

pg() { docker exec -u postgres omvila-production-postgres-1 "$@" </dev/null; }
pgi() { docker exec -i -u postgres "$1" psql -At; }
work=$(mktemp -d /tmp/omvila-prova.XXXXXX)
cleanup() {
  docker rm -f omvila-prova-api omvila-prova-pg >/dev/null 2>&1 || true
  docker volume rm omvila-prova-pgdata >/dev/null 2>&1 || true
  docker network rm omvila-prova >/dev/null 2>&1 || true
  rm -rf "$work"
}
trap cleanup EXIT

pgi omvila-production-postgres-1 > "$work/count.sql" <<'SQL'
select string_agg(format('select %L, count(*) from %I.%I', schemaname||'.'||relname, schemaname, relname), ' union all ' order by schemaname, relname) || ';'
from pg_stat_user_tables;
SQL
pg psql -Atc "select pg_switch_wal()" >/dev/null; sleep 3
target=$(pg psql -Atc "select now()")
pgi omvila-production-postgres-1 < "$work/count.sql" | sort > "$work/kaynak.txt"
pg psql -Atc "select pg_switch_wal()" >/dev/null; sleep 8
echo "Hedef an: $target ($(wc -l < "$work/kaynak.txt") tablo)"

start=$(date +%s)
img=$(docker inspect omvila-production-postgres-1 --format '{{.Config.Image}}')
docker inspect omvila-production-postgres-1 --format '{{range .Config.Env}}{{println .}}{{end}}' \
  | grep -E '^(WALG_|AWS_|PGHOST=|PGUSER=|PGDATABASE=)' > "$work/walg.env"
chmod 600 "$work/walg.env"
docker network create omvila-prova >/dev/null
docker volume create omvila-prova-pgdata >/dev/null
docker run --rm --env-file "$work/walg.env" -v omvila-prova-pgdata:/var/lib/postgresql/data --user root "$img" sh -c \
  'chown postgres:postgres /var/lib/postgresql/data && chmod 700 /var/lib/postgresql/data && su postgres -s /bin/sh -c "wal-g backup-fetch /var/lib/postgresql/data LATEST" && touch /var/lib/postgresql/data/recovery.signal && chown postgres /var/lib/postgresql/data/recovery.signal' \
  2>&1 | tail -1
docker run -d --name omvila-prova-pg --network omvila-prova --env-file "$work/walg.env" \
  -v omvila-prova-pgdata:/var/lib/postgresql/data \
  -v /srv/omvila/app/deploy/production/postgresql.conf:/etc/postgresql/postgresql.conf:ro "$img" \
  postgres -c config_file=/etc/postgresql/postgresql.conf -c archive_mode=off \
  -c "recovery_target_time=$target" -c recovery_target_action=promote >/dev/null
state=t
for _ in $(seq 150); do
  state=$(docker exec -u postgres omvila-prova-pg psql -Atc "select pg_is_in_recovery()" </dev/null 2>/dev/null || echo t)
  [ "$state" = f ] && break; sleep 2
done
[ "$state" = f ] || { echo "Kurtarma bitmedi"; docker logs --tail 20 omvila-prova-pg; exit 1; }
echo "Geri yükleme: $(( $(date +%s) - start )) sn"
docker logs omvila-prova-pg 2>&1 | grep -E 'recovery stopping' || true

pgi omvila-prova-pg < "$work/count.sql" | sort > "$work/hedef.txt"
if diff "$work/kaynak.txt" "$work/hedef.txt" > "$work/fark.txt"; then
  echo "Satır sayıları: hepsi aynı"
else
  echo "Satır sayısı farkları (kaynak < > geri yüklenen):"; cat "$work/fark.txt"
fi

# api imajı canlının ortamıyla, veritabanı adresi prova kapsayıcısına çevrilerek çalışır (PEM çok satırlı: env dosyası yerine -e).
run_api() {
  python3 - "$@" <<'PY'
import json, os, subprocess, sys
role, detach = sys.argv[1], "--detach" in sys.argv
info = json.loads(subprocess.check_output(["docker", "inspect", "omvila-production-api-1"]))[0]
env, names = dict(os.environ), []
for item in info["Config"]["Env"]:
    k, v = item.split("=", 1)
    if k in ("PATH", "HOME", "HOSTNAME"):
        continue
    env[k] = v.replace("Host=postgres;", "Host=omvila-prova-pg;")
    names.append(k)
cmd = ["docker", "run", "--network", "omvila-prova"] + (["-d", "--name", "omvila-prova-" + role] if detach else ["--rm"])
for k in names:
    cmd += ["-e", k]
os.execvpe("docker", cmd + [info["Config"]["Image"], "--role=" + role], env)
PY
}
grep ef_migrations "$work/hedef.txt" > "$work/mig-once.txt"
run_api migrate > /dev/null 2>&1
pgi omvila-prova-pg < "$work/count.sql" | sort | grep ef_migrations > "$work/mig-sonra.txt"
if diff -q "$work/mig-once.txt" "$work/mig-sonra.txt" >/dev/null; then echo "migrate: yeni migration yok"; else echo "migrate: migration uygulandı (yedek eski sürümde)"; fi
run_api api --detach > /dev/null
health=starting
for _ in $(seq 40); do
  health=$(docker inspect omvila-prova-api --format '{{.State.Health.Status}}'); [ "$health" = healthy ] && break; sleep 3
done
echo "api /health/ready: $health"
[ "$health" = healthy ] || exit 1
# Şifreli IBAN geri yüklenen veritabanında canlının anahtarıyla çözülüyor mu (IbanProtector biçimi; değer yazdırılmaz).
docker exec -u postgres omvila-prova-pg psql -At -F'|' -c "select brand_id, encode(iban_encrypted,'hex'), iban_last4 from tenancy.brand_bank_accounts" </dev/null > "$work/iban.txt"
python3 - "$work/iban.txt" <<'PY'
import base64, json, subprocess, sys, uuid
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
env = dict(e.split("=", 1) for e in json.loads(subprocess.check_output(["docker", "inspect", "omvila-production-api-1"]))[0]["Config"]["Env"])
aes = AESGCM(base64.b64decode(env["Tenancy__IbanEncryptionKey"]))
ok = total = 0
for line in open(sys.argv[1]).read().split():
    brand, hexdata, last4 = line.split("|")
    total += 1
    data = bytes.fromhex(hexdata)
    try:
        iban = aes.decrypt(data[1:13], data[29:] + data[13:29], uuid.UUID(brand).bytes_le).decode("ascii")
        r = iban[4:] + iban[:4]
        valid = data[0] == 1 and iban.startswith("TR") and len(iban) == 26 and int("".join(str(int(c, 36)) for c in r)) % 97 == 1
        ok += valid and iban[-4:] == last4
    except Exception:
        pass
print(f"IBAN çözme: {ok}/{total} kayıt çözüldü, sağlama ve son 4 hane tutuyor")
PY
echo "Prova tamam: toplam $(( $(date +%s) - start )) sn. Sonucu canli-ortam.md § 5 prova tablosuna yazın."
