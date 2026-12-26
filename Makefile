COMPOSE := ./scripts/compose.sh
.DEFAULT_GOAL := help
.PHONY: help configure init resume build up down workers logs shell bash deps migrate admin test lint format assets status

help:
	@printf '%s\n' 'configure  Create .env without starting services' 'init       Initialize a new local project' 'resume     Continue setup with an existing .env' 'build      Build PHP and Vite images' 'up         Start core services' 'down       Stop containers (keep data volumes)' 'workers    Start optional queue and scheduler' 'logs       Follow logs' 'shell      Open PHP shell' 'deps       Install dependencies (stop Vite first)' 'migrate    Guarded local migrations' 'admin      Create a new admin interactively' 'test       Run isolated Pest tests' 'lint       Check PHP formatting' 'format     Format PHP' 'assets     Build production frontend assets' 'status     Show environment versions and services'

configure:
	./init-project.sh --configure

init:
	./init-project.sh

resume:
	./init-project.sh --resume

build:
	$(COMPOSE) build php vite

up:
	$(COMPOSE) up -d

down:
	$(COMPOSE) --profile workers down
	rm -f public/hot

workers:
	$(COMPOSE) --profile workers up -d

logs:
	$(COMPOSE) logs -f

shell bash:
	$(COMPOSE) exec php sh

deps:
	./scripts/install-dependencies.sh

migrate:
	$(COMPOSE) exec -T php php scripts/migrate-local.php

admin:
	$(COMPOSE) exec php php artisan filamentstack:make-admin

test:
	$(COMPOSE) run --rm --no-deps test

lint:
	$(COMPOSE) run --rm --no-deps php vendor/bin/pint --test

format:
	$(COMPOSE) run --rm --no-deps php vendor/bin/pint

assets:
	$(COMPOSE) run --rm --no-deps vite npm run build

status:
	$(COMPOSE) ps
	$(COMPOSE) exec -T php php -v
	$(COMPOSE) exec -T php php artisan --version
	$(COMPOSE) exec -T php composer show filament/filament
	$(COMPOSE) exec -T php composer show livewire/livewire
	$(COMPOSE) exec -T vite node --version
	$(COMPOSE) exec -T vite npm list vite tailwindcss
	$(COMPOSE) exec -T mysql mysql --version
	$(COMPOSE) exec -T redis redis-server --version

.PHONY: artisan composer npm
artisan:
	$(COMPOSE) exec php php artisan $(cmd)

composer:
	$(COMPOSE) exec php composer $(cmd)

npm:
	$(COMPOSE) exec vite npm $(cmd)
