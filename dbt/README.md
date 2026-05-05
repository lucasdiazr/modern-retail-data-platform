# `dbt/`

dbt-core project for the warehouse transformations.

## Purpose

Implement the `STAGE → DWH → MART` modeling chain with tests, docs,
lineage, and snapshots.

## Project name

`retail_dwh`.

## Layout (target)

```
dbt/
├── dbt_project.yml
├── profiles.yml          # gitignored
├── packages.yml
├── models/
│   ├── staging/          # one model per source entity
│   ├── dwh/              # Kimball facts and dimensions
│   └── marts/            # business-facing wide tables
├── snapshots/            # SCD2 for dim_customer
├── seeds/                # small reference data (countries, holidays...)
├── macros/
└── tests/                # custom data tests (grain, SCD2 invariants)
```

## Conventions

- **Materialization defaults**: `view` for staging, `table` for DWH,
  `incremental` for the largest facts.
- **Tests on every model**: `unique` and `not_null` on PKs; `relationships`
  on FKs; custom grain tests on facts.
- **Snapshots** drive `dim_customer` SCD2. Snapshot strategy =
  `check`, columns = the attributes whose history matters.
- **`dbt docs generate`** runs in CI; the generated site is an artifact
  (and, in month 2, a GitHub Pages publication).

## Status

Not yet implemented — Phase 1 (staging models) and Phase 2 (DWH + MART)
deliverables.
