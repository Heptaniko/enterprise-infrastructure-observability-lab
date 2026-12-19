# Service failure and recovery drill

## Objective

Demonstrate detection, diagnosis, and recovery of a failed service without deleting persistent data.

## Drill A: API container

1. Confirm the API is healthy with `curl -fsS http://localhost/health`.
2. Stop the API: `docker compose stop app`.
3. Check Prometheus targets and the active alert page: `http://localhost:9090/targets` and `http://localhost:9090/alerts`.
4. Inspect logs: `docker compose logs --tail=100 app prometheus alloy loki`.
5. Recover: `docker compose start app`.
6. Confirm `curl -fsS http://localhost/health` and the Prometheus target returns to UP.

Expected result: the API target becomes unavailable; after the configured alert pending period, Prometheus raises the target-down alert. The API recovers when restarted.

## Drill B: PostgreSQL

1. Check `curl -fsS http://localhost/db/health`.
2. Stop the database: `docker compose stop db`.
3. Inspect API and database logs: `docker compose logs --tail=100 app db`.
4. Start the database: `docker compose start db`.
5. Wait for the database health check, then verify `curl -fsS http://localhost/db/health`.

Expected result: database-dependent requests fail while PostgreSQL is unavailable; the database volume remains intact and requests recover after PostgreSQL starts.

## Safety

Do not use `docker compose down -v` during these drills: it removes named volumes and destroys the lab database. Record timestamps, symptoms, detection method, root cause, recovery action, and verification result in an incident note.
