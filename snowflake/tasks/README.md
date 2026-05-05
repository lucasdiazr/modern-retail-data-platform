# `snowflake/tasks/`

Snowflake **Tasks** and **Streams** that orchestrate incremental
refreshes inside the warehouse.

## Purpose

Drive the `STAGE → DWH → MART` chain reactively (Streams emit on RAW
arrival; Tasks consume them) and run the hourly anomaly-detection
sweep that feeds the AI layer.

## What lives here

- Stream definitions on `RAW.*` tables that capture inserts.
- Task DAGs that wrap dbt model runs (`EXECUTE TASK` chains).
- The anomaly-detection Task that calculates freshness and row-count
  baselines, writes deltas to `_META.anomaly_events`, and is consumed
  by the Anomaly Detection Agent in [`ai/anomaly-agent/`](../../ai/anomaly-agent/).

## Conventions

- **Task ownership** sits with a dedicated `RL_TASK_RUNNER` role to
  isolate orchestration permissions from human roles.
- **Schedule cadence** matches the table in [`docs/architecture.md`](../../docs/architecture.md):
  ELT every 15 minutes, MART hourly, anomaly check hourly.
- **Failure handling**: every Task has a notification integration that
  posts to the GitHub Actions side via the Anomaly Agent.

## Status

Not yet implemented — Phase 2 deliverable.
