# `docs/decisions/`

Architecture Decision Records (ADRs) for the Modern Retail Data
Platform.

## Format

[MADR 4.0](https://adr.github.io/madr/). Filenames follow
`NNNN-kebab-case-title.md` with sequential numbering and no gaps.
Each ADR has YAML frontmatter (`status`, `date`, `deciders`,
`consulted`, `informed`) followed by:

- Context and problem statement
- Decision drivers
- Considered options
- Decision outcome
- Pros and cons of the options
- Validation
- More information

## When to write one

Any decision that future contributors might revisit and ask "why this
and not the obvious alternative?". Examples:

- Source / target / tooling choices.
- Modeling choices (Kimball vs Data Vault, SCD type per dimension).
- Materialization strategy switches.
- Cost / governance trade-offs.

## Status workflow

`proposed` → `accepted` | `rejected` | `superseded by NNNN`. ADRs are
immutable once accepted; revisions happen by writing a new ADR that
supersedes the old one.

## Index

- [0001 — PostgreSQL as source, Snowflake as target](0001-postgres-as-source-snowflake-as-target.md)
- [0002 — Tooling baseline](0002-tooling-baseline.md)
