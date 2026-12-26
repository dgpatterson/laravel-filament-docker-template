# FilamentStack v1.0 acceptance

Local validation on Apple Silicon with Docker Desktop (Linux aarch64).
The starting revision was 3730922. Infrastructure follows the adjacent
TwillStack checkout. The proposed draft needed runtime corrections for
Docker volume ownership and SMTP configuration.

- [x] Run `make configure` and review the generated environment. Use a unique
  Compose project, network and loopback ports. The first run used HTTP 18080,
  Vite 15173, MySQL 13306 and Mailpit 18025 alongside the reference stack.
- [x] Run `docker compose config --quiet` and `make resume`. Only apply reviewed
  forward migrations to a new local MySQL volume.
- [x] Verify dependency resolution and inspect both locks. PHP 8.4.29,
  Laravel 13.49.0, Filament 5.12.7, Livewire 4.4.13, Pest 5.5.0, Pint 1.33.0,
  Node 26.15.1, Tailwind 4.3.5, Vite 8.4.6 and MySQL 8.4.11.
- [x] Inspect `docker compose ps` and `make status`.
- [x] Open `/up`, `/` and `/admin`. Verify guest redirect, create an admin
  with `make admin`, sign in and sign out. Pest checks ordinary users get
  HTTP 403 and cannot grant themselves privileges through mass assignment.
- [x] Edit Blade text and Tailwind classes. Observe automatic browser refresh
  and a CSS hot update on the alternate port. Revert the probe.
- [x] Run `make down` then `make up`. Verify the admin persisted.
- [x] Check Redis health, cache and session round trips. Queue a Laravel
  mailable and start `make workers`. Verify worker completion, scheduler
  startup and the delivered message in the local Mailpit UI.
- [x] Verify the isolated test runtime uses SQLite `:memory:`, no URL,
  uncached configuration and no network. Never run the suite against MySQL.
- [x] Run `make format`, `make lint`, `make test` (14 tests, 47 assertions)
  and `make assets`. Verify the production manifest.
- [x] Inspect staged changes for secrets and commit both generated lockfiles.
- [x] Repeat setup from commit `8b7cc13` in a fresh clone with independent
  ports and volumes. Both locks stayed unchanged. Strict Composer validation,
  Pint, Pest, Vite and the manifest check passed. Following the guest admin
  redirect returned HTTP 200. Stop the second stack without removing volumes.
- [x] Smoke-test a separate production-mode copy with `composer install --no-dev`,
  `php artisan optimize` and `php artisan filament:optimize`. These ran with
  local PHP containers and no persistent database. No hosting deployment
  was attempted.
- [x] Repeat setup in a separate ARM64 Docker project for the hardening pass.
  Verify duplicate directory names get distinct projects and session cookies,
  explicit overrides survive, and legacy environments use the host IDs.
- [x] Run `scripts/smoke.sh` after setup. Verify refusal of a Unix socket
  in the network-disabled container, the migrated admin column, Redis ping,
  HTTP health, guest redirect, login form, Vite client and asset manifest.
- [x] Exercise administrator creation at the bcrypt byte boundary, rejected
  passwords, duplicate accounts, unattended input and local avatar escaping
  in isolated Pest tests. Repeat the no-dev install and cache checks.
- [ ] Run hosted GitHub Actions after review and authorization to push.
  Local Docker checks do not establish the hosted runner result.

Do not reset databases, prune networks or remove data volumes. If Docker's
default address pools are exhausted, see the README for a local override.
