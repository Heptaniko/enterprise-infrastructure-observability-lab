# Architecture

Nginx exposes the app on localhost. FastAPI and PostgreSQL are separated into frontend/backend networks. Prometheus scrapes API and host metrics. Grafana queries Prometheus and Loki. Loki stores logs; log shipping and richer host telemetry are a follow-on validation milestone.
