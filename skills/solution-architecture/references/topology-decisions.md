# Architecture alternatives

Identify current and intended boundaries, synchronous and asynchronous work, external consumers, data ownership, shared deployment needs, existing dependencies, and who operates each part. Compare existing topology, modular single deployment, separate applications/services, asynchronous workers, and managed or self-hosted options where feasible. Boundaries and runtime choices should follow actual product constraints and failure modes.

Give each candidate the same decision criteria: implementation and migration cost, security and tenancy, compatible interfaces, maturity, latency and concurrency, recovery, operational ownership, network and data locality, maintainability, and blast radius. Use supported versions and documented platform behavior. Document quantified results only after measurement, and explain rejected realistic alternatives.

A split frontend/API needs deliberate origin, TLS, session, security, versioning and rollout choices. A background queue needs an actual workload, retry and idempotency model, processing guarantees, operational owner and recovery path. A new service or provider should resolve a demonstrated requirement. Use the planner's decision workflow for substantial changes that need cross-domain review.
