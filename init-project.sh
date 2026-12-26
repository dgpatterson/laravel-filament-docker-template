#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"

command -v docker >/dev/null || { echo 'Docker is required (Docker Desktop on macOS).' >&2; exit 1; }
./scripts/compose.sh version >/dev/null

mode="${1:-}"
if [[ "$#" -gt 1 || ( -n "$mode" && "$mode" != "--configure" && "$mode" != "--resume" ) ]]; then
  echo "Usage: $0 [--configure | --resume]" >&2
  exit 1
fi

if [[ ! -e .env ]]; then
  # Keep the generated name stable after setup, even if the checkout moves.
  slug="$(basename "$PWD" | LC_ALL=C tr '[:upper:]' '[:lower:]' | LC_ALL=C tr -cs 'a-z0-9' '-' | sed 's/^-//;s/-$//')"
  suffix="$(pwd -P | cksum | awk '{print $1}')"
  project="${COMPOSE_PROJECT_NAME:-${slug:-filamentstack}-$suffix}"
  [[ "$project" =~ ^[a-z0-9][a-z0-9_-]*$ ]] || { echo 'Invalid Compose project name.' >&2; exit 1; }
  (umask 077; cp .env.example .env)
  printf '\nCOMPOSE_PROJECT_NAME=%s\n' "$project" >> .env
  printf '\nLOCAL_UID=%s\nLOCAL_GID=%s\n' "$(id -u)" "$(id -g)" >> .env
  echo "Created .env for Compose project $project."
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
./scripts/compose.sh run --rm --no-deps php php artisan config:clear
if grep -qx 'APP_KEY=' .env; then
  ./scripts/compose.sh run --rm --no-deps php php artisan key:generate --no-interaction
fi

./scripts/compose.sh up -d --wait mysql redis mailpit php
./scripts/compose.sh exec -T php php scripts/migrate-local.php
./scripts/compose.sh run --rm --no-deps vite npm run build
./scripts/compose.sh up -d nginx vite

echo
echo 'Setup complete. See APP_URL and MAILPIT_PORT in .env.'
echo 'Create an administrator: make admin'
echo 'Run isolated tests: make test'
if [[ -t 0 && -t 1 ]]; then
  read -r -p 'Create a new Filament administrator now? [y/N] ' answer
  if [[ "$answer" == y || "$answer" == Y ]]; then
    ./scripts/compose.sh exec php php artisan filamentstack:make-admin
  fi
fi
