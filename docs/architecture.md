# Architecture

This document describes the target architecture of the Modern Retail
Data Platform. It is the source of truth for layer responsibilities,
data flow, and modeling decisions. Major decisions are also recorded
as ADRs under [decisions/](decisions/).

> Status: target architecture. Most components are not yet implemented;
> the repository is in **Phase 0 — Bootstrap**.

---

## High-level data flow

```mermaid
flowchart TB
    subgraph S["SOURCE — Legacy OLTP (PostgreSQL 16, Docker)"]
        direction LR
        SU[users]
        SP[products]
        SO[orders]
        SOI[order_items]
        SPM[payments]
        SE[web_events]
    end

    subgraph E["ELT — Python"]
        direction LR
        EX["extract.py<br/>(batch + incremental,<br/>high-watermark)"]
        PQ[["Parquet landing<br/>(local / S3 stage)"]]
        LD["load.py<br/>PUT + COPY INTO"]
    end

    subgraph SF["SNOWFLAKE"]
        direction TB
        subgraph SF_RAW["RAW — append-only, 1:1 with source"]
            R1[(raw.users)]
            R2[(raw.orders)]
            R3[(raw.web_events)]
        end
        subgraph SF_STG["STAGE — typed, deduped, surrogate keys"]
            G1[(stg.customers)]
            G2[(stg.orders)]
            G3[(stg.events)]
        end
        subgraph SF_DWH["DWH — Kimball star schema"]
            D1[(dim_customer<br/>SCD2)]
            D2[(dim_product)]
            D3[(dim_date)]
            D4[(dim_geography)]
            F1[(fact_orders)]
            F2[(fact_events)]
        end
        subgraph SF_MART["MART — business-facing"]
            M1[(customer_360)]
            M2[(product_performance)]
            M3[(cohort_analysis)]
        end
    end

    subgraph T["TRANSFORM — dbt-core"]
        DBT["models · snapshots<br/>tests · docs · lineage"]
    end

    subgraph O["ORCHESTRATION"]
        TASK["Snowflake Tasks + Streams<br/>(incremental triggers)"]
        GHA["GitHub Actions<br/>(CI/CD: dbt build on PR, deploy on merge)"]
    end

    subgraph A["AI LAYER (month 3)"]
        MCP["MCP Server<br/>'Platform Operator'"]
        RAG["Catalog Copilot<br/>(pgvector + Streamlit)"]
        ANOM["Anomaly Detection Agent"]
    end

    S --> EX --> PQ --> LD --> SF_RAW
    SF_RAW --> SF_STG --> SF_DWH --> SF_MART
    DBT -.models.-> SF_STG
    DBT -.models.-> SF_DWH
    DBT -.models.-> SF_MART
    TASK -.schedules.-> DBT
    GHA  -.deploys.-> DBT
    SF --> MCP
    SF --> RAG
    SF --> ANOM
```

---

## Layer responsibilities

### 1. SOURCE — PostgreSQL OLTP

A single Postgres 16 instance running in Docker, populated by a
synthetic data generator. It plays the role of a legacy transactional
database: normalized, write-optimized, indexes tuned for OLTP access
patterns.

**Tables**:

- `users` — customer accounts. ~5M rows at scale.
- `products` — SKU catalog. ~50k rows at scale.
- `orders` — order headers. ~30M rows at scale.
- `order_items` — order line items. ~100M rows at scale.
- `payments` — payment events keyed to orders.
- `web_events` — clickstream / behavioral events. ~200M rows at scale.

**Generator strategy**: Faker + Mimesis for realistic distributions
(skewed customer activity, seasonal order volumes, basket-size power
law). Always seeded for reproducibility.

### 2. ELT — Python

Two scripts, both idempotent:

- `extract.py` — reads from Postgres in batches; supports both full
  refresh and incremental mode using a high-watermark column
  (`updated_at` or `event_ts`). Emits Parquet to a local landing
  directory (later, an S3 / Snowflake internal stage).
- `load.py` — `PUT`s the Parquet files into a Snowflake stage and
  issues `COPY INTO` against the matching `RAW` table.

**Watermark store**: a small `_meta.high_watermarks` table in Snowflake.
Each ELT run reads, advances, and writes back atomically.

### 3. SNOWFLAKE — four-layer warehouse

#### 3a. RAW

- One schema per source.
- One table per source table, append-only.
- Partitioning convention: `load_date` derived from the load timestamp;
  used for clustering on the largest tables.
- No transformations beyond column types Snowflake forces.

#### 3b. STAGE

