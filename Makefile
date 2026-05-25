# Project Makefile — common dev and CI targets
# Use `make help` to see all available targets

.DEFAULT_GOAL := help
SHELL         := /usr/bin/env bash
.SHELLFLAGS   := -euo pipefail -c

# ---- variables ----------------------------------------------------------------
PYTHON      ?= python3
PIP         ?= $(PYTHON) -m pip
IMAGE_REPO  ?= ghcr.io/anup-org/myapp
IMAGE_TAG   ?= $(shell git rev-parse --short HEAD 2>/dev/null || echo dev)
COMPOSE     ?= docker compose

# ---- meta ---------------------------------------------------------------------
.PHONY: help
help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"; printf "Available targets:\n"} \
	  /^[a-zA-Z0-9_-]+:.*##/ { printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

# ---- environment --------------------------------------------------------------
.PHONY: install
install: ## Install dev dependencies
	$(PIP) install --upgrade pip
	$(PIP) install -e ".[dev]"

.PHONY: clean
clean: ## Remove build artifacts, caches, and __pycache__
	rm -rf build/ dist/ *.egg-info .pytest_cache .ruff_cache .mypy_cache htmlcov .coverage
	find . -type d -name __pycache__ -prune -exec rm -rf {} +

# ---- quality ------------------------------------------------------------------
.PHONY: lint
lint: ## Run ruff lint
	ruff check .

.PHONY: format
format: ## Auto-format with ruff
	ruff format .
	ruff check --fix .

.PHONY: typecheck
typecheck: ## Run mypy
	mypy src/

.PHONY: test
test: ## Run pytest with coverage
	pytest -q --cov=src --cov-report=term-missing --cov-report=html

.PHONY: test-fast
test-fast: ## Run pytest without coverage
	pytest -q --no-cov

.PHONY: check
check: lint typecheck test ## Run lint + typecheck + test (CI gate)

# ---- docker / k8s -------------------------------------------------------------
.PHONY: build
build: ## Build container image
	docker build -t $(IMAGE_REPO):$(IMAGE_TAG) .

.PHONY: push
push: build ## Push image to registry
	docker push $(IMAGE_REPO):$(IMAGE_TAG)

.PHONY: up
up: ## Start local stack with docker compose
	$(COMPOSE) up -d

.PHONY: down
down: ## Stop local stack
	$(COMPOSE) down

.PHONY: logs
logs: ## Tail logs from local stack
	$(COMPOSE) logs -f

# ---- database -----------------------------------------------------------------
.PHONY: db-migrate
db-migrate: ## Apply pending migrations (alembic)
	alembic upgrade head

.PHONY: db-rollback
db-rollback: ## Roll back the last migration
	alembic downgrade -1

.PHONY: db-shell
db-shell: ## Open psql shell against the local DB
	$(COMPOSE) exec postgres psql -U postgres myapp
