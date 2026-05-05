# CLAUDE.md

Context for any Claude Code session working in this repository. Read this
file in full before taking action.

---

## Project

**Modern Retail Data Platform** — a synthetic e-commerce data platform
that simulates a legacy → modern migration: PostgreSQL OLTP → Snowflake
multi-layer warehouse → dbt-modeled marts → AI-augmented operations.

The repository is a **public portfolio piece** built by Lucas Diaz Ruarte
(Data Engineer, Madrid, 6 years' experience) over a 3-month timeline. Its
purpose is to signal senior-level mastery to recruiters and hiring teams
in Madrid and London. Optimize every change for that signal.

## Audience

- Recruiters and hiring engineers reading the repo cold.
- Lucas, when he revisits a module weeks later.
- You, the next Claude session — assume nothing about prior context
  beyond this file and the code.

## Working language

- **Conversation with Lucas: Spanish.**
- **Everything written into the repo: English.** Code, comments, commit
  messages, docs, ADRs, subagent system prompts — all English. The repo
  is public and international.

---

## Architecture (locked)

Four data layers + one AI layer.

| # | Layer  | Tech                              | Purpose                                                       |
|---|--------|-----------------------------------|---------------------------------------------------------------|
| 1 | SOURCE | PostgreSQL 16 (Docker)            | Synthetic OLTP (`users`, `products`, `orders`, `order_items`, `payments`, `web_events`) |
| 2 | ELT    | Python                            | Postgres → Parquet → Snowflake stage → `COPY INTO`            |
| 3a | RAW    | Snowflake                        | 1:1 with source, partitioned by `load_date`                   |
| 3b | STAGE  | Snowflake                        | Cleaning, dedup, typing, surrogate keys                       |
| 3c | DWH    | Snowflake                        | Kimball: fact_orders, fact_events, dim_customer (SCD2), dim_product, dim_date, dim_geography |
| 3d | MART   | Snowflake                        | customer_360, product_performance, cohort_analysis            |
| 4 | TX     | dbt-core 1.8+                     | Tests, docs, lineage, snapshots                                |
| 5 | OPS    | Snowflake Tasks + Streams + GHA   | Orchestration, CI/CD                                           |
| 6 | OPT    | Snowflake features                | Clustering, search optimization, MVs, query acceleration, warehouse sizing — every technique benchmarked before/after in `docs/optimization/` |
| 7 | AI     | Anthropic SDK, MCP, pgvector      | MCP Operator, Catalog RAG, Anomaly Agent (month 3)             |

Final data volumes (after scale-up): 5M users, 30M orders, 100M order_items,
200M web_events. Always start at 100k rows and validate end-to-end before
scaling.

## Stack (locked — no additions without approval)

Python 3.11 · PostgreSQL 16 · Snowflake (Enterprise trial, AWS `eu-west-1`)
· dbt-core 1.8+ · pgvector (month 3) · MCP Python SDK · Anthropic SDK
· Streamlit · GitHub Actions · Docker / docker-compose · uv · ruff
· black · pytest · pre-commit.

---

## Hard constraints

1. **Synthetic data only.** No real customer data ever enters this repo.
2. **Snowflake cost discipline.** Warehouse XS by default, `AUTO_SUSPEND=60s`,
   resource monitor with alerts at 50/75/90% of monthly credit. Trial
   budget is $400.
3. **Always start small.** New pipelines run end-to-end at ~100k rows
   before scaling to millions.
4. **Secrets never committed.** `.env` is gitignored; GitHub Secrets
   cover CI. Pre-commit has `detect-private-key`.
5. **Conventional Commits, small commits.** No megacommits. Allowed
   types: `feat`, `fix`, `docs`, `refactor`, `chore`, `ci`, `test`,
   `perf`, `build`, `style`, `revert`.
6. **Every load-bearing decision becomes an ADR** in
   `docs/decisions/NNNN-title.md`, MADR format. Numbering is sequential,
   no gaps.
7. **No new libraries without proposing first.** Stack is curated.

## Repository conventions

- Layout: `source-generator/`, `elt/`, `snowflake/{ddl,tasks}/`, `dbt/`,
  `ai/{mcp-server,catalog-rag,anomaly-agent}/`, `docs/{,optimization,decisions}/`,
  `.github/workflows/`, `tests/`. Each carries a `README.md` describing
  its purpose.
- Linting: ruff (rules: `E,W,F,I,B,C4,UP,SIM,RUF`, ignore `E501`).
  Formatting: Black, line length 100. Both tools are single-purpose to
  keep pre-commit output clean.
- Tests: pytest with `integration` and `slow` markers; integration tests
  hit real services (Postgres / Snowflake), never mocks.
- ADR style: MADR. First ADR (`0001`) records the Postgres-source /
  Snowflake-target choice. Second ADR (`0002`) records the language and
  tooling baseline.

---

## Workflow with Lucas

1. **Plan first.** Before any non-trivial work: present understanding,
   file list with justification, and ambiguities. Wait for explicit
   approval. Skip only for tiny direct edits.
2. **Commit small, commit often.** Each commit is one logical change.
   Use Conventional Commits.
3. **Recap in Spanish.** After each commit, give Lucas a short Spanish
   summary of what changed and why.
4. **Ask, don't assume.** If a decision is ambiguous, ask before acting.
5. **Subagents** live in `.claude/agents/`. Delegate to them when their
   domain matches: `data-generator`, `snowflake-optimizer`,
   `dbt-engineer`, `ai-engineer`.

---

## Current phase

**Phase 0 — Bootstrap.** Repository scaffold only. No business logic
implemented yet. Next milestone: synthetic data generator seeding a
100k-row OLTP and a working extract to Snowflake RAW.

---

## What NOT to do

- **Do not introduce new dependencies** without proposing them first.
- **Do not commit `.env`, credentials, keys, or any real customer data.**
- **Do not run Snowflake jobs on warehouses larger than XS** unless
  Lucas has explicitly approved a benchmark requiring it. Always
  re-set `AUTO_SUSPEND` to `60s` afterwards.
- **Do not write integration tests against mocks** — use a real
  Postgres / Snowflake connection. If a test cannot run live, mark it
  `slow` and skip in default `pytest` runs.
- **Do not bypass hooks** with `--no-verify`, `--no-gpg-sign`, etc.
  Fix the underlying issue.
- **Do not amend or force-push** without Lucas' explicit go-ahead.
- **Do not generate megacommits** that bundle unrelated changes.
- **Do not write Spanish into repository files.** Conversation only.
- **Do not skip the ADR** when making a load-bearing architectural
  choice. If you are unsure whether something qualifies, ask.
- **Do not scale data volumes before the pipeline runs end-to-end** at
  the smaller scale.
- **Do not invent file paths, table names, or library APIs.** Read,
  grep, or ask.
- **Do not add code comments that re-state what the code does.** Only
  comment when the *why* is non-obvious.
