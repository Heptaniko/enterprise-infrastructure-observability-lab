#!/usr/bin/env bash
set -Eeuo pipefail

BASE_URL="${BASE_URL:-http://127.0.0.1}"
PROMETHEUS_URL="${PROMETHEUS_URL:-http://127.0.0.1:9090}"
GRAFANA_URL="${GRAFANA_URL:-http://127.0.0.1:3000}"
LOKI_URL="${LOKI_URL:-http://127.0.0.1:3100}"

wait_for() {
  local name="$1" url="$2" attempts="${3:-30}"
  for ((i=1; i<=attempts; i++)); do
    if curl --silent --show-error --fail "$url" >/dev/null 2>&1; then
      printf 'READY: %s\n' "$name"
      return 0
    fi
    sleep 2
  done
  printf 'ERROR: %s did not become ready: %s\n' "$name" "$url" >&2
  return 1
}

wait_for "Nginx/API" "$BASE_URL/health"
wait_for "PostgreSQL via API" "$BASE_URL/db/health"
wait_for "Prometheus" "$PROMETHEUS_URL/-/ready"
wait_for "Grafana" "$GRAFANA_URL/api/health"
wait_for "Loki" "$LOKI_URL/ready"

curl --silent --show-error --fail -X POST "$BASE_URL/events" \
  -H 'Content-Type: application/json' \
  -d '{"message":"CI end-to-end smoke test"}' >/dev/null
curl --silent --show-error --fail "$BASE_URL/events" | grep -q 'CI end-to-end smoke test'
printf 'PASS: event API persists and returns an event\n'

curl --silent --show-error --fail "$PROMETHEUS_URL/api/v1/targets" |
  python -c 'import json,sys; data=json.load(sys.stdin); targets=data["data"]["activeTargets"]; bad=[t for t in targets if t["health"] != "up"]; assert targets and not bad, f"Unhealthy Prometheus targets: {bad}"; print(f"PASS: {len(targets)} Prometheus targets UP")'

curl --silent --show-error --fail -u "${GRAFANA_ADMIN_USER:-admin}:${GRAFANA_ADMIN_PASSWORD:-change-me-grafana}" \
  "$GRAFANA_URL/api/dashboards/uid/ops-infrastructure-overview" |
  python -c 'import json,sys; d=json.load(sys.stdin); assert d["dashboard"]["panels"]; print("PASS: provisioned Grafana dashboard is available")'

printf 'PASS: infrastructure smoke tests completed\n'
