# FilamentStack v1.0

A project-neutral Laravel and Filament starter. The local Docker setup follows
[TwillStack](https://github.com/dgpatterson/laravel-twill-docker-template)
with PHP-FPM, Nginx, and a separate Node service. Deploy the root Laravel
application directly on Forge or Laravel Cloud.

## Stack

| Layer | Version target |
| --- | --- |
| PHP / Composer | PHP 8.4 / Composer 2 |
| Laravel | 13.x |
| Filament / Livewire | 5.x / 4.x |
| Frontend | Blade, Livewire-managed Alpine, Tailwind 4.2.2+, Vite 8 |
| Node | 26 (matches TwillStack) |
| Database | MySQL 8.4 LTS |
| Cache, sessions, queues | Redis 7.4 |
| Email testing | Mailpit |
| Tests / formatting | Pest 5, Pint |
| Production | Native Laravel on Forge or Laravel Cloud |

## Setup (macOS, Linux or WSL)

Requirements: Docker with Compose v2 (including `up --wait`), Bash, and
optionally Make. Host PHP, MySQL, Composer and Node are not required.

For a new local copy at your desired project path:

```sh
./init-project.sh
# or: make init
```

To customize ports, the app name, or local database credentials first:

```sh
make configure
# Edit .env (especially ports when running several projects).
make resume
```

Setup creates an environment only if it does not exist, builds the containers,
installs PHP/Node dependencies, generates an application key only if blank,
waits for the local database, runs guarded forward migrations, builds the
frontend and starts Vite. Existing `.env` files are never overwritten.
Use `make resume` after resolving a failed partial install. Existing database
volumes are retained; MySQL initialization variables do not change users or
passwords in previously initialized volumes.

The default endpoints are:

| Service | Address |
| --- | --- |
| Application | http://localhost:8080 |
| Administration | http://localhost:8080/admin |
| Health | http://localhost:8080/up |
| Mailpit UI | http://localhost:8025 |
| MySQL (host DB client) | 127.0.0.1:3306 |
| Vite HMR | http://localhost:5173 |

All published ports are loopback-only. Containers communicate over the private
Compose network. Redis and the Mailpit SMTP listener are not published to
the host. Change colliding ports before startup. APP_URL follows NGINX_PORT.

New setups record a Compose project name derived from the directory name
and a checksum of its absolute path. To choose a name, set
`COMPOSE_PROJECT_NAME` before configuration or edit the generated value before
first startup. Keep it unique and stable. Changing it selects different volumes.
Docker uses `<project>_session` unless you specify `SESSION_COOKIE`.
Cookies span ports, so use separate hostnames for stronger browser isolation.

## Create an administrator

```sh
make admin
# equivalent:
docker compose exec php php artisan filamentstack:make-admin
```

The interactive command creates one new user with admin access and a password
entered without echo. Use a terminal that supports hidden input. Passwords
require at least 12 characters and bcrypt accepts at most 72 UTF-8 bytes.
Existing users cannot be overwritten by this command.
Ordinary accounts cannot enter the panel, even in local development.
The usual Filament user creator does not set this starter's `is_admin` flag.
There is no public registration, password default or hardcoded superuser.
Default avatars render initials locally without contacting an external service.

## Daily workflow

```sh
make up                # start core services
make workers           # optional queue worker and scheduler
make artisan cmd="route:list"
make composer cmd="validate"
make npm cmd="list"
make shell             # PHP container shell
make migrate           # local forward-only migrations
make test              # in-memory SQLite / network disabled
make lint              # Pint check
make format            # apply Pint
make assets            # production-style Vite build
make status            # versions and service status
make down              # stop; keep persistent data
```

For dependency changes, stop the Vite service before modifying the shared
node_modules volume (`docker compose stop vite`), then use `make deps` and
`make up`. Composer packages are installed in the source tree and Node packages
in a project-scoped volume. Use the containers for dependency commands.
PHP and Vite use the host UID/GID saved during configuration. Make and the
setup scripts use `./scripts/compose.sh` to supply missing IDs from the current
user for older checkouts. Use this wrapper in place of raw `docker compose`
when starting services with a legacy environment.
If generated files become inaccessible, inspect file ownership instead of
recursively making the repository world-writable.

Vite publishes a development hot-file; `make down` removes that generated
file after stopping the services. For a compiled production-style preview,
stop Vite, remove `public/hot` if it remains, and run `make assets`.
Do not deploy a development hot-file.

## Application conventions

- `app/Filament`: administrative resources, pages, widgets.
- `app/Providers/Filament/AdminPanelProvider.php`: admin panel configuration.
- `app/Livewire` (as needed), `resources/views`, `resources/css/app.css`:
  public-facing interface, independent of the admin panel.
- `app/Models`, `app/Policies`, `app/Services`, `app/Jobs`: domain layer.
- `docker/`: local infrastructure; production does not depend on these files.
- `AGENTS.md`: coding and database-safety conventions for Codex.

The Filament panel uses its packaged assets; the public CSS uses Tailwind via
the Vite plugin. A custom Filament theme or Filament components in public
Blade views can be added when needed. Do not double-load Alpine separately
on pages where Livewire already supplies it.

## Test safety and CI

`make test` uses the dedicated network-disabled test service with an in-memory
SQLite database, forced testing environment/cache/session/queue/mail settings,
and a test-only application key. The Laravel test base also refuses to run
against a cached config or non-memory database. Tests cover the homepage,
admin authentication/authorization and mass-assignment protection.

The GitHub Actions workflow uses the same Docker build, dependency install,
Pint, tests and asset build as local development. It requires both dependency
lockfiles. The local initializer installs from locks when available.

A separate CI job checks fresh and legacy Compose settings, runs `make resume`
in a disposable checkout and verifies the migration guard, schema, Redis,
Nginx, PHP and Vite. It then stops the stack and checks a production Composer
install and cache generation. Run this job only in a disposable workspace
because it removes development dependencies from that workspace.

See [validation results](docs/VALIDATION.md) for local checks and remaining CI work.

## Upgrading an existing checkout

Keep your environment and application key. Compare local settings with
`.env.example` and ensure the Compose project name is unique. The former
`app`, `web`, `db`, and `mailhog` services are now `php`, `nginx`, `mysql`,
and `mailpit`. Stop the old stack from its original revision first.
MySQL 8.4 uses a separate `mysql84_data` volume to avoid opening the old
MySQL 8.0 `db_data` in place. Existing data is not imported automatically.
Plan and verify a backup and restore separately before migrating any existing app.
Existing users have no admin privileges by default. Keep the original
Compose project name to keep using its volumes. Existing checkouts without
an explicit name retain Compose's directory-based default. Recreate services
with `make up` to apply the new cookie and socket settings. The new cookie
name may require signing in again. Local migrations require TCP to the
Compose MySQL service and reject configured Unix sockets.

If Docker reports exhausted address pools, choose a free subnet that does
not overlap local or VPN routes. For example, in an untracked
`docker-compose.override.yml` for one checkout:

```yaml
networks:
  laravel_net:
    ipam:
      config:
        - subnet: 10.244.231.0/24
```

## Production

Docker configuration and `.env.example` defaults are **development-only**.
Use the repository-root Laravel application for both Forge and Laravel Cloud,
with web root `public/`. Set production environment variables and secrets
independently (APP_ENV=production, APP_DEBUG=false, APP_URL=https://…,
APP_KEY, database, Redis, mail and storage). Do not upload the development
`.env`, hot-file, or Docker volumes.

For Forge, select PHP 8.4 and a Vite-compatible Node runtime. For an existing
deployment workflow, the relevant build/release tasks are:

```sh
composer install --no-dev --prefer-dist --optimize-autoloader --no-interaction
npm ci
npm run build
# After reviewing migrations, backing up the correct database, and selecting
# the intended release environment:
php artisan migrate --force
php artisan optimize
php artisan filament:optimize
```

Adapt these to Forge's deployment/release workflow and any managed queue
workers/scheduler; do not copy a sample sequence over a working deploy script.
Composer's post-autoload hook runs `filament:upgrade` to publish package assets.
Use the same release directory for both Composer and Vite builds. Configure
one scheduler and appropriate queue workers through the hosting platform.
Create production admins explicitly with `php artisan filamentstack:make-admin`.

Laravel Cloud can use the same standard Laravel repository with managed
resources and its own environment configuration, build and release commands.
Verify its available PHP/Node versions, storage, queue and database services
before selecting it. No Laravel Cloud resources have been provisioned.

## License

MIT, retaining the original TwillStack copyright and license.
