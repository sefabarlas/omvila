#!/usr/bin/env bash
# Yük testi için yerel ortam: ayrı PostgreSQL (55432), migration ve demo verisi.
# API'yi ayrıca başlatın (README "Çalıştırma"). Geliştirme veritabanına (5432) dokunmaz.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
PORT="${YUK_PG_PORT:-55432}"
NAME="omvila-yuk-pg"

if ! docker ps --format '{{.Names}}' | grep -qx "$NAME"; then
  docker rm -f "$NAME" >/dev/null 2>&1 || true
  docker run -d --name "$NAME" \
    -e POSTGRES_DB=omvila -e POSTGRES_USER=omvila_migrator -e POSTGRES_PASSWORD=dev_only_password \
    -p "$PORT:5432" -v "$ROOT/api/db/init:/docker-entrypoint-initdb.d:ro" \
    postgres:17 -c max_connections=200 >/dev/null
fi
until docker exec "$NAME" pg_isready -U omvila_migrator -d omvila >/dev/null 2>&1; do sleep 1; done

# shellcheck source=/dev/null
source "$(dirname "$0")/env.sh"
cd "$ROOT/api"
dotnet run --project src/Omvila.Host -c Release -- --role=migrate
dotnet run --project src/Omvila.Host -c Release -- --role=seed --reset
echo "Hazır: PostgreSQL $PORT, demo markası kuafor-defne"
