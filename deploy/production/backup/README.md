# Canlı veritabanı yedeği

Tasarım ve hedefler: [docs/mimari/canli-ortam.md](../../../docs/mimari/canli-ortam.md) § 5. Özet:

- **Sürekli:** PostgreSQL her WAL dosyasını en geç 60 saniyede WAL-G ile `omvila-prod-backup` kovasına gönderir (`archive_command`, `../postgresql.conf`). Yedek istemci tarafında libsodium ile şifrelidir.
- **Günlük (03:30 Europe/Istanbul):** `backup.sh` WAL-G tam yedek alır, 7 günlük yerel `pg_dump` yazar, sonra 15'ten eski tam yedekleri siler. Silme `S3_ENABLE_VERSIONING=disabled` ile çalışır: yalnız silme işareti konur. Bu ayar olmadan WAL-G kilitli sürümü silmeye çalışır, `AccessDenied` alır ve betik düşer.
- **Koruma:** Kovada nesne kilidi var (14 gün, Governance). Sunucu ele geçirilse bile son 14 günün yedeği silinemez.

## Kurulum (bir kez, sunucuda)

1. `production.env` içinde `S3_BACKUP_ACCESS_KEY`, `S3_BACKUP_SECRET_KEY` ve `WALG_LIBSODIUM_KEY` dolu olmalı.
2. Zamanlayıcıyı kurun:

   ```bash
   sudo install -m 644 /srv/omvila/app/deploy/production/backup/omvila-backup.{service,timer} /etc/systemd/system/
   sudo systemctl daemon-reload && sudo systemctl enable --now omvila-backup.timer
   ```

3. İlk yedeği elle alın ve sonucu okuyun:

   ```bash
   sudo systemctl start omvila-backup.service && journalctl -u omvila-backup -n 30 --no-pager
   ```

## Denetim

```bash
cd /srv/omvila/app
c="docker compose -f deploy/production/compose.yml --env-file ../production.env --env-file release.env"
$c exec -T -u postgres postgres wal-g backup-list                                    # tam yedekler
$c exec -T -u postgres postgres psql -Atc "select * from pg_stat_archiver"           # son arşivlenen WAL, hata sayısı
```

`failed_count` artıyorsa arşiv başarısızdır. PostgreSQL gönderilemeyen WAL'ı silmez, disk dolabilir. Önce günlüğe bakın (`$c logs postgres`).

## Geri yükleme

Aylık prova: `/srv/omvila/app/deploy/production/backup/prova.sh`. Betik canlı sunucuda yalıtılmış kapsayıcılara geri yükler, satır sayılarını karşılaştırır, `migrate` ve api sağlığını dener, sonra her şeyi siler. Sonuç canli-ortam.md § 5'teki tabloya yazılır.

Gerçek bir geri yükleme (canlı veri kaybı) elle yapılır. Belirli bir ana geri yükleme özeti:

1. Boş bir veri biriminde `wal-g backup-fetch /var/lib/postgresql/data LATEST` çalıştırın (postgres kullanıcısıyla).
2. Veri klasörüne `recovery.signal` dosyası koyun.
3. PostgreSQL'i `-c recovery_target_time='<UTC zaman>' -c recovery_target_action=promote -c archive_mode=off` ile açın. `restore_command` zaten `postgresql.conf`'ta tanımlı.
4. Doğrulayın, sonra `archive_mode`'u geri açın. Geri yüklenen sunucu yeni bir zaman çizgisiyle (timeline) arşive yazar.

Yerel pg_dump'tan dönüş: `$c exec -T postgres pg_restore -U omvila_migrator -d omvila --clean --if-exists < /srv/omvila/backups/<dosya>.dump`

`docker compose down -v` ve `docker volume rm` canlıda **yasaktır**: `pgdata` canlı veritabanıdır.
