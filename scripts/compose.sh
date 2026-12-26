#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."

# Older checkouts lack these settings. Respect explicit shell and dotenv
# values without sourcing the file as shell code or modifying it.
if [[ -z ${LOCAL_UID:-} ]] && ! grep -qsE '^[[:space:]]*(export[[:space:]]+)?LOCAL_UID[[:space:]]*=' .env; then
  export LOCAL_UID="$(id -u)"
fi
if [[ -z ${LOCAL_GID:-} ]] && ! grep -qsE '^[[:space:]]*(export[[:space:]]+)?LOCAL_GID[[:space:]]*=' .env; then
  export LOCAL_GID="$(id -g)"
fi

exec docker compose "$@"
