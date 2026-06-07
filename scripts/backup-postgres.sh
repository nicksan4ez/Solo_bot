#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="${1:-production}"
case "$ENVIRONMENT" in
  production)
    COMPOSE_FILE="docker-compose.production.yml"
    ENV_FILE="deploy/postgres.env"
    DB_SERVICE="postgres"
    ;;
  staging)
    COMPOSE_FILE="docker-compose.staging.yml"
    ENV_FILE="deploy/postgres.staging.env"
    DB_SERVICE="postgres"
    ;;
  *)
    echo "Usage: $0 [production|staging]" >&2
    exit 2
    ;;
esac

if [ ! -f "$ENV_FILE" ]; then
  echo "Missing ${ENV_FILE}. Copy the matching .example file and fill secrets." >&2
  exit 2
fi

set -a
# shellcheck disable=SC1090
. "$ENV_FILE"
set +a

BACKUP_DIR="${BACKUP_DIR:-backups/postgres}"
mkdir -p "$BACKUP_DIR"

timestamp="$(date -u +%Y%m%d-%H%M%S)"
out="${BACKUP_DIR}/${POSTGRES_DB}-${ENVIRONMENT}-${timestamp}.sql.gz"

docker compose -f "$COMPOSE_FILE" exec -T "$DB_SERVICE" \
  pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" --clean --if-exists --no-owner \
  | gzip -9 > "$out"

echo "$out"
