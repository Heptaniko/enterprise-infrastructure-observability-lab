#!/usr/bin/env bash
set -Eeuo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 backups/ops_lab_TIMESTAMP.sql.gz" >&2
  exit 2
fi

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
backup="$1"
[[ "$backup" = /* ]] || backup="${ROOT_DIR}/$backup"
[[ -f "$backup" && -s "$backup" ]] || { echo "Backup file missing or empty: $backup" >&2; exit 1; }
if ! gzip -t "$backup"; then
  echo "Backup archive is corrupt; refusing to modify the database." >&2
  exit 1
fi

echo "WARNING: this DROPS and recreates the public schema in the configured database."
read -r -p "Type RESTORE to continue: " confirmation
[[ "$confirmation" == "RESTORE" ]] || { echo "Restore cancelled."; exit 1; }

docker compose -f "${ROOT_DIR}/docker-compose.yml" exec -T db sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "DROP SCHEMA public CASCADE; CREATE SCHEMA public;"'
gzip -dc "$backup" | docker compose -f "${ROOT_DIR}/docker-compose.yml" exec -T db sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"'
echo "Restore completed from: $backup"
