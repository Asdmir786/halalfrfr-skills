# Access-layer selection and verification

- Detect exact ORM, driver, versions, pool owner, connection lifetime and migration tool. Keep the existing stack when it meets the requirement. Review generated SQL for result shape, N+1 queries, transaction boundaries, pagination, lock behavior and index use.
- For Prisma, distinguish CLI, query, connection and platform tasks. Use installed compatible skills where available. Check the actual major before applying commands. Inspect client lifetime, scoped projections, relation loading, raw-query parameterization and migration history. Review SQL and prove deployment recovery. Preserve existing production data. Do not reset or replace migrations as a routine deployment shortcut.
- For Drizzle, inspect dialect and runtime driver, migration authority and migration artifacts, query shape, transaction and pooling behavior.
- For TypeORM, check driver, entity mapping, transaction manager, migrations and production synchronization settings.
- For Eloquent, inspect scopes, eager loading, database-level constraints, job/transaction ordering and framework-native migrations.
- For drivers and raw SQL, use documented binding, transaction and timeout APIs. Check connection reset, pool and session settings, retry policy and observable errors. Keep query plans and diagnostics redacted.

[Prisma support matrix](https://www.prisma.io/docs/orm/supported-databases) · [Drizzle connections](https://orm.drizzle.team/docs/connect-overview) · [TypeORM drivers](https://typeorm.io/docs/drivers/postgres/) · [Laravel databases](https://laravel.com/docs/database)
