# `source-generator/`

Synthetic OLTP data generator for the legacy PostgreSQL source.

## Purpose

Populate the `retail_oltp` Postgres database with realistic synthetic
data: `users`, `products`, `orders`, `order_items`, `payments`,
`web_events`. The generator is the single source of truth for data
volumes and distributions; everything downstream (ELT, dbt, MART) is
designed against what this module produces.

## What lives here

- DDL bootstrap for the OLTP schema.
- Faker / Mimesis-driven generators with seeded distributions
  (skewed customer activity, seasonal order volumes, basket-size
  power law).
- Bulk loaders using `COPY` for high-throughput inserts.
- A CLI entry point that accepts a target scale (e.g. `--scale 100k`,
  `--scale 1m`, `--scale 10m`) so the same code path drives both
  small validation runs and the full multi-million-row load.

## Conventions

- **Always start small.** Default scale is 100k rows. Scale up only
  after the full pipeline has run end-to-end at the smaller scale.
- **Reproducible.** Every run takes a `--seed`; the same seed produces
  byte-identical output.
- **No real data, ever.** Synthetic-only is a hard project constraint.

## Status

Not yet implemented — Phase 1 deliverable.
