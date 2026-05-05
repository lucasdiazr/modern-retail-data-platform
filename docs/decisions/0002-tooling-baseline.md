---
status: accepted
date: 2026-05-04
deciders: Lucas Diaz Ruarte
consulted: -
informed: -
---

# 0002 — Tooling baseline (Python, packaging, lint, format, tests, hooks, license, repo name)

## Context and Problem Statement

Phase 0 must commit to a baseline of developer-tooling choices that the
rest of the project will inherit. Each choice is small individually, but
together they shape every commit, CI run, and contributor onboarding
moment for the next three months. Recording them in one ADR keeps the
reasoning auditable and avoids "why is this here?" archaeology later.

## Decision Drivers

- Defensibility in a senior interview — every choice must be justifiable
  in one sentence.
- 2026 community defaults — favor where the ecosystem is heading, not
  where it was three years ago.
- Keep the toolchain small. Single-purpose tools beat overlapping ones.
- Frictionless setup for a new contributor (or future Claude session).

## Decisions

### D1 — Python 3.11

- Stable, supported by every library in the stack including
  Snowpark / Snowflake CLI.
- 3.12 brings minor wins; 3.11 is what production data platforms
  actually run.
- Pinned in `pyproject.toml` (`requires-python = ">=3.11,<3.12"`) and
  in `pre-commit` (`default_language_version`).

### D2 — `uv` as Python package manager

- 10–100× faster than pip / poetry; lockfiles deterministic by default.
- Becoming the de-facto 2025/2026 standard (Astral ecosystem).
- Native PEP 621 support, no plugin sprawl.
- Falls back gracefully to `pip install -r` if a contributor lacks `uv`.

### D3 — Ruff for linting, Black for formatting (no overlap)

- Both tools are listed in the brief, so we use both — but with
  disjoint responsibilities to keep pre-commit output clean and
  conflicts impossible.
- Ruff selects `E,W,F,I,B,C4,UP,SIM,RUF`; ignores `E501` (line length is
  Black's job).
- `ruff-format` deliberately not enabled.

### D4 — pytest with `integration` and `slow` markers

- `--strict-markers` and `--strict-config` to catch typos early.
- Integration tests will hit real Postgres / Snowflake (no mocks) per
  the project's testing philosophy; markers let CI run the right subset.

### D5 — pre-commit + commit-msg hook for Conventional Commits

- Hooks: `check-yaml`, `check-toml`, `check-json`, `check-merge-conflict`,
  `check-added-large-files` (1 MB cap), `detect-private-key`,
  `end-of-file-fixer`, `trailing-whitespace`, `mixed-line-ending` →
  `lf`, then `ruff --fix`, `black`, and `conventional-pre-commit` at
  the `commit-msg` stage.
- The Conventional Commits hook is the enforcement layer — without it,
  the convention drifts.

### D6 — MIT License

- Standard for portfolios. Maximally permissive; no friction for anyone
  to read or borrow code.
- Apache-2.0 considered for the patent grant; rejected as overkill for a
  portfolio with no novel patentable subject matter.

### D7 — Repository name `modern-retail-data-platform`

- Descriptive, hyphen-separated, lowercase — matches GitHub norms.
- Mirrors the project name in `pyproject.toml` (`retail-platform`) but
  scoped enough to be unambiguous in search.

### D8 — Python package name `retail_platform`

- Snake_case, importable, derived from the project name.
- Short enough to type, distinct enough to grep.

### D9 — Snowflake Enterprise trial on AWS `eu-west-1`

- Enterprise edition is required for **Search Optimization Service**
  and **Materialized Views**, both showcased in `docs/optimization/`.
- `eu-west-1` (Ireland) gives lowest-latency access from Madrid and
  matches the data-residency expectations of EU employers.

### D10 — Local Postgres credentials

- Default user `retail`, db `retail_oltp`. Password sourced exclusively
  from `.env` — `docker-compose.yml` errors out if it is unset
  (`${POSTGRES_PASSWORD:?...}`). No hardcoded password is shipped, even
  for "dev only".

### D11 — `Makefile` as task runner

- Wraps the most-used commands (`make up`, `make lint`, `make test`)
  so contributors do not have to memorize Docker / uv invocations.
- Universal availability on macOS/Linux dev machines; no extra
  install required.

## Consequences

### Positive

- Newcomers onboard in three commands: `cp .env.example .env`,
  `uv sync`, `make up`.
- CI mirrors local: same ruff, same black, same pytest configuration.
- Conventional Commits are enforced mechanically, not socially — the
  commit history stays parseable for auto-changelogs later.
- The Snowflake edition / region choices unlock the optimization
  features the portfolio is built around.

### Negative

- `uv` is newer and less universally installed than pip; mitigated by
  documenting both in the README setup steps.
- Conventional Commits hook forces a small learning curve for
  contributors unfamiliar with the format; documented in `CLAUDE.md`
  and `README.md`.

## Validation

- A clean `git clone` + the three onboarding commands must succeed on a
  freshly-installed macOS machine before Phase 1 is declared complete.
- CI must run ruff in under 10 seconds on every push.

## More information

- [Ruff vs Black overlap policy](https://docs.astral.sh/ruff/formatter/#black-compatibility)
- [Conventional Commits 1.0](https://www.conventionalcommits.org/en/v1.0.0/)
- [MADR 4.0 template](https://adr.github.io/madr/)
