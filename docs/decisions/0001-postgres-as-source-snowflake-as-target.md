---
status: accepted
date: 2026-05-04
deciders: Lucas Diaz Ruarte
consulted: -
informed: -
---

# 0001 — PostgreSQL as source, Snowflake as target

## Context and Problem Statement

The portfolio's narrative is "legacy → modern data platform migration".
That narrative requires two distinct systems with credible roles:

- A **transactional source** that is plausible as a real e-commerce
  backend: row-oriented, normalized, OLTP-tuned, runnable locally so
  the project is reproducible without paying for a managed database.
- An **analytical target** that is the destination most senior
  Data-Engineer roles in Madrid and London (the target job market)
  expect candidates to know in depth.

What combination of source and target should the platform standardize on?

## Decision Drivers

- **Reproducibility on a laptop.** The source must be runnable end-to-end
  without a cloud account so a recruiter or a future contributor can
  bring the repo up in minutes.
- **Job-market relevance.** The target must match the warehouses listed
  in real Madrid / London senior DE job posts.
- **Showcasing optimization.** The target must expose a rich set of
  optimization levers (clustering, materialized views, search
  optimization, query profiling) that justify a deep `docs/optimization/`
  section.
- **Cost ceiling.** Snowflake spend must fit a $400 trial budget with
  warehouse XS as the default.
- **Tooling depth.** dbt-core, the de-facto modeling standard, must
  have first-class adapter support.

## Considered Options

1. **PostgreSQL → Snowflake** (selected).
2. **MySQL → BigQuery.**
3. **PostgreSQL → BigQuery.**
4. **PostgreSQL → Databricks SQL Warehouse.**
5. **PostgreSQL → DuckDB / MotherDuck.**

## Decision Outcome

**Chosen: PostgreSQL 16 (Docker) as source, Snowflake (Enterprise trial,
AWS `eu-west-1`) as target.**

This pairing maximizes job-market relevance for the target geography,
gives the deepest optimization surface to write about, and keeps the
source side fully local and free.

### Positive consequences

- The source runs entirely in Docker. Reproducible on a laptop, no cloud
  bill for the OLTP side.
- Snowflake Enterprise unlocks Search Optimization Service, Materialized
  Views, and Dynamic Tables — exactly the surface area that the
  `docs/optimization/` showcase needs.
- dbt-core has mature adapters for both ends. CI pipelines have known
  patterns.
- Snowflake's job-post density in Madrid and London is the highest of
  the candidates considered.
- Postgres in month 3 doubles as the host for **pgvector**, powering the
  Catalog RAG without introducing yet another database.

### Negative consequences

- Snowflake costs are real even on a trial. Mitigated by warehouse XS
  default, `AUTO_SUSPEND=60s`, and a Resource Monitor with 50/75/90%
  alerts and a hard 100% suspension.
- The trial expires after 30 days unless funded. Plan calls for keeping
  the most expensive operations (large clustering rebuilds, search
  optimization on 100M-row tables) toward the end of month 2 once the
  pipeline is stable.
- Cross-cloud egress fees if Postgres ever moves out of the laptop.
  Out of scope while Postgres stays local.

## Pros and Cons of the Options

### Option 1: PostgreSQL → Snowflake (chosen)

- ✅ Highest job-market relevance for Madrid / London senior DE.
- ✅ Richest optimization surface (clustering, search opt, MVs, QAS).
- ✅ Postgres also hosts pgvector for the AI layer.
- ✅ Strong dbt adapter on both ends.
- ⚠️ Snowflake spend has to be actively managed.

### Option 2: MySQL → BigQuery

- ✅ Free BigQuery sandbox tier exists.
- ❌ MySQL is less common in the modern e-commerce stack we want to
  emulate; Postgres is the more credible source.
- ❌ BigQuery's optimization story is narrower (partitioning + clustering
  + MVs); fewer differentiating levers to write about.

### Option 3: PostgreSQL → BigQuery

- ✅ Sandbox tier removes cost concern.
- ❌ Same optimization-narrative limitation as Option 2.
- ❌ Lower density of senior BigQuery roles in Madrid vs Snowflake.

### Option 4: PostgreSQL → Databricks SQL Warehouse

- ✅ Strong analytical engine, growing market presence.
- ❌ Steeper setup than Snowflake; Lakehouse narrative dilutes the
  "warehouse migration" framing this repo is built around.
- ❌ dbt experience and ergonomics are less mature than on Snowflake.

### Option 5: PostgreSQL → DuckDB / MotherDuck

- ✅ Zero cost, fast iteration.
- ❌ DuckDB does not match what hiring teams expect a senior DE to have
  shipped in production; this kills the portfolio signal.

## Validation

- Confirm the decision after Phase 0 by attempting an end-to-end load of
  the 100k-row dataset; if Snowflake setup or cost projections invalidate
  the assumptions, supersede this ADR.
- Track Snowflake credit consumption weekly via Resource Monitor.

## More information

See [docs/architecture.md](../architecture.md) for the full target
architecture and how each layer interacts.
