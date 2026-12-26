#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
test -f .env || { echo 'Run ./init-project.sh --configure first.' >&2; exit 1; }
docker compose build php vite
docker compose run --rm --no-deps \
  -e CACHE_STORE=array -e SESSION_DRIVER=array -e QUEUE_CONNECTION=sync -e MAIL_MAILER=array \
  php composer install --no-interaction --prefer-dist
# The named volume is first created as root. Give only its directory to the
# user that runs Vite, without chowning the source tree.
runtime_uid="$(docker compose run --rm --no-deps -T vite id -u)"
runtime_gid="$(docker compose run --rm --no-deps -T vite id -g)"
docker compose run --rm --no-deps --user root vite chown "$runtime_uid:$runtime_gid" /var/www/html/node_modules
if [[ -f package-lock.json ]]; then
  docker compose run --rm --no-deps vite npm ci
else
  docker compose run --rm --no-deps vite npm install
fi
