# `ai/mcp-server/`

Model Context Protocol server: **Platform Operator**.

## Purpose

Expose platform-introspection tools to any MCP-aware client (Claude
Code, Claude Desktop, custom agents). The server reads from Snowflake
and the dbt manifest; it never writes data — only observations and
recommendations.

## Tools (target surface)

| Tool                       | Description                                                                 |
| -------------------------- | --------------------------------------------------------------------------- |
| `get_table_health`         | Row count, freshness, last load timestamp, anomaly status for a given table. |
| `analyze_query_cost`       | Parse a query, return estimated credit cost and partition-prune ratio.       |
| `find_unused_tables`       | Surface tables with no read activity in the last N days.                     |
| `suggest_clustering_key`   | Recommend a clustering key for a target table based on query patterns.       |
| `summarize_failed_jobs`    | Aggregate recent Task / dbt failures with likely root cause.                 |

## Conventions

- **Read-only.** No tool ever mutates warehouse state.
- **Typed responses** with explicit schemas — every tool returns a
  Pydantic model the LLM can reliably parse.
- **Cached connection** to Snowflake; warehouse is XS and resumes on
  demand.

## Status

Not yet implemented — Phase 3 (month 3) deliverable.
