#!/usr/bin/env bash
# Canlı veritabanının günlük yedeği (docs/mimari/canli-ortam.md § 5). systemd: omvila-backup.timer (03:30 Europe/Istanbul).
#  1. WAL-G tam yedek (backup-push) nesne deposuna; şifreli. WAL arşivi ayrıca sürekli akar (archive_command).
#  2. 15'ten eski tam yedekler WAL-G'den silinir (14 günlük PITR). Kova nesne kilitli: silinenler silme işareti olarak kalır,
#     kilit (14 gün) dolunca yaşam döngüsü kuralı temizler.
#  3. Yerel pg_dump (özel biçim) /srv/omvila/backups'a, 7 gün: nesne deposuna erişilemezse hızlı geri dönüş.
# Kuru çalıştırma yok; elle: sudo systemctl start omvila-backup.service && journalctl -u omvila-backup -n 50
set -euo pipefail

dir=${PRODUCTION_DIR:-/srv/omvila}
cd "$dir/app"
export TAG
TAG=$(cat REVISION)
compose() { docker compose -f deploy/production/compose.yml --env-file ../production.env "$@"; }
pg() { compose exec -T -u postgres postgres "$@"; }

echo "WAL-G tam yedek başlıyor"
pg wal-g backup-push /var/lib/postgresql/data
pg wal-g delete retain FULL 15 --confirm
echo "WAL-G yedekleri:"
pg wal-g backup-list | tail -n 3

out="$dir/backups/omvila-$(date -u +%Y%m%d-%H%M).dump"
mkdir -p "$dir/backups"
umask 077
pg pg_dump -U omvila_migrator -d omvila -Fc > "$out.tmp"
mv "$out.tmp" "$out"
find "$dir/backups" -name 'omvila-*.dump' -mtime +7 -delete
echo "yerel yedek: $out ($(du -h "$out" | cut -f1))"
