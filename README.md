# docker-compose-artifactory

This stack manages Artifactory security keys through a repository-root script (`./keygen.sh`) that creates missing keys in the same directory as the config files.

## Key behavior

- `master.key` is generated as 16-byte hex (`openssl rand -hex 16`).
- `join.key` is generated as 32-byte hex (`openssl rand -hex 32`).
- Artifactory internal container data is stored in the named volume `artifactory-data`.
- Keys are stored as host files `./master.key` and `./join.key` (same directory as `system.yaml` and `db.properties`).
- PostgreSQL data is stored in the named volume `artifactory-postgres-data`.
- Key lifecycle is paired: both keys must exist together, or be created together.
- `/mnt/fs/oral` remains a host bind mount for external recovery data.

## Normal usage (recommended)

```bash
./keygen.sh
docker compose up -d
```

Run `./keygen.sh` before `docker compose up -d` with paired-key rules:

- both keys exist: keep unchanged
- both keys missing: create both
- only one key exists: fail fast and stop startup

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

- `docker compose down` removes containers/networks but keeps named volumes, so Artifactory and PostgreSQL volume data are reused on next `up`.
- `docker compose down -v` deletes named volumes and clears persisted Artifactory/PostgreSQL volume data.
- Key files are host files in the repo directory and are not removed by `down` or `down -v`.

## Single-key inconsistent state recovery

If only one of `master.key` / `join.key` exists in the config directory, startup will fail intentionally.

Recover by choosing one of these:

1. Restore the missing key so the original pair is complete.
2. If old data is not needed, remove volume data and both key files, then reinitialize:

```bash
docker compose down -v
rm -f master.key join.key
docker compose up -d
```
