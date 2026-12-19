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
wait_for "Grafana Alloy" "http://127.0.0.1:12345/-/ready"

headers="$(curl --silent --show-error --fail -D - -o /dev/null "$BASE_URL/health")"
grep -qi '^X-Content-Type-Options: nosniff' <<<"$headers"
grep -qi '^X-Frame-Options: DENY' <<<"$headers"
printf 'PASS: Nginx baseline security headers are present\\n'

curl --silent --show-error --fail -X POST "$BASE_URL/events" \
  -H 'Content-Type: application/json' \
  -d '{"message":"CI end-to-end smoke test"}' >/dev/null
curl --silent --show-error --fail "$BASE_URL/events" | grep -q 'CI end-to-end smoke test'
printf 'PASS: event API persists and returns an event\n'

targets_ok=false
for ((i=1; i<=30; i++)); do
  if curl --silent --show-error --fail "$PROMETHEUS_URL/api/v1/targets" |
    python -c 'import json,sys; d=json.load(sys.stdin)["data"]["activeTargets"]; assert d and all(t["health"] == "up" for t in d)' 2>/dev/null; then
    targets_ok=true
    break
  fi
  sleep 2
done
[[ "$targets_ok" == true ]] || { echo "ERROR: Prometheus targets did not all become UP" >&2; exit 1; }
printf 'PASS: all Prometheus scrape targets are UP\n'

dashboard_ok=false
for ((i=1; i<=30; i++)); do
  if curl --silent --show-error --fail -u "${GRAFANA_ADMIN_USER:-admin}:${GRAFANA_ADMIN_PASSWORD:-change-me-grafana}" \
    "$GRAFANA_URL/api/dashboards/uid/ops-infrastructure-overview" |
    python -c 'import json,sys; d=json.load(sys.stdin); assert d["dashboard"]["panels"]' 2>/dev/null; then
    dashboard_ok=true
    break
  fi
  sleep 2
done
[[ "$dashboard_ok" == true ]] || { echo "ERROR: provisioned Grafana dashboard is unavailable" >&2; exit 1; }
printf 'PASS: provisioned Grafana dashboard is available\n'

logs_ok=false
for ((i=1; i<=30; i++)); do
  if curl --silent --show-error --fail \
    "$LOKI_URL/loki/api/v1/label/project/values" |
    grep -q 'enterprise-infrastructure-observability-lab'; then
    logs_ok=true
    break
  fi
  sleep 2
done
[[ "$logs_ok" == true ]] || { echo "ERROR: Alloy logs were not found in Loki" >&2; exit 1; }
printf 'PASS: Alloy is shipping container logs to Loki\n'

printf 'PASS: infrastructure smoke tests completed\n'
