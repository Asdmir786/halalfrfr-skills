---
name: postgres-operations
description: Diagnose PostgreSQL workloads, locks, resource use, migrations and recovery on the actual deployment. Use for PostgreSQL performance and production operations.
---

# PostgreSQL Operations

Confirm engine version, instance rights, workload, latency and recovery objectives, topology, engine settings, pool behavior, and trustworthy telemetry. Use the [workload reference](references/workloads.md) for measurements and [change and recovery](references/change-and-recovery.md) for production practices. When a change involves types, constraints, migrations or indexes, coordinate PostgreSQL schema design with postgres-data-modeling. For host constraints, pooling or ORM migration behavior, see the [database deployment](../database-master/references/deployment.md) or [access layer](../database-master/references/access-layer.md) references as needed.

Capture a comparable baseline and identify the likely bottleneck from evidence. Prefer read-only statistics, estimated plans and existing safe traces first. Execution-plan analysis can execute the statement. Run controlled write benchmarks in an approved representative environment. Check correctness, authorization and recovery alongside technical performance. Describe which changes and checks were actually run.
