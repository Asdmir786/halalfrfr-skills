# MySQL, MariaDB, SQLite and other engines

## MySQL and MariaDB

Check exact engine, version, storage engine, collation and isolation. Use the engine's plan and lock diagnostics. Confirm whether the actual plan command executes the statement. Investigate lock waits, deadlocks, gap/next-key locks, transaction scope and retries. Measure throughput and latency before changing indexes. Confirm online DDL semantics and recovery from actual binary-log and backup capabilities. MySQL and MariaDB syntax, limitations, and optimizer behavior can diverge.

[MySQL InnoDB locking](https://dev.mysql.com/doc/refman/8.4/en/innodb-locking-transaction-model.html) · [MariaDB InnoDB diagnostics](https://mariadb.com/docs/server/reference/sql-statements/administrative-sql-statements/show/show-engine-innodb-status) · [MariaDB compatibility](https://mariadb.com/docs/server/editions-and-compatibility/comparisons-with-other-databases.md)

## SQLite

Check the runtime version and compile options, whether foreign keys are enabled for each connection, filesystem semantics, writer contention, transaction duration and checkpoints. WAL permits concurrency between readers and a writer but still serializes writes. Check busy handling, lifecycle of sidecar files, and backup through an appropriate snapshot or online backup mechanism. Benchmark representative concurrency before proposing migration.

[SQLite foreign keys](https://www.sqlite.org/foreignkeys.html) · [SQLite WAL](https://www.sqlite.org/wal.html) · [SQLite online backups](https://www.sqlite.org/backup.html)

## Other engines

Inspect actual consistency, transactions, partitioning, tenancy, query shapes and indexes, migrations, operational ownership, recovery and retention. For document data, verify atomicity and the effect of embedded versus referenced models on real access patterns. For analytical workloads, measure sustained concurrency and I/O impact on transactional journeys. Treat key-value persistence, cache behavior, locks, and queue durability as separate requirements. Compare new infrastructure only if measurements or hard requirements justify it.
