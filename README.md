# Enterprise Infrastructure & Observability Lab

A local enterprise-style operations lab built with Docker Compose, FastAPI, PostgreSQL, Nginx, Prometheus, Grafana, Loki, and Node Exporter. Ansible, Terraform, log shipping, and CI foundations are included for staged expansion.

## Start
1. Copy `.env.example` to `.env` and change both passwords.
2. Run `docker compose up -d --build`.
3. Check `docker compose ps`.

Open: app `http://localhost`, Prometheus `http://localhost:9090`, Grafana `http://localhost:3000`, Loki readiness `http://localhost:3100/ready`.

Grafana provisions Prometheus and Loki data sources plus the version-controlled **Operations Lab — Infrastructure Overview** dashboard automatically.

## Scope and safety
This is a local lab, not a production deployment. Do not expose it publicly. Change example passwords. Never commit `.env`, secrets, or Terraform state. Do not run `docker compose down -v` unless you intend to delete persistent data.

## Roadmap
- [x] Initial Compose architecture and API instrumentation
- [x] Metrics and log storage configuration
- [x] CI validation foundation
- [x] Provisioned Grafana infrastructure dashboard
- [ ] Validate dashboard on target laptop and capture evidence
- [ ] Add Grafana Alloy log shipping and operational alert rules
- [ ] Connect FastAPI to PostgreSQL with a tested persistence path
- [ ] Configure a dedicated Linux VM with Ansible
- [ ] Provision an isolated environment with Terraform
- [ ] Perform backup/restore and failure-recovery drills
