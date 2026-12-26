# FilamentStack agent instructions

## Stack and conventions

- This is a Laravel application with Filament 5, Livewire 4, Blade, Tailwind 4,
  Vite, PHP 8.4, MySQL 8.4, and Redis.
- Source lives in the repository root. Docker Compose is for local development
  only; production uses native Laravel on Forge or Laravel Cloud.
- Preserve existing working conventions. Inspect dependency manifests,
  lockfiles, Docker config, environment examples, and tests before changes.
- Keep public-facing Blade/Livewire UI separate from the administrative panel.
  Use Eloquent models, policies, services/jobs, Filament resources, and
  application-specific authorization; do not install third-party plugins
  or a separate frontend framework without a demonstrated requirement.
- The admin panel is opt-in via User::canAccessPanel(). Never make is_admin
  mass assignable or seed a default administrative password.
- Prefer standard Laravel conventions to unnecessary abstraction.

## Commands

Use make targets when available. Otherwise use `./scripts/compose.sh` with the
repository's actual service names: php, nginx, mysql, redis, mailpit, vite.
CLI commands: ./scripts/compose.sh exec php php artisan …; Composer is in php and
npm is in vite. Do not assume host PHP, Composer, Node, or MySQL is installed.
Choose the smallest verification checks appropriate to the change.

## Database safety

- Never run destructive database operations or tests touching a persistent,
  staging, shared or production database. Never run migrate:fresh, db:wipe,
  migrate:reset, or docker compose down -v as a routine development action.
- make test uses a network-disabled container and in-memory SQLite; verify
  effective runtime database configuration before any database-affecting
  test, especially when changing test bootstrap or connections.
- Ordinary local forward-only migrations use make migrate (guarded local
  Compose target). Review migrations before running them; do not migrate a
  nonlocal database without the user's explicit authorization and target.
- Preserve .env, keys, volumes, and data. Never read or disclose secrets
  unnecessarily, or commit .env files, auth.json, or credential material.
- If isolated testing or a safe migration target cannot be demonstrated, stop
  and ask before executing database-affecting commands.

## Before completion

Run applicable tests, Pint checks, and frontend build. Report commands actually
run, checks not run, assumptions and risks. Keep composer.lock and
package-lock.json committed after resolving dependencies. Do not alter or
publish the original TwillStack repository.

## Runtime verification

- Keep Node 26, Vite 8, and Tailwind 4.2.2+ in sync with the locks.
- Use a unique Compose project and free loopback ports for a new checkout.
  Keep machine-specific subnets in the ignored docker-compose.override.yml.
- Leave the legacy MySQL 8.0 db_data volume untouched. Use mysql84_data
  for 8.4. Add forward migrations instead of editing applied migrations.
- Run make deps with Vite stopped. Keep nocopy enabled so Docker does not
  reset ownership of the empty node_modules volume on the next run.
- Follow docs/VALIDATION.md for infrastructure or dependency upgrades.
- Keep existing Compose names stable to preserve volume selection. New setups
  scope session cookies to the project. Preserve explicit cookie and ID settings.
- Run `scripts/check-compose.sh` for checkout and host identity regressions.
  Run `scripts/smoke.sh` only after setup in a disposable local project.
  Keep the CI production install and cache checks out of active workspaces.
