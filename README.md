# Enterprise Infrastructure & Observability Lab

A local enterprise-style operations lab built with Docker Compose, FastAPI, PostgreSQL, Nginx, Prometheus, Grafana, Loki, Grafana Alloy, and Node Exporter. Ansible and Terraform foundations are included for staged expansion.

## Start
1. Copy `.env.example` to `.env` and change both passwords.
2. Run `docker compose up -d --build`.
3. Check `docker compose ps`.

Open: app `http://localhost`, Prometheus `http://localhost:9090`, Grafana `http://localhost:3000`, Loki readiness `http://localhost:3100/ready`, Alloy UI `http://localhost:12345/graph`.

Grafana provisions Prometheus and Loki data sources plus the version-controlled **Operations Lab — Infrastructure Overview** dashboard automatically. Alloy discovers Docker containers and forwards their logs to Loki. Prometheus evaluates infrastructure and API alert rules; inspect active rules and alerts at `http://localhost:9090/alerts`.

## API operations
- `GET /health`: application liveness.
- `GET /db/health`: PostgreSQL connectivity.
- `POST /events`: persist an event, JSON body `{"message":"example event"}`.
- `GET /events`: list the latest 100 persisted events.
- `GET /metrics`: Prometheus metrics.

## Security notes
This is a local lab, not a production deployment. Do not expose it publicly. Change example passwords. Never commit `.env`, secrets, or Terraform state. Do not run `docker compose down -v` unless you intend to delete persistent data.

Alloy mounts the Docker Engine socket to discover and read container logs. Access to this socket can grant control over the Docker daemon; run this lab only on a trusted local machine and do not expose the Alloy UI or Docker socket to untrusted networks.

## Roadmap
- [x] Initial Compose architecture and API instrumentation
- [x] Prometheus metrics and Loki storage
- [x] CI validation foundation
- [x] Provisioned Grafana infrastructure dashboard
- [x] Grafana Alloy Docker log collection pipeline
- [x] Prometheus infrastructure and API alert rules
- [x] FastAPI PostgreSQL connectivity and event persistence
- [ ] Validate Alloy ingestion, dashboard and alert evaluation on target laptop
- [ ] Configure a dedicated Linux VM with Ansible
- [ ] Provision an isolated environment with Terraform
- [ ] Perform backup/restore and failure-recovery drills
