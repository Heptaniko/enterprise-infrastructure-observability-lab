# PostgreSQL backup and restore runbook

## Scope and warning

These scripts use the PostgreSQL credentials already configured in the local Compose environment. Backups are written to the ignored local `backups/` directory. They are not encrypted or copied off-host. This is a lab workflow, not a production backup strategy.

A restore overwrites database objects represented by the dump. Stop API writes first and confirm that the selected backup is the intended recovery point.

## Create a backup

From the repository root:

```bash
bash scripts/backup-postgres.sh
```

The script creates a timestamped compressed SQL dump and checks that it is non-empty.

## Restore a backup

```bash
bash scripts/restore-postgres.sh backups/ops_lab_TIMESTAMP.sql.gz
```

The restore script requires the exact confirmation word `RESTORE`. It stops on SQL errors. It does not automatically delete the backup.

## Verify recovery

1. Query `GET /events` before the drill and note a known event.
2. Create a backup.
3. Add a new event using `POST /events`.
4. Restore the selected backup.
5. Query `GET /events` again and confirm that the post-backup event is absent while earlier events remain.
6. Record the backup filename, time, and observed result.

## Limitations

- No retention or off-site copy is configured.
- No encryption is applied.
- The script assumes Docker Compose and gzip are installed on the host.
- A backup is only useful after a restore has been tested.

## Automated integration drill

GitHub Actions runs `scripts/backup-restore-smoke-test.sh` against its disposable CI database. The script creates a backup, inserts a post-backup marker, restores the backup, and verifies that the earlier event remains while the later event is gone.

**This script is destructive.** It drops and recreates the public schema through the restore script. Run it only against a disposable lab database.
