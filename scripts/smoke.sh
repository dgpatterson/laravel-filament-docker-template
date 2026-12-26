#!/usr/bin/env bash
# Run after make resume in a disposable checkout. No migrations or resets here.
set -Eeuo pipefail
cd "$(dirname "$0")/.."

# Override the local socket defense inside the network-disabled container
# to exercise the independent PHP guard. No reachable database is required.
if refusal="$(./scripts/compose.sh run --rm --no-deps -T \
  -e APP_ENV=local -e FILAMENTSTACK_LOCAL_DOCKER=1 -e DB_CONNECTION=mysql \
  -e DB_HOST=mysql -e DB_PORT=3306 -e DB_DATABASE=fixture -e DB_USERNAME=fixture \
  -e DB_SOCKET=/nonexistent/fixture.sock test php scripts/migrate-local.php 2>&1)"; then
  echo 'Migration guard accepted a Unix socket.' >&2
  exit 1
fi
grep -Fq 'Refusing migration:' <<< "$refusal" || { echo "$refusal" >&2; exit 1; }

./scripts/compose.sh exec -T php php <<'PHP'
<?php
require 'vendor/autoload.php';
$app = require 'bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();
if (! $app->environment('local') || $app->configurationIsCached()
    || config('database.default') !== 'mysql' || config('database.connections.mysql.host') !== 'mysql'
    || config('database.connections.mysql.unix_socket') || config('database.connections.mysql.url')
    || config('database.redis.default.host') !== 'redis' || config('database.redis.default.url')
    || ! Illuminate\Support\Facades\Schema::hasColumn('users', 'is_admin')
    || ! Illuminate\Support\Facades\Redis::ping()) {
    file_put_contents("php://stderr", "Local service or migration check failed.\n");
    exit(1);
}
PHP

web="http://$(./scripts/compose.sh port nginx 80)"
curl -fsS --retry 8 --retry-connrefused --retry-delay 1 "$web/up" > /dev/null
curl -fsS "$web/" | grep -F 'Open administration' > /dev/null
test "$(curl -sS -o /dev/null -w '%{http_code}' "$web/admin")" = 302
curl -fsS "$web/admin/login" | grep -F 'type="password"' > /dev/null
curl -fsS --retry 8 --retry-connrefused --retry-delay 1 "http://$(./scripts/compose.sh port vite 5173)/@vite/client" > /dev/null
test -s public/build/manifest.json
