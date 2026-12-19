# Runtime evidence

Add genuine screenshots captured from this repository's running local stack. Do not generate, fabricate, or substitute mock dashboards or alert states.

Recommended evidence set:

1. `grafana-overview.png` — the provisioned **Operations Lab — Infrastructure Overview** dashboard with live timestamps and populated metrics.
2. `prometheus-alerts.png` — Prometheus `/alerts` page showing at least one alert in a real `FIRING` state. Record how the condition was triggered and how it was cleared.
3. `loki-query.png` — Grafana Explore or the Loki interface showing a LogQL query returning an actual container log line.
4. `prometheus-targets.png` — Prometheus `/targets` page showing the configured scrape targets and their real status.

## Capture and integrity rules

- Capture directly from the running local services; retain enough browser context to identify the relevant application.
- Use realistic timestamps and populated data. Do not edit values or statuses.
- Avoid exposing passwords, tokens, private hostnames, public IP addresses, personal information, or unrelated desktop content.
- Save PNG files in this directory using the filenames above.
- Add a short note below describing the test condition and observed result, including anything that remains unverified.
- Do not claim a Linux VM target is healthy unless a real separate VM was provisioned and its exporter was scraped successfully.

These screenshots are deliberately not included yet: they must come from an actual runtime session on the operator's machine.
