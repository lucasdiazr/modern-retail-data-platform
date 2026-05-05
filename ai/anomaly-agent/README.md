# `ai/anomaly-agent/`

Anomaly Detection Agent — closes the loop between Snowflake-side
observations and GitHub-side incident tracking.

## Purpose

Detect freshness and row-count anomalies in DWH / MART tables, ask an
LLM to classify the likely root cause, and open a GitHub issue with
context (table, deltas, recent dbt runs, suggested next actions).

## Flow

1. A Snowflake Task ([`snowflake/tasks/`](../../snowflake/tasks/))
   computes hourly baselines and writes deltas above threshold to
   `_META.anomaly_events`.
2. This agent (a small Python service triggered by the same cron as
   the Task, or by a Snowflake notification integration) reads new
   rows from `_META.anomaly_events`.
3. Each anomaly is sent to Claude with structured context.
4. The classified incident becomes a GitHub issue via the GitHub API,
   labeled by severity and suspected layer (`elt`, `dbt`, `task`).

## Conventions

- **Idempotent issue creation.** Repeat anomalies append a comment to
  the existing issue rather than spawning duplicates.
- **No autonomous remediation.** The agent diagnoses and reports; it
  never restarts pipelines or rewrites SQL.

## Status

Not yet implemented — Phase 3 (month 3) deliverable.
