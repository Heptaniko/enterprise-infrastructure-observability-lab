#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
BACKUP_DIR="${ROOT_DIR}/backups"
mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"

timestamp="$(date -u +%Y%m%dT%H%M%SZ)"
output="${BACKUP_DIR}/ops_lab_${timestamp}.sql.gz"
temporary="${output}.tmp"
cleanup() { rm -f "$temporary"; }
trap cleanup EXIT

docker compose -f "${ROOT_DIR}/docker-compose.yml" exec -T db \
  sh -c 'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" --no-owner --no-acl' |
  gzip -9 > "$temporary"

test -s "$temporary"
gzip -t "$temporary"
mv -- "$temporary" "$output"
trap - EXIT
echo "Backup created and gzip-verified: $output"
