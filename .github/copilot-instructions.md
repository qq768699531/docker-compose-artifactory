# Copilot Instructions for This Repository

## Build, test, and lint commands

This repository is infrastructure-only (Docker Compose + Artifactory/PostgreSQL config). It does **not** define a build system, linter, or automated test suite.

Use these operational checks instead:

- Validate Compose config:
  - `docker compose config`
- Start full stack:
  - `docker compose up -d`
- Start a single service (closest equivalent to a single targeted check):
  - `docker compose up -d postgres`
- Check logs for one service:
  - `docker compose logs --tail=200 postgres`
- Recommended key/bootstrap flow:
  - `./keygen.sh && docker compose up -d`

## High-level architecture

- The stack has two services in one bridge network (`artifactory-network`):
  - `artifactory` (`releases-docker.jfrog.io/jfrog/artifactory-cpp-ce:latest`)
  - `postgres` (`postgres:15.6`)
- Artifactory depends on PostgreSQL and connects via the Docker service hostname `postgres` on port `5432`.
- Runtime configuration is provided by bind-mounting repo files into the Artifactory container:
  - `system.yaml` → `/var/opt/jfrog/artifactory/etc/system.yaml`
  - `db.properties` → `/var/opt/jfrog/artifactory/etc/db.properties`
  - `master.key` and `join.key` → `/var/opt/jfrog/artifactory/etc/security/*`
- External access is through host ports `8081` and `8082`.
- Artifactory filestore data is mounted from `/mnt/fs/oral` on the host into `/mnt/fs/oral` in the container.
- Persistent state is split across named volumes (`artifactory-data`, `artifactory-postgres-data`) and host key files (`master.key`, `join.key`).

## Key conventions in this repo

- Keep **database settings synchronized** between `system.yaml` and `db.properties` (driver, JDBC URL, username, password, database type).
- Keep the PostgreSQL hostname as **`postgres`** in JDBC URLs to match Compose service discovery.
- Keep `system.yaml`, `db.properties`, `master.key`, and `join.key` at repo root unless you also update `docker-compose.yml` volume mappings.
- Treat `master.key` and `join.key` as a lifecycle pair:
  - both present: keep both
  - both missing: generate both via `keygen.sh`
  - only one present: fail fast and recover intentionally (restore missing key, or `docker compose down -v` and reinitialize)
- Prefer `docker compose stop/start` or `docker compose up -d` for normal restarts; use `docker compose down -v` only when intentionally resetting persisted volumes.
- `.history/` is intentionally ignored via `.gitignore` and should not be treated as source-of-truth config.
