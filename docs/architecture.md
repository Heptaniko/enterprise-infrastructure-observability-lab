# Architecture

## Architecture diagram

```mermaid
flowchart LR
    Client[Local operator] --> Nginx[Nginx :80]
    Nginx --> API[FastAPI :8000]
    API --> DB[(PostgreSQL)]

    Prom[Prometheus :9090] -->|scrape /metrics| API
    Prom -->|scrape| Node[Node Exporter]
    Prom -. optional file SD .-> VM[Separate Linux VM]

    Grafana[Grafana :3000] --> Prom
    Grafana --> Loki[Loki :3100]
    Docker[Docker Engine API] --> Alloy[Grafana Alloy]
    Alloy -->|container logs| Loki

    subgraph Frontend network
      Nginx
      API
      Prom
      Grafana
    end
    subgraph Backend network (internal)
      API
      DB
    end
    subgraph Monitoring network
      Prom
      Grafana
      Node
      Loki
      Alloy
    end
```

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
