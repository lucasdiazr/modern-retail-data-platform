# `snowflake/ddl/`

Declarative DDL for the Snowflake side of the platform.

## Purpose

Single source of truth for everything Snowflake-managed that does not
belong to dbt: databases, schemas, roles, warehouses, resource monitors,
file formats, stages, and the `RAW` tables.

## What lives here

- `00_account/` — account-level objects (warehouses, resource monitors,
  RBAC: `SYSADMIN`, custom roles).
- `10_database/` — `RETAIL` database, schemas (`RAW`, `STAGE`, `DWH`,
  `MART`, `_META`).
- `20_raw/` — `RAW.*` tables (1:1 with source), file formats, stages.
- `30_security/` — masking policies, row-access policies (where used).

## Conventions

- **Idempotent SQL.** All DDL uses `CREATE … IF NOT EXISTS` or
  `CREATE OR REPLACE` deliberately, never accidentally.
- **Sequential numbering** so apply order is unambiguous when scripted.
- **Warehouse defaults**: size `XS`, `AUTO_SUSPEND = 60` seconds,
  `AUTO_RESUME = TRUE`. Any deviation is justified in the file header
  and tracked in `docs/optimization/`.
- **Resource monitor**: alerts at 50/75/90% of the monthly credit
  budget, hard suspension at 100%.

## Status

Not yet implemented — Phase 1 deliverable.
