# Deployment evidence

| Environment | Verify |
| --- | --- |
| Local or custom | Engine and extension parity, fixtures, runtime reproducibility, version and backup source. |
| Shared VPS or shared host | Permissions, actual quotas, noisy neighbors, I/O, memory, patch ownership and backup rights. |
| Dedicated VPS, self-hosted Linux or on-premises | Resource budgets, disks and failure domains, service ownership, TLS and private networks, scheduled maintenance, separated backups and tested restores. |
| Docker or Coolify | Persistent volumes, networks, image versions, CPU/memory limits, backups outside the container lifecycle and representative restoration. |
| Managed PostgreSQL or other engines | Engine version and extensions, connection and session controls, maintenance, access restrictions, backups/export, recovery targets and total cost. |
| Serverless or hybrid | Connection bursts, pool semantics, timeouts, cold starts, network latency, region/residency and fault boundaries. |

For actual Neon billing issues, separate tier/suspension, compute, pooling, egress, storage and workload evidence. Correlate overfetching, repeat queries, polling, background jobs and connection lifetime with provider metrics and equivalent database telemetry. Use a representative branch or staging environment if supported. For Supabase, check the direct/session/transaction options and any row-level authorization dependencies. For RDS, check version, extensions, network and privileges, storage, failover, snapshots and restore ownership. All providers require explicit evidence before tuning or adding services.

For a database intended to be private, verify the [private database boundary](../../application-security/references/private-database-boundaries.md) alongside the engine and deployment checks.

[Coolify PostgreSQL](https://coolify.io/docs/databases/postgresql) · [Neon pooling](https://neon.com/docs/connect/connection-pooling) · [Supabase connectivity](https://supabase.com/docs/guides/database/connecting-to-postgres) · [RDS PostgreSQL](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_PostgreSQL.html)
