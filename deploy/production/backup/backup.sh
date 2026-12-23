#!/usr/bin/env bash
# Canlı veritabanının günlük yedeği (docs/mimari/canli-ortam.md § 5). systemd: omvila-backup.timer (03:30 Europe/Istanbul).
#  1. WAL-G tam yedek (backup-push) nesne deposuna; şifreli. WAL arşivi ayrıca sürekli akar (archive_command).
#  2. Yerel pg_dump (özel biçim) /srv/omvila/backups'a, 7 gün: nesne deposuna erişilemezse hızlı geri dönüş.
#  3. 15'ten eski tam yedekler WAL-G'den silinir (14 günlük PITR). Kova nesne kilitli: silinenler silme işareti olarak kalır,
#     kilit (14 gün) dolunca yaşam döngüsü kuralı temizler. Silme en sonda: düşerse iki yedek de alınmış olur.
#  4. Son başarı anı izleme yığınına (omvila.backup.last_success; docs/mimari/izleme.md).
# Kuru çalıştırma yok; elle: sudo systemctl start omvila-backup.service && journalctl -u omvila-backup -n 50
set -euo pipefail

dir=${PRODUCTION_DIR:-/srv/omvila}
cd "$dir/app"
# Uygulama imaj özetleri release.env'de (dağıtım komutu yazar; ADR-0013); compose onlarsız açılmaz.
compose() { docker compose -f deploy/production/compose.yml --env-file ../production.env --env-file release.env "$@"; }
pg() { compose exec -T -u postgres postgres "$@"; }

echo "WAL-G tam yedek başlıyor"
pg wal-g backup-push /var/lib/postgresql/data

out="$dir/backups/omvila-$(date -u +%Y%m%d-%H%M).dump"
mkdir -p "$dir/backups"
umask 077
pg pg_dump -U omvila_migrator -d omvila -Fc > "$out.tmp"
mv "$out.tmp" "$out"
find "$dir/backups" -name 'omvila-*.dump' -mtime +7 -delete
echo "yerel yedek: $out ($(du -h "$out" | cut -f1))"

# WAL-G sürümlü kovada varsayılan olarak sürümün kendisini siler; kilitli sürümde AccessDenied alıp betiği düşürür.
# "disabled" ile yalnız silme işareti koyar; eski sürümü kilit dolunca yaşam döngüsü kuralı temizler.
pg env S3_ENABLE_VERSIONING=disabled wal-g delete retain FULL 15 --confirm
echo "WAL-G yedekleri:"
pg wal-g backup-list | tail -n 3

# İzleme (ADR-0012, YedekEski uyarısı): son başarı anı Collector'a (yalnız 127.0.0.1). Gönderilemezse yedek yine başarılı;
# uyarı 26 saat sonra yedek gelmedi diye çalışır.
now=$(date -u +%s)
payload='{"resourceMetrics":[{"resource":{"attributes":[{"key":"service.name","value":{"stringValue":"omvila-backup"}}]},'
payload+='"scopeMetrics":[{"metrics":[{"name":"omvila.backup.last_success","unit":"s","gauge":{"dataPoints":[{"asDouble":'"$now"','
payload+='"timeUnixNano":"'"$now"'000000000"}]}}]}]}]}'
curl -fsS -m 10 -X POST -H 'Content-Type: application/json' --data "$payload" http://127.0.0.1:4318/v1/metrics >/dev/null \
  || echo "uyarı: yedek metriği izlemeye gönderilemedi" >&2
