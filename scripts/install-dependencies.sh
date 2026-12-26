#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
test -f .env || { echo 'Run ./init-project.sh --configure first.' >&2; exit 1; }
./scripts/compose.sh build php vite
./scripts/compose.sh run --rm --no-deps \
  -e CACHE_STORE=array -e SESSION_DRIVER=array -e QUEUE_CONNECTION=sync -e MAIL_MAILER=array \
  php composer install --no-interaction --prefer-dist
# The named volume is first created as root. Give only its directory to the
# user that runs Vite, without chowning the source tree.
runtime_uid="$(./scripts/compose.sh run --rm --no-deps -T vite id -u)"
runtime_gid="$(./scripts/compose.sh run --rm --no-deps -T vite id -g)"
./scripts/compose.sh run --rm --no-deps --user root vite chown "$runtime_uid:$runtime_gid" /var/www/html/node_modules
if [[ -f package-lock.json ]]; then
  ./scripts/compose.sh run --rm --no-deps vite npm ci
else
  ./scripts/compose.sh run --rm --no-deps vite npm install
fi
