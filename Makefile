.DEFAULT_GOAL := help
SHELL := /bin/bash

# ---------------------------------------------------------------------------
# Modern Retail Data Platform — task runner.
# Run `make help` for the list of targets.
# ---------------------------------------------------------------------------

.PHONY: help up down logs ps psql install hooks lint format test clean

help: ## Show this help.
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  \033[36m%-12s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

# --- Local services ---------------------------------------------------------

up: ## Start local Postgres (detached).
	docker compose up -d
	docker compose ps

down: ## Stop local services (data volume preserved).
	docker compose down

logs: ## Tail logs from local services.
	docker compose logs -f

ps: ## Show local service status.
	docker compose ps

psql: ## Open a psql shell against the local OLTP.
	docker compose exec postgres psql -U $${POSTGRES_USER:-retail} -d $${POSTGRES_DB:-retail_oltp}

# --- Python toolchain -------------------------------------------------------

install: ## Sync Python dependencies (dev group included).
	uv sync

hooks: ## Install pre-commit hooks (pre-commit + commit-msg).
	uv run pre-commit install --hook-type pre-commit --hook-type commit-msg

lint: ## Run ruff + black --check.
	uv run ruff check .
	uv run black --check .

format: ## Auto-fix with ruff and reformat with black.
	uv run ruff check --fix .
	uv run black .

test: ## Run pytest (excludes slow / integration by default).
	uv run pytest -m "not slow and not integration"

clean: ## Remove caches and build artifacts.
	rm -rf .pytest_cache .ruff_cache .mypy_cache build dist *.egg-info
	find . -type d -name __pycache__ -prune -exec rm -rf {} +