- One model per source entity.
- Responsibilities: deduplicate by natural key, normalize types and
  enums, attach surrogate keys (UUID v7 / Snowflake `SHA2_BINARY`),
  validate basic invariants (non-null PKs, FK referential integrity
  via dbt tests).
- Materialized as `view` for cheap iteration, switched to `table` once
  patterns stabilize.

#### 3c. DWH (Kimball star schema)

- **Facts**:
  - `fact_orders` — grain: one row per order item. Conformed to
    `dim_date`, `dim_customer`, `dim_product`, `dim_geography`.
  - `fact_events` — grain: one row per web event.
- **Dimensions**:
  - `dim_customer` — SCD Type 2 (effective windows, `is_current` flag).
  - `dim_product` — SCD Type 1 for now; revisit if pricing history
    becomes interesting.
  - `dim_date` — generated 2010–2035, includes fiscal calendar.
  - `dim_geography` — country / region / city, populated from
    customer + shipping addresses.

#### 3d. MART

- **`customer_360`** — one wide row per customer; lifetime spend,
  recency, frequency, monetary, last-N events, churn flags.
- **`product_performance`** — sales, returns, margin per SKU per period.
- **`cohort_analysis`** — retention curves by signup cohort.

### 4. TRANSFORM — dbt-core

- Project name: `retail_dwh`.
- Folder convention: `models/staging/`, `models/dwh/`, `models/marts/`.
- Tests: `unique`, `not_null`, `relationships` on all PKs and FKs;
  custom tests for SCD2 invariants and grain checks on facts.
- `snapshots/` powers SCD2 for `dim_customer`.
- `docs generate` runs in CI; the generated site is published as a
  GitHub Pages artifact (deferred to month 2).

### 5. ORCHESTRATION

- **Snowflake Tasks + Streams** drive incremental refreshes inside
  Snowflake (e.g. STAGE → DWH triggered by RAW arrivals).
- **GitHub Actions** drive dbt builds: full build on PR (against a
  `ci` schema), deploy to `prod` schema on merge to `main`.

### 6. OPTIMIZATION (portfolio centerpiece)

Every technique is documented in `docs/optimization/<technique>.md`
with: (1) the problem, (2) the diagnosis (query profile, partition
prune ratio, etc.), (3) the change, (4) before/after benchmarks, (5)
trade-offs.

Planned write-ups:
- Clustering keys (choosing keys for `fact_orders`, `fact_events`).
- Search optimization service on high-cardinality lookups.
- Materialized views for hot aggregates.
- Query Acceleration Service.
- Warehouse sizing and the cost of XS vs scaling out for spikes.
- Resource monitor: 50/75/90% alerts and forced suspension.

### 7. AI LAYER (month 3)

- **MCP Server "Platform Operator"** — exposes platform-introspection
  tools: `get_table_health`, `analyze_query_cost`, `find_unused_tables`,
  `suggest_clustering_key`, `summarize_failed_jobs`.
- **Catalog Copilot** — RAG over DDLs, dbt manifest, optimization docs;
  vectors in pgvector; Streamlit frontend for "ask the warehouse"
  queries.
- **Anomaly Detection Agent** — hourly Snowflake Task computes
  freshness and row-count baselines; deltas above threshold are sent
  to an LLM for triage; classified incidents open a GitHub issue with
  context.

---

## Modeling decisions (summary)

- **Kimball over Data Vault.** The portfolio is optimized for
  legibility to a hiring engineer, not for warehouse-team scale.
- **SCD2 only on `dim_customer`.** That is where business questions
  about historical attributes (segment, plan tier) actually arise.
- **Surrogate keys on all dims** so we can re-issue without breaking
  facts.
- **`fact_orders` grain = order item.** Order-header grain throws
  away the most-asked questions (basket composition, per-SKU
  attribution).

---

## Data flow timing

| Stage          | Cadence        | Mechanism                              |
|----------------|----------------|----------------------------------------|
| OLTP writes    | continuous     | synthetic generator                    |
| ELT (RAW)      | every 15 min   | Python script triggered by GHA cron    |
| STAGE refresh  | on RAW arrival | Snowflake Stream + Task                |
| DWH refresh    | on STAGE close | dbt build via Task                     |
| MART refresh   | hourly         | dbt build via Task                     |
| Anomaly check  | hourly         | Snowflake Task → LLM → GitHub          |

---

## Related decisions

- [0001 — PostgreSQL as source, Snowflake as target](decisions/0001-postgres-as-source-snowflake-as-target.md)
- [0002 — Tooling baseline (uv, ruff, black, pytest, pre-commit, MIT, Python 3.11)](decisions/0002-tooling-baseline.md)
