#!/bin/sh
set -eu

apk add --no-cache openssl >/dev/null

security_dir=/config
master_key=$security_dir/master.key
join_key=$security_dir/join.key

master_exists=0
join_exists=0
[ -s "$master_key" ] && master_exists=1
[ -s "$join_key" ] && join_exists=1

if [ "$master_exists" -eq 1 ] && [ "$join_exists" -eq 1 ]; then
  chmod 600 "$master_key" "$join_key"
  exit 0
fi

if [ "$master_exists" -eq 0 ] && [ "$join_exists" -eq 0 ]; then
  openssl rand -hex 16 > "$master_key"
  openssl rand -hex 32 > "$join_key"
  chmod 600 "$master_key" "$join_key"
  exit 0
fi

echo "ERROR: master.key and join.key must have the same lifecycle (both present or both missing)." >&2
echo "Refusing to auto-heal single-key state to avoid data/key inconsistency." >&2
exit 1
