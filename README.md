# Modern Retail Data Platform

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Python 3.11](https://img.shields.io/badge/python-3.11-blue.svg)](https://www.python.org/downloads/release/python-3110/)
[![Code style: black](https://img.shields.io/badge/code%20style-black-000000.svg)](https://github.com/psf/black)
[![Linter: ruff](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/astral-sh/ruff/main/assets/badge/v2.json)](https://github.com/astral-sh/ruff)
[![dbt](https://img.shields.io/badge/dbt-core_1.8+-FF694B.svg)](https://www.getdbt.com/)
[![Snowflake](https://img.shields.io/badge/Snowflake-Enterprise-29B5E8.svg)](https://www.snowflake.com/)
[![Last commit](https://img.shields.io/github/last-commit/lucasdiazruarte/modern-retail-data-platform.svg)](https://github.com/lucasdiazruarte/modern-retail-data-platform/commits/main)

> An end-to-end synthetic e-commerce data platform that simulates a
> legacy → modern migration: PostgreSQL OLTP → Snowflake multi-layer
> warehouse → dbt-modeled marts → AI-augmented operations.

---

## Why this project

Real-world data platforms are rarely greenfield. They are migrations:
a transactional database accumulated over years, a freshly-provisioned
cloud warehouse, a backlog of "should we model this in dbt or just
view it?" decisions, and a team that needs to keep the business
running while rebuilding the foundation.

This repository reproduces that situation in miniature, end-to-end and
in public, so that every architectural choice, optimization technique,
and AI-augmentation pattern is documented and defensible.

It is built as a **portfolio piece** by [Lucas Diaz Ruarte](mailto:lucasdiazruarte@gmail.com),
a Data Engineer in Madrid targeting senior AI-augmented Data Engineering
roles.

---

## Architecture

```mermaid
flowchart LR
    subgraph SRC["SOURCE — Legacy OLTP"]
        PG[("PostgreSQL 16<br/>users · products · orders<br/>order_items · payments<br/>web_events")]
    end

    subgraph ELT["ELT (Python)"]
        EXTRACT["Extract<br/>(batch + incremental,<br/>high-watermark)"]
        PARQUET[["Parquet<br/>landing"]]
        STAGE_LOAD["Snowflake stage<br/>+ COPY INTO"]
    end

    subgraph SF["SNOWFLAKE — 4-layer DWH"]
        RAW[("RAW<br/>1:1 source<br/>partitioned by load_date")]
        STG[("STAGE<br/>typed, deduped,<br/>surrogate keys")]
        DWH[("DWH — Kimball<br/>fact_orders · fact_events<br/>dim_customer (SCD2)<br/>dim_product · dim_date<br/>dim_geography")]
        MART[("MART<br/>customer_360<br/>product_performance<br/>cohort_analysis")]
    end

    subgraph TX["TRANSFORM (dbt-core)"]
        DBT["models · tests · snapshots<br/>docs · lineage"]
    end

    subgraph OPS["ORCHESTRATION & OPS"]
        TASKS["Snowflake Tasks + Streams"]
        CI["GitHub Actions CI/CD"]
        OPT["Optimization<br/>clustering · search opt<br/>MVs · resource monitor"]
    end

    subgraph AI["AI LAYER (month 3)"]
        MCP["MCP Server<br/>'Platform Operator'"]
        RAG["Catalog Copilot<br/>(RAG + Streamlit)"]
        ANOM["Anomaly Agent<br/>(hourly Task → LLM → GitHub issue)"]
    end

    PG --> EXTRACT --> PARQUET --> STAGE_LOAD --> RAW
    RAW --> STG --> DWH --> MART
    DBT -.models.-> STG
    DBT -.models.-> DWH
    DBT -.models.-> MART
    TASKS -.schedule.-> DBT
    CI -.deploy.-> DBT
    OPT -.tunes.-> SF
    SF --> MCP
    SF --> RAG
    SF --> ANOM
```

See [docs/architecture.md](docs/architecture.md) for layer-by-layer detail.

---

## Stack

| Layer              | Technology                                              |
| ------------------ | ------------------------------------------------------- |
| Source OLTP        | PostgreSQL 16 (Docker)                                  |
| Synthetic data     | Faker, Mimesis                                          |
| ELT                | Python 3.11, PyArrow, snowflake-connector-python        |
| Warehouse          | Snowflake (Enterprise trial, AWS `eu-west-1`)           |
| Transformations    | dbt-core 1.8+                                           |
| Orchestration      | Snowflake Tasks + Streams, GitHub Actions               |
| AI / RAG           | Anthropic SDK, MCP Python SDK, pgvector, Streamlit      |
| Tooling            | uv, ruff, black, pytest, pre-commit, conventional-commits |
| Containerization   | Docker, docker-compose                                  |

No dependency is added without an explicit decision — see [docs/decisions/](docs/decisions/).

---

## Roadmap

### Month 1 — Foundation
- [x] Phase 0: project scaffold, tooling, ADRs, CI placeholder
- [ ] Synthetic data generator (Faker/Mimesis) seeding 100k-row OLTP
- [ ] Postgres → Parquet → Snowflake RAW load (full + incremental)
- [ ] Snowflake account, RBAC, warehouse XS, resource monitor at 50/75/90%
- [ ] dbt project skeleton with first STAGE models + tests

### Month 2 — Modeling & optimization
- [ ] DWH layer: Kimball facts and dimensions, SCD2 on `dim_customer`
- [ ] MART layer: `customer_360`, `product_performance`, `cohort_analysis`
- [ ] Scale data to multi-million-row volumes
- [ ] Optimization showcase with before/after benchmarks
  (clustering keys, search optimization, MVs, query acceleration,
  warehouse sizing) — each one documented in `docs/optimization/`
- [ ] Snowflake Tasks + Streams for incremental orchestration
- [ ] GitHub Actions: dbt build on PR, deploy on merge

### Month 3 — AI augmentation
- [ ] MCP server "Platform Operator" with platform-introspection tools
- [ ] Catalog Copilot: RAG over DDLs + dbt manifest + docs (pgvector + Streamlit)
- [ ] Anomaly Detection Agent: hourly Snowflake Task → LLM triage → GitHub issue
- [ ] Final write-up: architecture deep-dive, optimization results, lessons

---

## Setup

### Prerequisites
- macOS or Linux
- Docker Desktop (or compatible)
- Python 3.11
- [`uv`](https://docs.astral.sh/uv/) (recommended) or `pip` + `venv`
- A Snowflake trial account (Enterprise edition, AWS `eu-west-1` recommended)

### Bootstrap

```bash
# 1. Configure environment
cp .env.example .env
# edit .env and set POSTGRES_PASSWORD, SNOWFLAKE_*, ANTHROPIC_API_KEY...

# 2. Install Python dependencies (dev group included)
uv sync

# 3. Install pre-commit hooks
uv run pre-commit install --hook-type pre-commit --hook-type commit-msg

# 4. Bring up local Postgres
docker compose up -d
docker compose ps   # verify postgres is healthy
```

A `Makefile` is provided with shortcuts:

```bash
make help     # list available targets
make up       # docker compose up -d
make down     # docker compose down
make lint     # ruff check + black --check
make format   # ruff --fix + black
make test     # pytest
```

---

## Project status

**Current phase**: Phase 0 — Bootstrap (scaffolding only, no business logic).

**Next milestone**: synthetic data generator seeding a 100k-row OLTP, end-to-end
extract to Snowflake RAW.

---

## Repository conventions

- **Conventional Commits** (`feat:`, `fix:`, `docs:`, `refactor:`, `chore:`, `ci:`, `test:`).
- **Architecture Decision Records** (MADR format) in [docs/decisions/](docs/decisions/) for every load-bearing choice.
- **Synthetic data only** — no real customer data ever enters this repo.
- **Secrets never committed** — `.env` is gitignored, GitHub Secrets cover CI.
- **Snowflake cost discipline** — warehouse XS by default, `AUTO_SUSPEND=60s`, resource monitor with 50/75/90% alerts.

---

## License

[MIT](LICENSE) © 2026 Lucas Diaz Ruarte
