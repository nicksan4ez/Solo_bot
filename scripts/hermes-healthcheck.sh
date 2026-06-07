#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="${1:-production}"
case "$ENVIRONMENT" in
  production)
    COMPOSE_FILE="docker-compose.production.yml"
    API_PORT="${SOLOBOT_API_PORT:-3004}"
    ;;
  staging)
    COMPOSE_FILE="docker-compose.staging.yml"
    API_PORT="${SOLOBOT_API_PORT:-3014}"
    ;;
  *)
    echo "Usage: $0 [production|staging]" >&2
    exit 2
    ;;
esac

docker compose -f "$COMPOSE_FILE" ps --status running >/dev/null

python - "$API_PORT" <<'PY'
import json
import sys
import urllib.request

port = sys.argv[1]
url = f"http://127.0.0.1:{port}/api/health"
with urllib.request.urlopen(url, timeout=5) as response:
    payload = json.loads(response.read().decode("utf-8"))
if payload.get("status") != "ok":
    raise SystemExit(f"unhealthy payload: {payload}")
print(f"ok {url}")
PY
