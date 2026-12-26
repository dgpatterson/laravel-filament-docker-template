#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"

command -v docker >/dev/null || { echo 'Docker is required (Docker Desktop on macOS).' >&2; exit 1; }
docker compose version >/dev/null

mode="${1:-}"
if [[ "$#" -gt 1 || ( -n "$mode" && "$mode" != "--configure" && "$mode" != "--resume" ) ]]; then
  echo "Usage: $0 [--configure | --resume]" >&2
  exit 1
fi

if [[ ! -e .env ]]; then
  (umask 077; cp .env.example .env)
  printf '\nLOCAL_UID=%s\nLOCAL_GID=%s\n' "$(id -u)" "$(id -g)" >> .env
  echo "Created .env with local development defaults."
elif [[ "$mode" != "--resume" ]]; then
  echo 'Existing .env preserved. Review it, then run ./init-project.sh --resume.' >&2
  exit 1
fi

if [[ "$mode" == "--configure" ]]; then
  echo 'Edit .env to choose a project name and free ports, then run ./init-project.sh --resume.'
  exit 0
fi

# Never source a dotenv file as shell code or overwrite it. No database reset.
if ! grep -qx 'APP_ENV=local' .env; then
  echo 'Refusing setup: .env must explicitly declare APP_ENV=local.' >&2
  exit 1
fi
if [[ -n "${APP_ENV:-}" && "$APP_ENV" != local ]]; then
  echo 'Refusing setup with a non-local APP_ENV override.' >&2
  exit 1
fi

./scripts/install-dependencies.sh
docker compose run --rm --no-deps php php artisan config:clear
if grep -qx 'APP_KEY=' .env; then
  docker compose run --rm --no-deps php php artisan key:generate --no-interaction
fi

docker compose up -d --wait mysql redis mailpit php
docker compose exec -T php php scripts/migrate-local.php
docker compose run --rm --no-deps vite npm run build
docker compose up -d nginx vite

echo
echo 'Setup complete. See APP_URL and MAILPIT_PORT in .env.'
echo 'Create an administrator: make admin'
echo 'Run isolated tests: make test'
if [[ -t 0 && -t 1 ]]; then
  read -r -p 'Create a new Filament administrator now? [y/N] ' answer
  if [[ "$answer" == y || "$answer" == Y ]]; then
    docker compose exec php php artisan filamentstack:make-admin
  fi
fi
