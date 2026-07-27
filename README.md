# docker-compose-artifactory

This stack now manages Artifactory security keys in a cross-platform way by running a minimal helper container that creates missing keys inside the persistent Artifactory data volume.

## Key behavior

- `master.key` is generated as 16-byte hex (`openssl rand -hex 16`).
- `join.key` is generated as 32-byte hex (`openssl rand -hex 32`).
- Artifactory internal container data is stored in the named volume `artifactory-data`.
- Keys are stored under `/var/opt/jfrog/artifactory/etc/security` inside `artifactory-data`.
- PostgreSQL data is stored in the named volume `artifactory-postgres-data`.
- On startup, missing keys are auto-generated; existing keys are kept unchanged.
- `/mnt/fs/oral` remains a host bind mount for external recovery data.

## Normal usage (recommended)

```bash
docker compose up -d
```

This runs `keygen` first. It only creates key files when missing.

For daily stop/start, prefer:

```bash
docker compose stop
docker compose start
```

or:

```bash
docker compose up -d
```

## Compose validation

```bash
docker compose config
```

## Volume persistence rules

- `docker compose down` removes containers/networks but keeps named volumes, so Artifactory data, keys, and PostgreSQL data are reused on next `up`.
- `docker compose down -v` deletes named volumes and clears persisted Artifactory/keys/database data.
