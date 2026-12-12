---
name: database-master
description: Route ambiguous database diagnostics, performance, schema or migration work by engine, workload, access layer and hosting. Covers PostgreSQL, MySQL, MariaDB, SQLite and other stores.
---

# Database Master

Use for ambiguous or cross-cutting database work. For a clear engine or access-layer task, open its owner directly.

1. Identify task, engine/version, workload, access layer, environment, and available telemetry and permissions. Read relevant manifests, lockfiles, migrations, connection configuration without secrets, and deployment evidence. Treat an ORM, provider, and engine as independent facts. Resolve conflicting environment clues before suggesting commands.
2. Use [routes and available fallbacks](references/engine-routes.md). Select only the owners and references justified by the detected stack. Access-layer or provider skills are optional and must be installed and compatible. Use version-matched official docs for missing companions. Keep conceptual invariants with data-architecture.
3. Capture current behavior and a reproducible baseline. Review generated SQL, migration locks, transaction and retry semantics, data ownership and rollback. Plan representative verification. Use read-only evidence during audits. Execute no production change without applicable authorization.
4. State observed facts and hypotheses. Quantify performance and cost only from representative observations or benchmarks. Report migration status, verification, recovery limits and any unresolved risk.
