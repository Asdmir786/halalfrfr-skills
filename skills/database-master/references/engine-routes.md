# Engine, access and deployment routes

| Evidence and task | First owner or reference |
| --- | --- |
| Conceptual ownership, lifecycle and data invariants | data-architecture |
| PostgreSQL schema, constraints and indexes | [postgres-data-modeling](../../postgres-data-modeling/SKILL.md) |
| PostgreSQL workload, locks, production migrations, resources or recovery | [postgres-operations](../../postgres-operations/SKILL.md) |
| MySQL or MariaDB | [Other engines](other-engines.md), then version-matched vendor engine docs |
| SQLite | [Other engines](other-engines.md), then the actual SQLite runtime docs |
| Other relational, document, analytical or key-value store | [Other engines](other-engines.md), then versioned engine docs |
| Prisma client, CLI or connection | Prisma skill if present and compatible with the installed major, otherwise version-matched official Prisma docs |
| Drizzle, TypeORM, Eloquent, database drivers, raw SQL | [Access layer](access-layer.md) |
| Connection, storage, backups or provider-specific cost | [Deployment evidence](deployment.md), plus actual platform docs |

Use the direct specialist when the task is already clear. Load an access-layer or provider companion only when the project actually uses it and its installed version is applicable. Otherwise consult version-matched official documentation.
