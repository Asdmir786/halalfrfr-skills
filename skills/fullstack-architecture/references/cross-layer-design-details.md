# Cross-layer design details

Use these patterns after the project has picked its architecture. In a detected split-origin deployment, verify API reachability, TLS, CORS, session cookies or tokens, service region, request and platform timeouts, upload limits, SSE/WebSocket support, database network path, connection pooling, and independent deployment compatibility. Static frontend hosting, co-located services and separate server/API deployments each have different constraints. Verify the providers actually in use.

Framework-specific shapes such as Next.js full stack, a Next.js frontend with NestJS or Laravel, and an existing hybrid system are conditional examples. Confirm native boundaries and startup, build and deployment behavior only for the actual frameworks.

## Context and Module Boundaries

Model the product as business modules, for example:

- identity and access;
- organizations and memberships;
- billing and entitlements;
- orders;
- notifications;
- reports;
- integrations.

A module should own its rules and persistence access. Cross-module interaction should use explicit application interfaces, events, or carefully defined shared data, not arbitrary imports into internal files.

## Source of Truth

For every important value identify one authoritative owner:

- authenticated identity;
- tenant context;
- entitlement;
- workflow state;
- payment state;
- countdown or expiry time;
- generated totals;
- notification delivery state.

The frontend may cache or display server state, but must not independently invent business truth.

## Contracts

Separate:

- UI view models;
- API request/response contracts;
- domain models;
- database models;
- provider payloads.

Do not expose ORM records directly as public API contracts.

Use OpenAPI or an equivalent contract source to generate or verify a typed or schema-verified client compatible with the detected runtime when frontend and backend are separate.

Route detailed work to `api-contracts`.

## Sync Versus Async

Use synchronous requests when the user needs an immediate result and the operation is fast/reliable.

Use jobs/events for:

- email and messaging;
- report generation;
- large imports/exports;
- provider retries;
- media processing;
- delayed actions;
- webhook fan-out.

Define idempotency, retry limit, dead-letter/failure handling, and user-visible status.

## Shared Code

Share stable contracts and design primitives. Do not create a `shared` dumping ground containing business internals from every module.

When reuse across a monorepo warrants shared packages, they may include:

```text
apps/web
apps/api
apps/worker
packages/ui
packages/api-client
packages/config
packages/test-utils
```

A Laravel API can live in the same repository or a separate repository. Choose based on deployment ownership and release coordination, not language purity.

## Architecture Output

Update `docs/ARCHITECTURE.md` with:

- context diagram;
- deployment topology;
- modules and ownership;
- data and contract boundaries;
- auth/tenancy flow;
- jobs and integrations;
- failure modes;
- observability;
- migration/rollback considerations.

For meaningful choices, record an ADR. Do not write an ADR for routine implementation details.
