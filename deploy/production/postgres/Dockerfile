# Canlı PostgreSQL: resmî imaj + WAL-G (sürekli WAL arşivi ve günlük tam yedek; docs/mimari/canli-ortam.md § 5).
# Hem taban imaj hem WAL-G ikilisi sabit: imaj özetle, ikili yayımlanan sha256 ile doğrulanır.
# WAL-G yükseltmesi: sürümü ve özeti (…tar.gz.sha256 dosyasından) birlikte değiştirin; sonra yedek ve geri yükleme denenir.
FROM postgres:17.12@sha256:00bac32e99d4924150fa2a55aa5ae7ef0cea493b04f9484af55219ca20152a57

# Taban imajda kök sertifikalar yok; WAL-G nesne deposuna HTTPS ile bağlanır ve sertifikayı doğrulamalıdır.
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates \
 && rm -rf /var/lib/apt/lists/*

ARG WALG_VERSION=v3.0.10
ADD --checksum=sha256:03ead332e08282be8e57dc10762fd2c418ba6a38262f6e3d096252ef45339fd5 \
    https://github.com/wal-g/wal-g/releases/download/${WALG_VERSION}/wal-g-pg-24.04-amd64.tar.gz /tmp/wal-g.tar.gz
RUN tar -xzf /tmp/wal-g.tar.gz -C /tmp \
 && install -m 0755 /tmp/wal-g-pg-24.04-amd64 /usr/local/bin/wal-g \
 && rm -f /tmp/wal-g.tar.gz /tmp/wal-g-pg-24.04-amd64 \
 && wal-g --version
