#!/usr/bin/env bash
# Exercise fresh and legacy dotenv handling without starting any containers.
set -Eeuo pipefail
cd "$(dirname "$0")/.."
fixture="$(mktemp -d)"
trap 'rm -rf "$fixture"' EXIT
unset LOCAL_UID LOCAL_GID COMPOSE_PROJECT_NAME SESSION_COOKIE DB_SOCKET
for copy in first second; do
  root="$fixture/$copy/project"
  mkdir -p "$root/scripts"
  cp init-project.sh docker-compose.yml .env.example "$root"
  cp scripts/compose.sh "$root/scripts"
  (
    cd "$root"
    ./init-project.sh --configure
    project="$(sed -n 's/^COMPOSE_PROJECT_NAME=//p' .env)"
    test -n "$project"
    echo "$project" > "../name"
    config="$(./scripts/compose.sh config)"
    grep -Fq "SESSION_COOKIE: ${project}_session" <<< "$config"
    cp .env ../original
    if ./init-project.sh --configure 2>/dev/null; then exit 1; fi
    cmp .env ../original

    # Simulate an existing environment created before host IDs were recorded.
    printf 'APP_ENV=local\nDB_SOCKET=/tmp/legacy.sock\nSESSION_COOKIE=custom_session\n' > .env
    cp .env ../original
    config="$(./scripts/compose.sh config)"
    cmp .env ../original
    grep -Eq "user: \"?$(id -u):$(id -g)\"?$" <<< "$config"
    grep -Fq 'DB_SOCKET: ""' <<< "$config"
    grep -Fq 'SESSION_COOKIE: custom_session' <<< "$config"
    printf 'LOCAL_UID=12001\nLOCAL_GID=12002\n' >> .env
    config="$(./scripts/compose.sh config)"
    grep -Eq 'user: "?12001:12002"?$' <<< "$config"
  )
done
test "$(cat "$fixture/first/name")" != "$(cat "$fixture/second/name")"
