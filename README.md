# Enterprise Infrastructure & Observability Lab

A local enterprise-style infrastructure and operations lab. It combines Docker Compose, FastAPI, PostgreSQL, Nginx, Prometheus, Grafana, Loki, Grafana Alloy and Node Exporter, with an Ansible baseline for a separate Linux VM.

The goal is to practise the operational lifecycle: deploy services, monitor health and performance, centralise logs, detect failures, persist application events, and recover data from a backup.

## Architecture

- **Nginx + FastAPI:** local HTTP entry point, health endpoints, event API and Prometheus metrics.
- **PostgreSQL:** isolated database network and persistent named volume.
- **Prometheus + Node Exporter:** application and Node Exporter metrics, alert rules, optional file-based discovery for a separate Linux VM, and 15-day TSDB retention.
- **Grafana:** provisioned Prometheus/Loki data sources and infrastructure dashboard.
- **Loki + Alloy:** container log collection, centralised querying and persistent Loki storage.
- **Ansible:** repeatable baseline configuration of a dedicated Ubuntu/Debian lab VM.

## Start

1. Copy `.env.example` to `.env` and replace both passwords with unique local values.
2. Run `docker compose up -d --build`.
3. Check `docker compose ps`.

Open locally: app `http://localhost`, Prometheus `http://localhost:9090`, Grafana `http://localhost:3000`, Loki readiness `http://localhost:3100/ready`, Alloy UI `http://localhost:12345/graph`.

Grafana provisions its data sources and the version-controlled **Operations Lab — Infrastructure Overview** dashboard automatically. Prometheus evaluates the rules in `config/alerts.yml`; inspect `http://localhost:9090/alerts`.

## API

- `GET /health`: application liveness.
- `GET /db/health`: PostgreSQL connectivity.
- `POST /events`: persist an event, JSON body `{"message":"example event"}`.
- `GET /events`: list the latest 100 persisted events.
- `GET /metrics`: Prometheus metrics.

## Backup and recovery

Create a compressed PostgreSQL dump:

```bash
bash scripts/backup-postgres.sh
```

Restore a selected dump (destructive; requires typing `RESTORE`):

```bash
bash scripts/restore-postgres.sh backups/ops_lab_TIMESTAMP.sql.gz
```

Follow `docs/runbooks/backup-restore.md` for verification. CI also runs a destructive backup/restore integration drill against its disposable database using `scripts/backup-restore-smoke-test.sh`; do not run that script against data you need to keep. The API and database failure drills are in `docs/runbooks/failure-recovery.md`. LogQL examples and an investigation workflow are in `docs/runbooks/log-investigation.md`.

## Linux configuration with Ansible

A baseline playbook is provided in `infra/ansible/`. It targets a dedicated Ubuntu/Debian VM, not the Docker host. To add that VM to Prometheus, add its reachable exporter address to `config/targets/linux-vm.yml` using the example format in `infra/ansible/README.md`, then reload/restart Prometheus. See the Ansible README for inventory setup, syntax validation and execution. Terraform is intentionally left as a future extension rather than represented as working infrastructure.

## What this project demonstrates

- Containerised multi-service architecture and network segmentation.
- Linux-oriented service operations and repeatable configuration management.
- Metrics, dashboards, alert rules and centralised container logs.
- API-to-database integration and persistence.
- Backup/restore procedures and controlled failure-recovery drills.
- Automated API/database tests, configuration validation, and end-to-end Docker Compose smoke tests in GitHub Actions.
- HTTP 5xx error-rate metrics and alerting; bounded Docker JSON log rotation.

## Security and limitations

This is a local learning lab, not a production deployment. Published ports bind to localhost; PostgreSQL is not published to the host. The API image runs as a non-root user and Grafana sign-up is disabled.

Alloy mounts the Docker Engine socket, which grants powerful access to the Docker daemon. Keep the stack on a trusted machine and never expose its socket or UI to untrusted networks. Local `.env` secrets are plaintext. Backups are local and unencrypted, with no retention or off-host copy. Do not commit `.env`, backup files, credentials or Terraform state. Do not run `docker compose down -v` unless you intend to delete persistent data.

## Validation status

GitHub Actions runs Python tests against PostgreSQL, validates YAML/JSON and Prometheus rules, then starts the complete Compose stack and runs end-to-end smoke checks against the API, database, Prometheus targets and provisioned Grafana dashboard. Local runtime checks, log ingestion, dashboard/alert behaviour, Ansible execution against a real VM and restore drills must be completed on the target machine before claiming operational validation. Record actual results and add screenshots under `docs/screenshots/`; do not use mock evidence.

## Suggested interview walkthrough

1. Explain the service topology and the three Compose networks.
2. Show API health, database connectivity and a persisted event.
3. Explain how Prometheus scrapes metrics and evaluates alerts.
4. Query a container log in Loki and show the Grafana dashboard.
5. Walk through an API/database failure drill and a tested backup restore.
6. Explain the Ansible playbook and its scope on the separate Linux VM.

See `docs/operations-guide.md` for routine checks and alert response, and `docs/architecture.md`, `docs/security.md` and `docs/runbooks/` for details.
