# Architecture

## Architecture diagram

The diagram below shows the three Docker Compose networks and the main application, telemetry, and log flows.

![Enterprise infrastructure observability architecture](architecture.png)

**Request path:** Local operator → Nginx → FastAPI → PostgreSQL.  
**Metrics path:** Prometheus scrapes FastAPI and Node Exporter; Grafana queries Prometheus.  
**Log path:** Grafana Alloy discovers Docker containers and forwards their logs to Loki; Grafana queries Loki.

## Runtime topology

- **Nginx** exposes the FastAPI service on localhost.
- **FastAPI** exposes liveness, database connectivity, event persistence, and Prometheus metrics endpoints.
- **PostgreSQL** runs on an isolated backend network and persists data in a named volume. The API creates an events table and supports insert/list operations.
- **Prometheus** scrapes the API and Node Exporter, evaluates rules from `config/alerts.yml`, and retains 15 days of time-series data in a named volume.
- **Grafana** queries Prometheus and Loki. Data sources and the infrastructure dashboard are provisioned from version-controlled files.
- **Loki** stores container logs on a named volume. Grafana's own database and configuration state are also persisted in a named volume.
- **Grafana Alloy** discovers Docker containers through the Docker Engine socket, collects their logs, adds stable labels, and forwards them to Loki.
- **Node Exporter** exposes metrics from its own runtime/container. A separate Linux VM configured by Ansible can be added to the `linux-lab-vm` scrape job through `config/targets/linux-vm.yml`; the target list is intentionally empty until a reachable VM address is supplied.

## Networks

- `frontend`: Nginx, API, Prometheus, Grafana.
- `backend`: API and PostgreSQL; marked internal.
- `monitoring`: Prometheus, Grafana, Loki, Alloy, and Node Exporter.

## Security boundary

All published HTTP ports bind to `127.0.0.1`. The Docker socket is mounted into Alloy for container discovery and log collection; Docker socket access is highly privileged. Keep this stack local and trusted. This is a learning lab, not a production security boundary.
