#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="${1:-}"
BACKUP_FILE="${2:-}"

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
    echo "Usage: $0 [production|staging] path/to/backup.sql.gz" >&2
    exit 2
    ;;
esac

if [ ! -f "$BACKUP_FILE" ]; then
  echo "Backup file not found: ${BACKUP_FILE}" >&2
  exit 2
fi

if [ ! -f "$ENV_FILE" ]; then
  echo "Missing ${ENV_FILE}. Copy the matching .example file and fill secrets." >&2
  exit 2
fi

set -a
# shellcheck disable=SC1090
. "$ENV_FILE"
set +a

echo "Restoring ${BACKUP_FILE} into ${ENVIRONMENT}/${POSTGRES_DB}."
echo "Stop the bot before restoring if this is not an empty database."

gzip -dc "$BACKUP_FILE" | docker compose -f "$COMPOSE_FILE" exec -T "$DB_SERVICE" \
  psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1
