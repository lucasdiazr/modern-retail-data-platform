# `tests/`

Test suite for the Modern Retail Data Platform.

## Layout

```
tests/
├── unit/          # pure-Python unit tests; no external services
├── integration/   # tests that hit real Postgres / Snowflake
└── conftest.py    # shared fixtures
```

## Markers

- `integration` — requires real services (Postgres, Snowflake). Skipped
  in default `pytest` runs.
- `slow` — takes more than a few seconds. Skipped by default.

## Conventions

- **No mocked databases.** Integration tests run against actual
  Postgres / Snowflake instances. Mocking has a known failure mode
  where mock-vs-prod divergence masks broken migrations.
- **Fixtures clean up after themselves.** Each integration test runs
  inside a transaction or against a uniquely-named schema that is
  dropped on teardown.
- **CI runs the unit tier on every push**; the integration tier runs
  on a schedule against the `ci` Snowflake schema.

## Running

```bash
make test                                  # unit only (default)
uv run pytest -m "integration"             # integration only
uv run pytest                              # everything (slow + integration included)
```

## Status

Empty — fixtures and first tests land alongside the synthetic data
generator in Phase 1.
