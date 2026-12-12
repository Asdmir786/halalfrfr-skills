# Measure the workload

Start with a time window, known traffic, and before/after samples. Check server version and privileges for each stat view. Compare statement frequency, latency, rows, buffer and temp I/O, transaction and wait events, WAL, vacuum, replication and OS telemetry. Use pg_stat_activity and pg_locks for active contention, pg_stat_statements when available, and pg_stat_io where supported. Pair database statistics with CPU, usable memory, disk latency, capacity and concurrent demand. Avoid guessing from cache hit ratio alone.

| Workload | Investigate |
| --- | --- |
| Insert-heavy | p95/p99 commit latency, throughput, WAL/row, checkpoints, disk and replica lag, index maintenance, batch size, bulk ingestion and retry/idempotency. Preserve required durability and constraints. |
| Update/delete-heavy | Hot rows, lock waits, transaction length, vacuum/analyze, dead tuples, long snapshots, bloat and WAL. Verify whether narrower updates, batching, different indexes, or evidence-backed autovacuum changes help. |
| Read-heavy | Query shapes and plans, estimates and row counts, buffers and storage latency, result size, pagination, indexes and pool saturation. Consider stale reads and operating burden before replicas or a cache. |
| Analytical/mixed | Plan memory, sorts/spills, concurrency, parallel workers, scans, OLTP impact and ingestion lag. Evaluate precomputation, partitioning, limits, replica isolation or another store only if supported by measured needs. |
| Concurrent/tenant-heavy | Transaction isolation, lock order, serialization retry scope, deadlocks, write skew and resource contention. Validate invariants and tenant isolation under concurrent successes, failures and retries. |

Measure load and data shape consistently. Log versions, configuration, time window, dataset, concurrency, repetitions, latency/error distributions and throughput. Tune memory across the whole concurrency budget. Evaluate per-operation memory, shared buffers, connection overhead, and I/O pressure together before changing server settings.

[Statistics](https://www.postgresql.org/docs/current/monitoring-stats.html) · [Plans](https://www.postgresql.org/docs/current/sql-explain.html) · [Vacuum](https://www.postgresql.org/docs/current/routine-vacuuming.html)
