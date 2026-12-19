# Operations guide

This guide is the operator's entry point for routine checks and incident triage in the local lab.

## Service map

| Component | Local endpoint | Purpose |
| --- | --- | --- |
| Nginx / FastAPI | `http://localhost` | Application entry point |
| Prometheus | `http://localhost:9090` | Metrics, targets and alert evaluation |
| Grafana | `http://localhost:3000` | Dashboards and Explore |
| Loki | `http://localhost:3100/ready` | Log storage readiness |
| Alloy | `http://localhost:12345/graph` | Collector component graph |

## Daily checks

From the repository root:

```bash
docker compose ps
curl -fsS http://localhost/health
curl -fsS http://localhost/db/health
curl -fsS http://localhost:9090/-/ready
curl -fsS http://localhost:3100/ready
```

Check Prometheus targets at `http://localhost:9090/targets` and active alerts at `http://localhost:9090/alerts`. All configured scrape targets should be UP. The optional Linux VM target is not configured until its address is added to `config/targets/linux-vm.yml`.

## Alert response

| Alert | First checks | Runbook / action |
| --- | --- | --- |
| `PrometheusTargetDown` | Target health, service status, DNS/network reachability | Check `docker compose ps`, target logs and service logs |
| `NodeExporterHighCPU` | Identify instance and sustained CPU process load | Inspect the relevant Linux host; note the current exporter is container-scoped unless a separate VM is configured |
| `NodeExporterHighMemory` | Identify instance and memory pressure | Inspect memory consumers and host/container limits |
| `ApiHighP95Latency` | API logs, database connectivity, request rate | Use the Loki investigation runbook and API/database health endpoints |
| `ApiHigh5xxErrorRatio` | 5xx responses, application logs, PostgreSQL health | Check `/db/health`, API and database logs, then record the incident |

Alerts are evaluated by Prometheus. This lab does not include Alertmanager or outbound notification delivery.

## Incident workflow

1. Record the start time, affected service and user-visible symptom.
2. Check service health and Prometheus targets.
3. Check active alerts and the dashboard over the same time range.
4. Query Loki for the affected container and identify the first causal error.
5. Apply the smallest safe recovery action.
6. Verify health, target status, metrics and logs after recovery.
7. Record cause, impact, actions and follow-up work using `docs/incident-template.md`.

## Recovery references

- API and PostgreSQL failures: `docs/runbooks/failure-recovery.md`.
- Container log investigation: `docs/runbooks/log-investigation.md`.
- PostgreSQL backups and restores: `docs/runbooks/backup-restore.md`.
- Startup and shutdown: `docs/runbooks/start-stop.md`.

## Persistent data

PostgreSQL, Prometheus, Loki, Grafana and Alloy use named Docker volumes. A normal `docker compose down` preserves these volumes. **Do not use `docker compose down -v`** unless intentionally resetting the lab and deleting persistent data.

Prometheus retains up to 15 days of metrics. Loki and Grafana use persistent local volumes, but no production-grade retention, replication or off-host backup is configured.
