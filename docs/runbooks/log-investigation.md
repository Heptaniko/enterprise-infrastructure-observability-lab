# Log investigation runbook

## Objective

Use Grafana Explore and Loki to find container logs, narrow an incident to a service, and correlate the log timeline with Prometheus metrics.

## Open the log explorer

1. Start the stack with `docker compose up -d`.
2. Open Grafana at `http://localhost:3000`.
3. Open **Explore** and select the **Loki** data source.
4. Run the queries below over the incident time range.

## Useful LogQL queries

All logs collected by this lab:

```logql
{project="enterprise-infrastructure-observability-lab"}
```

Filter to a specific container:

```logql
{project="enterprise-infrastructure-observability-lab", container=~".*app.*"}
```

Search application logs for errors:

```logql
{project="enterprise-infrastructure-observability-lab", container=~".*app.*"} |= "error"
```

Inspect PostgreSQL logs:

```logql
{project="enterprise-infrastructure-observability-lab", container=~".*db.*"}
```

## Investigation workflow

1. Record the incident start time and affected service.
2. Check Prometheus targets and alerts to establish whether the service is down or degraded.
3. Query Loki for the affected container over the same time range.
4. Compare log timestamps with the relevant dashboard panels.
5. Identify the first meaningful error, not just repeated downstream failures.
6. Record the symptom, likely cause, action taken, and recovery evidence in `docs/incident-template.md`.

## Limitations and security

Alloy discovers Docker containers through the Docker Engine socket. This grants the collector powerful access to the Docker daemon. Keep the stack local and trusted.

The current pipeline attaches a project label and a container label. It does not parse application log bodies into structured fields, and it does not define retention or off-host log storage. Avoid writing passwords, tokens, personal data, or other secrets into application logs.
