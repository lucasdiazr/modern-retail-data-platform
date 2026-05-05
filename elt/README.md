# `elt/`

Python-based Extract-Load layer that moves data from the local
PostgreSQL OLTP into the Snowflake `RAW` schema.

## Purpose

Implement the pattern: **Postgres → Parquet → Snowflake stage → `COPY INTO`**.

## What lives here

- `extract.py` — reads Postgres in batches; supports full refresh and
  incremental mode driven by a high-watermark column (`updated_at` /
  `event_ts`). Emits Parquet to a local landing directory (or S3 /
  Snowflake internal stage when scaled).
- `load.py` — `PUT`s Parquet files into a Snowflake stage and issues
  `COPY INTO` against the matching `RAW` table.
- Watermark management against a small `_meta.high_watermarks` table
  in Snowflake.

## Conventions

- **Idempotent.** Re-running an ELT job for the same window must not
  duplicate rows or move the watermark backwards.
- **Atomic watermark updates.** Read, advance, and write back in one
  transaction.
- **Batch sizes** stay small enough to keep Snowflake's `COPY INTO`
  efficient (typically tens-to-hundreds of MB per file).

## Status

Not yet implemented — Phase 1 deliverable.
