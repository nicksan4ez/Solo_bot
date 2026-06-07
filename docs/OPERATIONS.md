# Operations

## First deploy

1. Copy `config.example.py` to `config.py` on the server and fill real secrets.
2. Copy `deploy/postgres.env.example` to `deploy/postgres.env` and set a long random password.
3. Make `DB_PASSWORD` in `config.py` match `POSTGRES_PASSWORD`.
4. Start production:

```bash
docker compose -f docker-compose.production.yml up -d --build
```

Staging uses `config.staging.py` and `deploy/postgres.staging.env`:

```bash
docker compose -f docker-compose.staging.yml up -d --build
```

## Security baseline

- Keep `config.py`, `config.staging.py`, `deploy/postgres.env`, and `deploy/postgres.staging.env` out of git.
- Bind the bot API to localhost and put nginx/SSL in front of public endpoints.
- Do not expose Redis or Postgres ports publicly.
- Keep Telegram, payment, 3x-ui, and web admin secrets only in server-local config files.
- Review any module before enabling it in production.

## Backups

Create a production database backup:

```bash
scripts/backup-postgres.sh production
```

Create a staging database backup:

```bash
scripts/backup-postgres.sh staging
```

Restore only after stopping the bot or during a maintenance window:

```bash
scripts/restore-postgres.sh production backups/postgres/solobot-YYYYmmdd-HHMMSS.sql.gz
```

## Health checks

Local API check:

```bash
scripts/hermes-healthcheck.sh production
```

Use the same script from Hermes. On failure, Hermes can notify the admin and then run:

```bash
docker compose -f docker-compose.production.yml restart bot
```
