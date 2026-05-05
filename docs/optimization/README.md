# `docs/optimization/`

The optimization showcase — the centerpiece of this portfolio.

## Purpose

Document every Snowflake optimization technique applied to the
platform, with **before/after benchmarks**, the trade-offs accepted,
and the cost implications.

## Structure of each write-up

Every file in this directory follows the same shape:

1. **Problem.** What was slow, expensive, or unstable, and how it
   surfaced (query profile screenshot, cost spike, alert).
2. **Diagnosis.** Partition prune ratio, scan size, spill, queue time,
   warehouse utilization.
3. **Change.** The DDL / configuration / query rewrite applied.
4. **Benchmark.** Numbers: latency, credit cost, bytes scanned —
   before and after, on a clearly-stated dataset size.
5. **Trade-offs.** What we gave up (storage, write amplification,
   maintenance complexity).
6. **Reproducibility.** The exact queries / scripts so a reviewer can
   re-run the experiment.

## Planned write-ups

- Clustering keys on `fact_orders` and `fact_events`.
- Search Optimization Service on high-cardinality lookup columns.
- Materialized Views for hot aggregates in `MART`.
- Query Acceleration Service: when it pays off and when it does not.
- Warehouse sizing: XS by default vs. scaling out for load spikes.
- Resource monitor configuration: 50/75/90% alerts and forced
  suspension behavior under real load.

## Status

Empty — write-ups land throughout months 1–2 as each technique is
applied.
