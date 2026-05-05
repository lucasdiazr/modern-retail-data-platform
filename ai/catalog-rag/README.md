# `ai/catalog-rag/`

Catalog Copilot — a retrieval-augmented chat over the platform's own
metadata.

## Purpose

Answer "ask the warehouse" questions: *"Which model produces
`mart.customer_360.lifetime_spend`?"*, *"Which dim is SCD2 and why?"*,
*"What clustering key are we using on `fact_orders` and why?"*.

## What it indexes

- All Snowflake DDL (`snowflake/ddl/`).
- The dbt manifest (`dbt/target/manifest.json`).
- Optimization write-ups (`docs/optimization/`).
- ADRs (`docs/decisions/`).

## Stack

- **Embeddings + vector store**: pgvector running in a separate Postgres
  container (introduced in month 3 alongside this module).
- **LLM**: Anthropic Claude via the Anthropic SDK.
- **Frontend**: Streamlit, single-page chat UI.

## Conventions

- **Source-cited answers.** Every response links back to the file and
  line that grounded it.
- **Reindex on dbt run completion** so the catalog never drifts from the
  warehouse state.

## Status

Not yet implemented — Phase 3 (month 3) deliverable.
