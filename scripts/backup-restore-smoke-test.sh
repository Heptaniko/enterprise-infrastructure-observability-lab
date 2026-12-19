#!/usr/bin/env bash
# Destructive integration test: restores the disposable CI database from a fresh dump.
set -Eeuo pipefail

BASE_URL="${BASE_URL:-http://127.0.0.1}"
mkdir -p backups

baseline="backup-restore-baseline-$(date +%s)-$$"
after_backup="must-disappear-after-restore-$(date +%s)-$$"
backup_file=""

cleanup() {
  if [[ -n "$backup_file" ]]; then
    rm -f -- "$backup_file"
  fi
}
trap cleanup EXIT

curl --silent --show-error --fail -X POST "$BASE_URL/events" \
  -H 'Content-Type: application/json' \
  -d "$(python -c 'import json,sys; print(json.dumps({"message":sys.argv[1]}))' "$baseline")" >/dev/null

backup_output="$(bash scripts/backup-postgres.sh)"
printf '%s\n' "$backup_output"
backup_file="${backup_output#Backup created and gzip-verified: }"
[[ -s "$backup_file" ]] || { echo "ERROR: backup file was not created" >&2; exit 1; }

curl --silent --show-error --fail -X POST "$BASE_URL/events" \
  -H 'Content-Type: application/json' \
  -d "$(python -c 'import json,sys; print(json.dumps({"message":sys.argv[1]}))' "$after_backup")" >/dev/null

printf 'RESTORE\n' | bash scripts/restore-postgres.sh "$backup_file"

curl --silent --show-error --fail "$BASE_URL/events" |
  python -c 'import json,sys; events=json.load(sys.stdin); messages={e["message"] for e in events}; baseline,marker=sys.argv[1:]; assert baseline in messages, "pre-backup event missing after restore"; assert marker not in messages, "post-backup event unexpectedly survived restore"; print("PASS: PostgreSQL backup/restore recovered the expected point in time")' "$baseline" "$after_backup"
